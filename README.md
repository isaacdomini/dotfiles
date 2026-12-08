# dotfiles

## New machine

```sh
git clone https://github.com/isaacdomini/dotfiles.git ~/dotfiles && bash ~/dotfiles/setup.sh
```

On a fresh Mac without git, run `xcode-select --install` first.
`setup.sh` is idempotent: it creates an SSH key, sets git identity, and offers to run the OS setup.
Override identity with `GIT_NAME=... GIT_EMAIL=... bash setup.sh`.

## macOS: pick what to install

```sh
bash ~/dotfiles/mac/fullsetup.sh              # interactive checklist
bash ~/dotfiles/mac/fullsetup.sh --all        # everything
bash ~/dotfiles/mac/fullsetup.sh --only brew-core,links,claude
bash ~/dotfiles/mac/fullsetup.sh --list
```

| Component | What it does | Default |
| --- | --- | --- |
| `brew-core` | git, gh, gnupg, vim, ripgrep, fzf, p10k, zsh plugins, Hack Nerd Font | on |
| `brew-dev` | asdf, uv, libpq, pkgconf | off |
| `brew-cloud` | azure-cli, kubectl, kubectx, k9s, helm, Docker Desktop | off |
| `brew-media` | ffmpeg, imagemagick, yt-dlp, mkvtoolnix, tesseract, qpdf | off |
| `brew-apps` | Ghostty, Chrome, Zed | off |
| `links` | symlink zshrc, zprofile, p10k.zsh, .vimrc, .gemrc, tool-versions (existing files backed up as `*.bak.<ts>`) | on |
| `omz` | oh-my-zsh | on |
| `git` | include shared `gitconfig` (aliases, pull.rebase, ...) from `~/.gitconfig` | on |
| `gpg` | gpg-agent with pinentry-mac | on |
| `vim` | vim-plug + plugins | on |
| `asdf-plugins` | install nodejs/ruby from `~/.tool-versions` | off |
| `defaults` | macOS defaults (Finder, key repeat) | off |
| `claude` | Claude Code via native installer (`mac/claude.sh`) | on |

Package groups live in `mac/packages/*.Brewfile`; edit those to change what each group installs.

Machine-specific or work config (tokens, internal tools) goes in `~/.zshrc.local`
(untracked; seeded from `zshrc.local.example`). Git identity stays in `~/.gitconfig`.

## Layout

| Path | Purpose |
| --- | --- |
| `zshrc`, `zprofile`, `p10k.zsh` | Shell config (macOS + Linux) |
| `.aliasrc` | Aliases; BSD/GNU and package-manager differences handled by OS |
| `gitconfig` | Shared git settings (no identity) |
| `tool-versions` | asdf versions |
| `mac/` | macOS setup, package groups, Claude Code installer |
| `ubuntu/`, `arch/` | Older Linux setup scripts (not modernized) |
| `notes` | nginx + letsencrypt reference |
