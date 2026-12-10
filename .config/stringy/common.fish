starship init fish | source


set -gx STRINGY_SCRIPTS_ROOT $HOME/.config/stringy/scripts

source $HOME/.config/stringy/utils.fish

alias vim="nvim"
alias config="/usr/bin/git --git-dir=$HOME/.cfg/ --work-tree=$HOME"
alias editstringy="nvim $HOME/.config/stringy"
alias hm="history --merge"
alias fenv="env | awk -F= '{ printf \"%s\n    %s\n\",\$1,\$2}'"

source $HOME/.config/stringy/binds.fish

source $HOME/.config/stringy/path.fish

source $HOME/.config/stringy/commands/worktree-lib.fish

for cfg in $HOME/.config/stringy/commands/*.fish
    source $cfg
end

if at_work
    for cfg in $HOME/.config/stringy/commands/work/*.fish
        source $cfg
    end
end

if test -d $HOME/.config/stringy/tools
    for cfg in $HOME/.config/stringy/tools/*.fish
        source $cfg
    end
end

source $HOME/.config/stringy/fish/plugins.fish
source $HOME/.config/stringy/vms.fish

# Source notes helpers if notes directory exists
if test -d $HOME/code/go/src/github.com/stringy/notes
    source $HOME/code/go/src/github.com/stringy/notes/scripts/note-helpers.fish
end

alias cdme="cd $HOME/code/go/src/github.com/stringy"
alias cdg="cd $HOME/code/go/src/github.com"

gpgconf --create-socketdir 2>/dev/null; or true

status is-interactive; and tty -s; and set -gx GPG_TTY (tty)
set -gx EDITOR nvim
