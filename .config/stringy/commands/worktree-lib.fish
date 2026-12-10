# Shared worktree helpers parametrised by prefix (.claude / .opencode)

function __worktrees --description "List worktree paths by prefix"
    set -l esc_prefix (string escape --style=regex -- $argv[2])
    git -C $argv[1] worktree list --porcelain \
        | string match -r "worktree .*/$esc_prefix/worktrees/.*" \
        | string replace 'worktree ' ''
end

function __wt_branch --description "Get branch name for a worktree path"
    git -C $argv[1] rev-parse --abbrev-ref HEAD 2>/dev/null
end

function __wt_ticket --description "Extract ticket ID (uppercased) from a worktree name"
    string upper -- (string match -r '^[a-z]+-[0-9]+' -- (basename $argv[1]))
end

function __find_worktree --description "Find worktree by substring and prefix"
    set -l needle (string lower -- $argv[1])
    set -l prefix $argv[2]
    for line in (git worktree list --porcelain 2>/dev/null)
        if string match -q "worktree *" -- $line
            set -l wt_path (string replace 'worktree ' '' -- $line)
            if test -n "$prefix"
                string match -q "*$prefix/worktrees/*" -- $wt_path; or continue
            end
            if string match -qi "*$needle*" -- (basename $wt_path)
                echo $wt_path
                return 0
            end
        end
    end
    return 1
end

function __stale_worktrees --description "List worktree paths with merged PRs"
    set -l repo_root $argv[1]
    set -l prefix $argv[2]
    for wt in (__worktrees $repo_root $prefix)
        set -l branch (__wt_branch $wt)
        set -l merged (gh pr list --head $branch --state merged --json number --jq '.[0].number' 2>/dev/null)
        test -n "$merged"; and echo $wt
    end
end

function __worktree_completions --description "List worktree names for tab completion"
    set -l prefix $argv[1]
    set -l root (git rev-parse --show-toplevel 2>/dev/null)
    and for wt in (__worktrees $root $prefix)
        basename $wt
    end
end
