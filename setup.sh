#!/usr/bin/env bash
# Bootstrap a new machine:
#   git clone https://github.com/isaacdomini/dotfiles.git ~/dotfiles && bash ~/dotfiles/setup.sh
# Re-runnable. Set GIT_EMAIL / GIT_NAME to override the defaults below.
set -euo pipefail

DOTFILES="${DOTFILES:-$HOME/dotfiles}"
GIT_NAME="${GIT_NAME:-Isaac Domini}"
GIT_EMAIL="${GIT_EMAIL:-7013557+isaacdomini@users.noreply.github.com}"
SSH_KEY="$HOME/.ssh/id_ed25519_github"

die() { printf '\n%s\n' "$*" >&2; exit 2; }

case "$(uname -s)" in
  Darwin) os=mac ;;
  Linux)
    if   command -v apt-get >/dev/null; then os=ubuntu
    elif command -v pacman  >/dev/null; then os=arch
    else die "Unsupported Linux distro (need apt-get or pacman)"; fi ;;
  *) die "Unsupported OS: $(uname -s)" ;;
esac
echo "Detected: $os"

# --- fetch dotfiles if not already present (public repo -> https, no auth needed)
if [[ ! -d "$DOTFILES/.git" ]]; then
  if [[ "$os" == mac ]] && ! xcode-select -p >/dev/null 2>&1; then
    echo "Installing Xcode command line tools (a dialog will appear; re-run this script when it finishes)..."
    xcode-select --install || true
    exit 0
  fi
  git clone https://github.com/isaacdomini/dotfiles.git "$DOTFILES"
fi

# --- base tooling
case "$os" in
  ubuntu) sudo apt-get update && sudo apt-get install -y git openssh-client openssh-server curl ;;
  arch)   sudo pacman -S --needed --noconfirm git openssh curl ;;
  mac)
    if ! xcode-select -p >/dev/null 2>&1; then
      xcode-select --install || true
      echo "Re-run this script once the command line tools finish installing."
      exit 0
    fi ;;
esac

# --- SSH key (skipped if present)
mkdir -p "$HOME/.ssh" && chmod 700 "$HOME/.ssh"
if [[ ! -f "$SSH_KEY" ]]; then
  ssh-keygen -t ed25519 -C "$GIT_EMAIL" -f "$SSH_KEY"
fi
if ! grep -qs "$SSH_KEY" "$HOME/.ssh/config" 2>/dev/null; then
  {
    echo "Host github.com"
    echo "  AddKeysToAgent yes"
    [[ "$os" == mac ]] && echo "  UseKeychain yes"
    echo "  IdentityFile $SSH_KEY"
    echo
  } >> "$HOME/.ssh/config"
  chmod 600 "$HOME/.ssh/config"
fi
eval "$(ssh-agent -s)" >/dev/null
if [[ "$os" == mac ]]; then ssh-add --apple-use-keychain "$SSH_KEY" 2>/dev/null || ssh-add "$SSH_KEY"
else ssh-add "$SSH_KEY"; fi

# --- git identity
git config --global user.name  "$GIT_NAME"
git config --global user.email "$GIT_EMAIL"
git config --global init.defaultBranch main
git config --global pull.rebase true
# Only force signing once a signing key exists, otherwise every commit fails.
if gpg --list-secret-keys --keyid-format=long 2>/dev/null | grep -q '^sec'; then
  git config --global commit.gpgsign true
else
  echo "NOTE: no GPG secret key found; commit signing NOT enabled. Create one, then run:"
  echo "      git config --global user.signingkey <KEYID> && git config --global commit.gpgsign true"
fi

# --- OS-specific full setup (optional)
if [[ -t 0 ]]; then
  read -r -n1 -p "Run full $os setup? [y/N] " doit; echo
else
  doit=n
fi
case "$doit" in
  y|Y) bash "$DOTFILES/$os/fullsetup.sh" ;;
  *)   echo "Skipped. Run later: bash $DOTFILES/$os/fullsetup.sh" ;;
esac

# --- GitHub CLI login (after full setup so gh is installed on mac)
if command -v gh >/dev/null && ! gh auth status >/dev/null 2>&1; then
  gh auth login
fi
