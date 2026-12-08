#!/usr/bin/env bash
# macOS setup with selectable components. Safe to re-run. Works with macOS's bash 3.2.
#
#   fullsetup.sh              interactive menu
#   fullsetup.sh --all        everything
#   fullsetup.sh --only a,b   just these components (non-interactive)
#   fullsetup.sh --list       show components
set -euo pipefail
DOTFILES="${DOTFILES:-$HOME/dotfiles}"
MAC="$DOTFILES/mac"

# ---- component registry: name | default(1/0) | description -----------------
COMPONENTS=(
  "brew-core|1|Core CLI: git, gh, gnupg, vim, ripgrep, fzf, p10k, zsh plugins, Nerd Font"
  "brew-dev|0|Dev runtimes: asdf, uv, libpq, pkgconf"
  "brew-cloud|0|Cloud/k8s: azure-cli, kubectl, kubectx, k9s, helm, Docker Desktop"
  "brew-media|0|Media/doc tools: ffmpeg, imagemagick, yt-dlp, mkvtoolnix, tesseract, qpdf"
  "brew-apps|0|GUI apps: Ghostty, Chrome, Zed"
  "links|1|Symlink dotfiles (zshrc, zprofile, p10k, vimrc, gemrc, tool-versions)"
  "omz|1|oh-my-zsh"
  "git|1|Include shared git config (aliases, pull.rebase, ...)"
  "gpg|1|gpg-agent with pinentry-mac (needed for commit signing)"
  "vim|1|vim-plug + plugins"
  "asdf-plugins|0|asdf plugins + runtimes from ~/.tool-versions (nodejs, ruby)"
  "defaults|0|macOS defaults (Finder path bar, key repeat, show extensions)"
  "claude|1|Claude Code (native installer)"
)
n=${#COMPONENTS[@]}
name_of() { local e="${COMPONENTS[$1]}"; echo "${e%%|*}"; }
desc_of() { local e="${COMPONENTS[$1]}"; echo "${e##*|}"; }
def_of()  { local e="${COMPONENTS[$1]}"; e="${e#*|}"; echo "${e%%|*}"; }

selected=()
for ((i=0; i<n; i++)); do selected[i]=$(def_of "$i"); done

list() { for ((i=0; i<n; i++)); do printf '  %-13s %s\n' "$(name_of "$i")" "$(desc_of "$i")"; done; }

set_only() {
  for ((i=0; i<n; i++)); do selected[i]=0; done
  local IFS=','; local want
  for want in $1; do
    local found=0
    for ((i=0; i<n; i++)); do
      if [[ "$(name_of "$i")" == "$want" ]]; then selected[i]=1; found=1; fi
    done
    if [[ $found -eq 0 ]]; then echo "Unknown component: $want" >&2; list >&2; exit 1; fi
  done
}

menu() {
  local input
  while true; do
    printf '\nSelect components (number toggles, a=all, n=none, enter=install, q=quit)\n\n'
    for ((i=0; i<n; i++)); do
      local mark=" "; [[ ${selected[i]} -eq 1 ]] && mark="x"
      printf '  %2d) [%s] %-13s %s\n' $((i+1)) "$mark" "$(name_of "$i")" "$(desc_of "$i")"
    done
    printf '\n> '
    read -r input || exit 1
    case "$input" in
      "")  return 0 ;;
      q|Q) exit 0 ;;
      a|A) for ((i=0; i<n; i++)); do selected[i]=1; done ;;
      n|N) for ((i=0; i<n; i++)); do selected[i]=0; done ;;
      *)
        local tok
        for tok in $input; do
          if [[ $tok =~ ^[0-9]+$ ]] && (( tok >= 1 && tok <= n )); then
            selected[tok-1]=$(( 1 - selected[tok-1] ))
          fi
        done ;;
    esac
  done
}

# ---- args -------------------------------------------------------------------
interactive=1
while [[ $# -gt 0 ]]; do
  case "$1" in
    --list) list; exit 0 ;;
    --all)  for ((i=0; i<n; i++)); do selected[i]=1; done; interactive=0 ;;
    --only) shift; set_only "${1:?--only needs a comma-separated list}"; interactive=0 ;;
    -h|--help) sed -n '2,8p' "$0"; exit 0 ;;
    *) echo "Unknown option: $1" >&2; exit 1 ;;
  esac
  shift
done
if [[ $interactive -eq 1 ]]; then
  if [[ -t 0 ]]; then menu; else echo "No TTY: using defaults (use --all or --only)"; fi
fi

is_on() { local i; for ((i=0; i<n; i++)); do
  if [[ "$(name_of "$i")" == "$1" ]]; then [[ ${selected[i]} -eq 1 ]]; return; fi; done; return 1; }

# ---- helpers ----------------------------------------------------------------
ensure_brew() {
  if ! command -v brew >/dev/null 2>&1; then
    for p in /opt/homebrew/bin/brew /usr/local/bin/brew; do [[ -x $p ]] && eval "$($p shellenv)" && break; done
  fi
  if ! command -v brew >/dev/null 2>&1; then
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    for p in /opt/homebrew/bin/brew /usr/local/bin/brew; do [[ -x $p ]] && eval "$($p shellenv)" && break; done
  fi
}

link() {
  local src="$1" dst="$2"
  if [[ -L $dst && "$(readlink "$dst")" == "$src" ]]; then return 0; fi
  if [[ -e $dst || -L $dst ]]; then mv "$dst" "$dst.bak.$(date +%s)"; fi
  ln -s "$src" "$dst"
  echo "linked $dst -> $src"
}

# ---- run --------------------------------------------------------------------
any_brew=0
for c in brew-core brew-dev brew-cloud brew-media brew-apps gpg vim; do is_on "$c" && any_brew=1; done
if [[ $any_brew -eq 1 ]]; then ensure_brew; brew update; fi

for grp in core dev cloud media apps; do
  if is_on "brew-$grp"; then echo "==> brew-$grp"; brew bundle --file="$MAC/packages/$grp.Brewfile"; fi
done

if is_on omz && [[ ! -d "$HOME/.oh-my-zsh" ]]; then
  echo "==> oh-my-zsh"
  RUNZSH=no CHSH=no KEEP_ZSHRC=yes sh -c \
    "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
fi

if is_on links; then
  echo "==> links"
  link "$DOTFILES/zshrc"         "$HOME/.zshrc"
  link "$DOTFILES/zprofile"      "$HOME/.zprofile"
  link "$DOTFILES/p10k.zsh"      "$HOME/.p10k.zsh"
  link "$DOTFILES/.vimrc"        "$HOME/.vimrc"
  link "$DOTFILES/.gemrc"        "$HOME/.gemrc"
  link "$DOTFILES/tool-versions" "$HOME/.tool-versions"
  [[ -e $HOME/.zshrc.local ]] || cp "$DOTFILES/zshrc.local.example" "$HOME/.zshrc.local"
fi

if is_on git; then
  echo "==> git"
  git config --global --get-all include.path | grep -qxF "$DOTFILES/gitconfig" \
    || git config --global --add include.path "$DOTFILES/gitconfig"
fi

if is_on gpg; then
  echo "==> gpg"
  mkdir -p "$HOME/.gnupg" && chmod 700 "$HOME/.gnupg"
  if ! grep -qs "pinentry-program" "$HOME/.gnupg/gpg-agent.conf" 2>/dev/null; then
    echo "pinentry-program $(brew --prefix)/bin/pinentry-mac" >> "$HOME/.gnupg/gpg-agent.conf"
  fi
  gpgconf --kill gpg-agent || true
fi

if is_on vim && [[ ! -f "$HOME/.vim/autoload/plug.vim" ]]; then
  echo "==> vim"
  curl -fsSLo "$HOME/.vim/autoload/plug.vim" --create-dirs \
    https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim
  vim +PlugInstall +qall </dev/null || true
fi

if is_on asdf-plugins; then
  echo "==> asdf"
  if command -v asdf >/dev/null 2>&1 && [[ -f "$HOME/.tool-versions" ]]; then
    while read -r tool _; do
      [[ -z $tool || $tool == \#* ]] && continue
      asdf plugin add "$tool" || true
    done < "$HOME/.tool-versions"
    (cd "$HOME" && asdf install)
  else
    echo "asdf or ~/.tool-versions missing; select brew-dev and links first"
  fi
fi

if is_on defaults; then
  echo "==> defaults"
  defaults write NSGlobalDomain AppleShowAllExtensions -bool true
  defaults write com.apple.finder ShowPathbar -bool true
  defaults write com.apple.finder _FXSortFoldersFirst -bool true
  defaults write NSGlobalDomain NSAutomaticSpellingCorrectionEnabled -bool false
  defaults write NSGlobalDomain KeyRepeat -int 2
  defaults write NSGlobalDomain InitialKeyRepeat -int 15
  killall Finder >/dev/null 2>&1 || true
fi

if is_on claude; then echo "==> claude"; bash "$MAC/claude.sh"; fi

echo
echo "Done. Open a new terminal (set the terminal font to 'Hack Nerd Font' for prompt glyphs)."
