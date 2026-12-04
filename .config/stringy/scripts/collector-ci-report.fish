#!/usr/bin/env fish
#
# Daily Collector CI digest.
#
# Collects failed GitHub Actions runs for stackrox/collector across master
# and the most recent release branches, updates a failure ledger, has
# opencode synthesise a digest, refreshes the vault topic page, and sends a
# desktop notification.
#
# Run by collector-ci-report.timer (systemd user unit); also safe to run by
# hand. Overlapping runs are held off with a pidfile.

# --- Configuration -----------------------------------------------------------

set -l repo stackrox/collector
set -l release_branch_count 3  # most recent release-X.Y branches to watch
set -l window_days 1           # fetch runs created since N days ago
set -l prune_days 90           # drop ledger entries unseen for N days
set -l max_failed_runs 20      # fetch job details for at most N failed runs
set -l max_runs_per_branch 60
set -l cache_dir ~/.cache/collector-ci
set -l ledger_file $cache_dir/ledger.json
set -l topic_page ~/code/go/src/github.com/stringy/notes/topics/collector_ci.md

# --- Setup -------------------------------------------------------------------

set -l today (date +%Y-%m-%d)
set -l since (date -d "-$window_days days" +%Y-%m-%d)
set -l prune_cutoff (date -d "-$prune_days days" +%Y-%m-%d)
set -l week_ago (date -d '-7 days' +%Y-%m-%d)

mkdir -p $cache_dir
set -g __ci_logfile $cache_dir/report.log

# Functions do not see the caller's set -l variables, hence the global.
function __ci_log
    echo (date +%FT%T)" $argv" >> $__ci_logfile
end

# --- Single-instance guard ---------------------------------------------------

set -l pidfile $cache_dir/report.pid
if test -f $pidfile
    set -l old_pid (cat $pidfile 2>/dev/null)
    if test -n "$old_pid"; and kill -0 $old_pid 2>/dev/null
        __ci_log "instance $old_pid still running; exiting"
        exit 0
    end
end
echo %self > $pidfile

# --- Branch discovery --------------------------------------------------------
# Long-lived release branches are release-<major>.<minor>; the most
# recent ones by version sort are the in-support set.

set -l branches master
set -l release_branches (gh api "repos/$repo/branches" --paginate --jq '.[].name' 2>>$__ci_logfile \
    | string match -r '^release-[0-9]+\.[0-9]+$' | sort -V | tail -n $release_branch_count)
if test (count $release_branches) -eq 0
    __ci_log "warning: no release branches discovered; watching master only"
end
for b in $release_branches
    set -a branches $b
end
set -l watched (string join ', ' $branches)
__ci_log "branches: $watched"

# --- Failed runs -------------------------------------------------------------
# gh's --created filter needs >=; a strict > qualifier returns nothing.

set -l runs_file $cache_dir/runs.jsonl
rm -f $runs_file; and touch $runs_file
for br in $branches
    gh run list -R $repo --branch $br --created ">=$since" -L $max_runs_per_branch \
        --json databaseId,workflowName,conclusion,createdAt,url 2>>$__ci_logfile \
        | jq -c --arg br "$br" '.[] | select(.conclusion == "failure" or .conclusion == "timed_out" or .conclusion == "startup_failure") | . + {branch: $br}' >> $runs_file
end
set -l failure_count (wc -l < $runs_file | string trim)
__ci_log "failed runs since $since: $failure_count"

# --- Job details for the first N failures ------------------------------------

set -l details_file $cache_dir/details.jsonl
rm -f $details_file; and touch $details_file
set -l runs (cat $runs_file)
set -l i 0
for run in $runs
    set i (math $i + 1)
    if test $i -le $max_failed_runs
        set -l run_id (printf '%s' $run | jq -r .databaseId)
        set -l jobs (gh run view $run_id -R $repo --json jobs </dev/null 2>>$__ci_logfile \
            | jq -c '[.jobs[] | select(.conclusion == "failure" or .conclusion == "timed_out" or .conclusion == "startup_failure")
                      | {name: .name, conclusion: .conclusion,
                         steps: [.steps[]? | select(.conclusion == "failure" or .conclusion == "timed_out") | .name]}]')
        test -n "$jobs"; or set jobs '[]'
        printf '%s' $run | jq -c --argjson jobs "$jobs" '. + {failed_jobs: $jobs}' >> $details_file
    else
        # Beyond the daily cap: run-level only, failed_jobs marks this.
        printf '%s' $run | jq -c '. + {failed_jobs: null}' >> $details_file
    end
end

# --- Ledger update -----------------------------------------------------------
# Fingerprint = branch|workflow|job|step (job-level when a failed job has
# no failed step, run-level when details were capped). first_seen is set
# once and never overwritten; count is the number of distinct days seen, so
# re-runs on the same day do not inflate it.

set -l fp_file $cache_dir/fingerprints.txt
rm -f $fp_file; and touch $fp_file
jq -r 'select(.failed_jobs != null) | . as $r | $r.failed_jobs[] | . as $j |
        if ($j.steps | length) > 0
        then $j.steps[] | "\($r.branch)|\($r.workflowName)|\($j.name)|\(.)"
        else "\($r.branch)|\($r.workflowName)|\($j.name)"
        end' $details_file >> $fp_file
jq -r 'select(.failed_jobs == null) | "\(.branch)|\(.workflowName)|(run-level)"' $details_file >> $fp_file

test -f $ledger_file; or echo '{}' > $ledger_file
jq -n -R --slurpfile old $ledger_file --arg date $today --arg cutoff $prune_cutoff '
    ($old[0]) as $base |
    [inputs | select(length > 0)] |
    reduce .[] as $fp ($base;
        .[$fp] = ((.[$fp] // {first_seen: $date, count: 0, last_seen: "never"}) |
                  (if .last_seen == $date then . else (.count += 1) end) |
                  .last_seen = $date)) |
    with_entries(select(.value.last_seen >= $cutoff))
' < $fp_file > $ledger_file.new
and mv $ledger_file.new $ledger_file
or __ci_log "warning: ledger update failed; keeping previous ledger"

set -l new_count (jq --arg date $today '[to_entries[] | select(.value.first_seen == $date)] | length' $ledger_file)
test -n "$new_count"; or set new_count 0
set -l ledger_ctx (jq -r --arg cutoff $week_ago \
    'to_entries | map(select(.value.last_seen >= $cutoff)) | sort_by(-.value.count) | .[0:40][]
     | "- \(.key) — first \(.value.first_seen), last \(.value.last_seen), count \(.value.count)"' $ledger_file)

# --- Digest input ------------------------------------------------------------

set -l digest $cache_dir/digest-input.md
echo "# Collector CI digest input — $today" > $digest
echo "" >> $digest
echo "Repository: $repo. Branches watched: $watched." >> $digest
echo "Window: workflow runs created since $since (conclusions failure / timed_out / startup_failure)." >> $digest
echo "" >> $digest
echo "## Failed runs" >> $digest
echo "" >> $digest
if test $failure_count -eq 0
    echo "No failed runs in the window." >> $digest
else
    jq -r 'if .failed_jobs == null
            then "### [\(.branch)] \(.workflowName) — \(.conclusion) — \(.createdAt)\n\(.url)\n(job details not fetched — daily cap reached)"
            else "### [\(.branch)] \(.workflowName) — \(.conclusion) — \(.createdAt)\n\(.url)\n" +
                 (if (.failed_jobs | length) == 0
                  then "(no failed jobs reported)"
                  else ([.failed_jobs[] | "Job: \(.name) (\(.conclusion))\n" + ([.steps[]? | "  Step: \(.)"] | join("\n"))] | join("\n"))
                  end)
            end' $details_file >> $digest
end
echo "" >> $digest
echo "## Ledger (failure fingerprints; authoritative for new vs recurring)" >> $digest
echo "" >> $digest
if test (count $ledger_ctx) -gt 0
    printf '%s\n' $ledger_ctx >> $digest
else
    echo "(ledger empty — no prior failure history)" >> $digest
end

# --- Synthesis ---------------------------------------------------------------
# The AI only sees the digest input; it never makes API calls itself.

set -l prompt "You are writing the daily Collector CI digest for the vault page topics/collector_ci.md, covering GitHub Actions for $repo.

The attached file is the digest input: failed workflow runs since $since across $watched, followed by the failure ledger.

Rules:
- Use ONLY the attached data. Do not fetch URLs, read files, or run commands.
- The ledger is authoritative for classification: a failure is NEW only when its fingerprint has first_seen $today; anything with an earlier first_seen is RECURRING.
- First line, exactly: TL;DR: <one-sentence state of Collector CI>.
- Then a section '## Failure summary': one bullet per failed run — [branch] workflow: failed job (step), date, [NEW] or [recurring since <date>, <count> occurrences], with the run URL in parentheses. If there are no failed runs, say so in one line.
- Then a section '## Recurring and chronic failures': brief prose on anything recurring, using ledger counts; one line saying none if empty.
- British English. Concise and factual; no speculation beyond a short clause where job or step names make the cause obvious. Never invent URLs or dates.
- Output Markdown only — no preamble, no code fences."

set -l synthesis $cache_dir/synthesis.md
__ci_log "starting opencode synthesis"
timeout 600 opencode run -f $digest --title "collector-ci digest" $prompt > $synthesis 2>>$__ci_logfile </dev/null
set -l syn_status $status
test $syn_status -eq 0; or __ci_log "warning: opencode synthesis exited $syn_status"
if not test -s $synthesis
    # Never fail silently: fall back to the raw digest so the report and
    # notification still go out.
    printf '%s\n\n' "TL;DR: Collector CI report generated without AI synthesis — raw digest input follows." > $synthesis
    cat $digest >> $synthesis
    __ci_log "synthesis empty; report falls back to raw digest"
end

# --- Topic page --------------------------------------------------------------

if not test -f $topic_page
    printf '%s\n' \
        '---' \
        'title: Collector CI' \
        'tags: [reference, stackrox, collector]' \
        "created: $today" \
        "updated: $today" \
        '---' \
        '' \
        '# Collector CI' \
        '' \
        'Daily AI-generated digest of Collector CI health across master and the supported release branches. Refreshed each morning by `~/.config/stringy/scripts/collector-ci-report.fish`; the section between the digest markers is machine-written and replaced wholesale on every run.' \
        '' \
        '## Current state' \
        '' \
        '<!-- BEGIN ci-digest -->' \
        '<!-- END ci-digest -->' \
        '' \
        '## Notes' \
        '' \
        'Hand-written context lives here; the script never touches it.' > $topic_page
    __ci_log "created topic page $topic_page"
end

set -l page_new (mktemp)
awk -v repl="$synthesis" '
    /<!-- BEGIN ci-digest -->/ { print; while ((getline l < repl) > 0) print l; skip = 1; next }
    /<!-- END ci-digest -->/   { skip = 0; print; next }
    !skip { print }
' $topic_page > $page_new
and mv $page_new $topic_page
or begin
    __ci_log "warning: digest region replacement failed"
    rm -f $page_new
end
sed -i "s/^updated: .*/updated: $today/" $topic_page

# --- Notification ------------------------------------------------------------

set -l tldr_lines (string match -r '^TL;DR:.*' < $synthesis)
set -l tldr "Collector CI report updated."
if set -q tldr_lines[1]
    set tldr $tldr_lines[1]
end

set -l urgency normal
test $new_count -gt 0; and set urgency critical

set -l action (timeout 30 notify-send -u $urgency -A 'default=Open' 'Collector CI' "$tldr" 2>/dev/null)
test "$action" = default; and xdg-open "$topic_page" 2>/dev/null

__ci_log "done: $failure_count failed runs, $new_count new fingerprints, urgency $urgency"

rm -f $pidfile
