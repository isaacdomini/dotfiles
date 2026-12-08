# dotfiles

## New machine

```sh
git clone https://github.com/isaacdomini/dotfiles.git ~/dotfiles && bash ~/dotfiles/setup.sh
```

On a fresh Mac with no git, run `xcode-select --install` first (or just run `setup.sh` after getting the repo as a zip).
`setup.sh` is idempotent: it creates an SSH key, sets git identity, and offers to run the OS full setup.

Override identity with `GIT_NAME=... GIT_EMAIL=... bash setup.sh`.

## macOS (`mac/`)

`mac/fullsetup.sh` does, in order:

1. Installs Homebrew (Apple Silicon or Intel) and everything in `mac/Brewfile` (CLI tools, iTerm2, Chrome, Docker, Nerd Font, powerlevel10k, zsh plugins, asdf)
2. Installs oh-my-zsh, then symlinks `zshrc` → `~/.zshrc`, `.vimrc`, `.gemrc` (existing files are backed up as `*.bak.<timestamp>`)
3. Configures gpg with `pinentry-mac`; installs vim-plug
4. Applies a few `defaults write` tweaks
5. Installs **Claude Code** via `mac/claude.sh` (native installer, brew cask fallback). Run it standalone any time: `bash ~/dotfiles/mac/claude.sh`

Machine-specific or work config goes in `~/.zshrc.local` (not tracked).

## Layout

| Path | Purpose |
| --- | --- |
| `zshrc` | Portable zshrc (macOS + Linux) |
| `.aliasrc` | Aliases; BSD/GNU and package-manager differences handled by OS |
| `mac/`, `ubuntu/`, `arch/` | Per-OS setup scripts |
| `sshls/` | Dialog-based SSH host picker |
| `notes` | nginx + letsencrypt reference |

## TODO
* Ubuntu/arch scripts have not been modernized (only mac was)
* Add `~/.p10k.zsh` after running `p10k configure`
