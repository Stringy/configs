alias vimwiki='vim -c VimwikiIndex'

function nvim --description "Neovim, wrapped at work to inject ENMAAS_KEY (used by opencode sessions started inside it)"
    if at_work
        # Mirror the opencode wrapper: fetch the EnMaaS key on launch so that
        # any opencode instance started inside nvim (e.g. via opencode.nvim)
        # inherits it, without BW_SESSION leaking into editor subprocesses.
        # Never block the editor: warn and launch without the key instead.
        set -lx ENMAAS_KEY (bwsecret 973ed291-0ac6-41f9-a034-b50500b554d1)
        if test -z "$ENMAAS_KEY"
            echo "nvim: ENMAAS_KEY unavailable; OpenCode sessions will prompt on demand" >&2
        end
        env -u BW_SESSION command nvim $argv
    else
        command nvim $argv
    end
end
