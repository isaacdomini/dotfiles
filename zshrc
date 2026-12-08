# Portable zshrc (macOS + Linux). Symlinked to ~/.zshrc by mac/fullsetup.sh.
# Machine-specific / work config (tokens, internal tools) goes in ~/.zshrc.local (untracked).
export DOTFILES="${DOTFILES:-$HOME/dotfiles}"

# Powerlevel10k instant prompt: keep at the very top (anything needing console input goes above).
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# Homebrew (Apple Silicon, Intel, Linuxbrew)
for _brew in /opt/homebrew/bin/brew /usr/local/bin/brew /home/linuxbrew/.linuxbrew/bin/brew; do
  if [[ -x $_brew ]]; then eval "$($_brew shellenv)"; break; fi
done
unset _brew

export PATH="$HOME/.local/bin:$HOME/bin:$PATH"   # ~/.local/bin = Claude Code, uv, etc.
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

# Prompt: customize with `p10k configure` (writes ~/.p10k.zsh; dotfiles ships a default)
if command -v brew >/dev/null 2>&1; then
  _p10k="$(brew --prefix)/share/powerlevel10k/powerlevel10k.zsh-theme"
  [[ -r $_p10k ]] && source "$_p10k"
  unset _p10k
fi
[[ -r ~/.p10k.zsh ]] && source ~/.p10k.zsh

# GPG needs a tty for pinentry
export GPG_TTY=$(tty)

# asdf version manager (shims on PATH)
if command -v asdf >/dev/null 2>&1; then
  export PATH="${ASDF_DATA_DIR:-$HOME/.asdf}/shims:$PATH"
fi

# libpq (psql etc.) is keg-only
if command -v brew >/dev/null 2>&1 && [[ -d "$(brew --prefix)/opt/libpq" ]]; then
  _lp="$(brew --prefix)/opt/libpq"
  export PATH="$_lp/bin:$PATH"
  export LDFLAGS="-L$_lp/lib" CPPFLAGS="-I$_lp/include"
  unset _lp
fi

[[ -r $HOME/.fzf.zsh ]] && source "$HOME/.fzf.zsh"
if command -v brew >/dev/null 2>&1; then
  _b="$(brew --prefix)/share"
  [[ -r $_b/zsh-autosuggestions/zsh-autosuggestions.zsh ]] && source "$_b/zsh-autosuggestions/zsh-autosuggestions.zsh"
  [[ -r $_b/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]] && source "$_b/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
  unset _b
fi

# Aliases and local overrides
source "$DOTFILES/.aliasrc"
[[ -r ~/.zshrc.local ]] && source ~/.zshrc.local
