if test -S $HOME/.var/app/com.bitwarden.desktop/data/.bitwarden-ssh-agent.sock
    set -gx SSH_AUTH_SOCK $HOME/.var/app/com.bitwarden.desktop/data/.bitwarden-ssh-agent.sock
end

function ssh-add-if-not-exists --description "Add an SSH key if it does not exist in the SSH agent"
    test -f $argv[1]; or return
    ssh-add -l 2>/dev/null | grep -q (ssh-keygen -lf "$argv[1]" | awk '{print $2}')
    or ssh-add $argv[1]
end
