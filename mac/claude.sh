#!/usr/bin/env bash
# Install Claude Code using Anthropic's native installer (auto-updating, no Node needed).
set -euo pipefail

if command -v claude >/dev/null 2>&1; then
  echo "Claude Code already installed: $(claude --version 2>/dev/null || echo unknown)"
  exit 0
fi

echo "Installing Claude Code..."
if ! curl -fsSL https://claude.ai/install.sh | bash; then
  echo "Native installer failed; falling back to Homebrew cask" >&2
  brew install --cask claude-code
fi

# The native installer puts the binary in ~/.local/bin (the dotfiles .zshrc adds it to PATH).
echo "Done. Run 'claude' in a project directory to log in."
