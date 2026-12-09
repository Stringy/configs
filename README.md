# Config files.

## Quickstart

```
/bin/bash <(curl -fsSL https://raw.githubusercontent.com/Stringy/configs/main/.stringy/setup.sh)
```

## Slowstart

Uses a bare repo method to store these and check them out properly (as detailed here: https://www.atlassian.com/git/tutorials/dotfiles)

For new systems:

```bash
$ alias config='/usr/bin/git --git-dir=$HOME/.cfg/ --work-tree=$HOME'
$ echo ".cfg" >> .gitignore
$ git clone --bare <git-repo-url> $HOME/.cfg
$ config checkout
$ config config --local status.showUntrackedFiles no
```

If upon calling `config checkout` you end up with errors, back up the reported files, or remove them.

Then add files or modifications as necessary:

```
$ config add .zshrc
$ config commit -m 'Message'
$ config push
```

## Work and personal config

The personal config is the baseline and loads everywhere. Work-only integrations live under `commands/work/` (fish) and `work.json` (opencode), and are activated by the presence of `~/.at-work` on a machine. Create the marker by running setup.sh with `STRINGY_WORK=1`, or manually with `touch ~/.at-work`.
