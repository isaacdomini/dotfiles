#!/usr/bin/env bash
# macOS full setup. Safe to re-run.
set -euo pipefail
DOTFILES="${DOTFILES:-$HOME/dotfiles}"
MAC="$DOTFILES/mac"

# --- Homebrew ---------------------------------------------------------------
if ! command -v brew >/dev/null 2>&1; then
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
# Apple Silicon: /opt/homebrew, Intel: /usr/local
for p in /opt/homebrew/bin/brew /usr/local/bin/brew; do
  if [[ -x $p ]]; then eval "$($p shellenv)"; break; fi
done

brew update
brew bundle --file="$MAC/Brewfile"

# --- oh-my-zsh (non-interactive; keep our own .zshrc) ------------------------
if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
  RUNZSH=no CHSH=no KEEP_ZSHRC=yes sh -c \
    "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
fi

# --- dotfile symlinks (existing files are backed up, never clobbered) --------
link() {
  local src="$1" dst="$2"
  if [[ -L $dst && "$(readlink "$dst")" == "$src" ]]; then return 0; fi
  if [[ -e $dst || -L $dst ]]; then mv "$dst" "$dst.bak.$(date +%s)"; fi
  ln -s "$src" "$dst"
  echo "linked $dst -> $src"
}
link "$DOTFILES/zshrc"  "$HOME/.zshrc"
link "$DOTFILES/.vimrc" "$HOME/.vimrc"
link "$DOTFILES/.gemrc" "$HOME/.gemrc"

# --- gpg: pinentry-mac so commit signing works ---------------------------------
mkdir -p "$HOME/.gnupg" && chmod 700 "$HOME/.gnupg"
if ! grep -qs "pinentry-program" "$HOME/.gnupg/gpg-agent.conf" 2>/dev/null; then
  echo "pinentry-program $(brew --prefix)/bin/pinentry-mac" >> "$HOME/.gnupg/gpg-agent.conf"
fi
gpgconf --kill gpg-agent || true

# --- vim-plug (replaces the dead apt-vim/pathogen bootstrap) -------------------
if [[ ! -f "$HOME/.vim/autoload/plug.vim" ]]; then
  curl -fsSLo "$HOME/.vim/autoload/plug.vim" --create-dirs \
    https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim
  vim +PlugInstall +qall </dev/null || true
fi

# --- default shell (macOS already defaults to zsh) -----------------------------
[[ "$SHELL" == */zsh ]] || chsh -s /bin/zsh

# --- macOS defaults ------------------------------------------------------------
defaults write NSGlobalDomain AppleShowAllExtensions -bool true
defaults write com.apple.finder ShowPathbar -bool true
defaults write com.apple.finder _FXSortFoldersFirst -bool true
defaults write NSGlobalDomain NSAutomaticSpellingCorrectionEnabled -bool false
defaults write NSGlobalDomain KeyRepeat -int 2
defaults write NSGlobalDomain InitialKeyRepeat -int 15
killall Finder >/dev/null 2>&1 || true

# --- Claude Code ---------------------------------------------------------------
bash "$MAC/claude.sh"

echo
echo "Mac setup complete. Open a new terminal (set iTerm2 font to 'MesloLGS Nerd Font')."
