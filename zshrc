# Portable zshrc (macOS + Linux). Symlinked to ~/.zshrc by mac/fullsetup.sh.
export DOTFILES="${DOTFILES:-$HOME/dotfiles}"

# Homebrew (Apple Silicon or Intel)
for _brew in /opt/homebrew/bin/brew /usr/local/bin/brew /home/linuxbrew/.linuxbrew/bin/brew; do
  [[ -x $_brew ]] && eval "$($_brew shellenv)" && break
done
unset _brew

export PATH="$HOME/.local/bin:$HOME/bin:$PATH"   # ~/.local/bin = Claude Code
export EDITOR=vim
export HISTSIZE=50000 SAVEHIST=50000
setopt HIST_IGNORE_ALL_DUPS SHARE_HISTORY

# oh-my-zsh (theme handled by powerlevel10k below)
if [[ -d "$HOME/.oh-my-zsh" ]]; then
  export ZSH="$HOME/.oh-my-zsh"
  ZSH_THEME=""
  plugins=(git)
  source "$ZSH/oh-my-zsh.sh"
fi

# Prompt
if command -v brew >/dev/null 2>&1; then
  _p10k="$(brew --prefix)/share/powerlevel10k/powerlevel10k.zsh-theme"
  [[ -r $_p10k ]] && source "$_p10k"
  unset _p10k
fi
[[ -r ~/.p10k.zsh ]] && source ~/.p10k.zsh

# GPG needs a tty for pinentry
export GPG_TTY=$(tty)

# Optional tools
command -v asdf >/dev/null && export PATH="${ASDF_DATA_DIR:-$HOME/.asdf}/shims:$PATH"
[[ -r $HOME/.fzf.zsh ]] && source "$HOME/.fzf.zsh"
if command -v brew >/dev/null 2>&1; then
  _b="$(brew --prefix)/share"
  [[ -r $_b/zsh-autosuggestions/zsh-autosuggestions.zsh ]] && source "$_b/zsh-autosuggestions/zsh-autosuggestions.zsh"
  [[ -r $_b/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]] && source "$_b/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
  unset _b
fi

# Aliases and local overrides (untracked, for machine-specific/work config)
source "$DOTFILES/.aliasrc"
[[ -r ~/.zshrc.local ]] && source ~/.zshrc.local
