#!/bin/bash
# Claude Code configuration setup
set -euo pipefail

echo "Setting up Claude Code configuration..."

CLAUDE_CONFIG_REPO="${CLAUDE_CONFIG_REPO:-$HOME/scottleeroberts/claude-config}"
CLAUDE_DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"

# Like the dotfiles packages, this checkout contains home-relative paths.
CLAUDE_DIR="${CLAUDE_DIR%/}"
if [[ "$(basename -- "$CLAUDE_DIR")" != .claude ]]; then
  echo "Claude Stow setup requires a config directory named .claude: $CLAUDE_DIR" >&2
  exit 1
fi

# Install Claude Code if not already installed
if ! command -v claude &> /dev/null; then
  echo "Installing Claude Code CLI..."
  curl -fsSL https://raw.githubusercontent.com/anthropics/claude-code/main/install.sh | bash

  # Add to PATH if not already there
  if ! grep -q '.local/bin' ~/.zshrc 2>/dev/null; then
    echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.zshrc
  fi
else
  echo "Claude Code already installed"
fi

# Clone claude-config repository
if [ ! -d "$CLAUDE_CONFIG_REPO" ]; then
  echo "Cloning claude-config repository..."
  mkdir -p "$(dirname "$CLAUDE_CONFIG_REPO")"
  git clone git@github.com:scottleeroberts/claude-config.git "$CLAUDE_CONFIG_REPO"
else
  echo "claude-config repository already exists"
fi

if [[ ! -f "$CLAUDE_CONFIG_REPO/.stow-local-ignore" ]]; then
  echo "Update $CLAUDE_CONFIG_REPO to the home-relative Stow layout before installing." >&2
  exit 1
fi

# A real .claude directory keeps credentials, history, and plugins local.
if [[ -L "$CLAUDE_DIR" ]]; then
  echo "Replace the Claude config directory symlink with a local directory before installing: $CLAUDE_DIR" >&2
  exit 1
fi
mkdir -p -- "$CLAUDE_DIR"
stow -vv --dir="$(dirname -- "$CLAUDE_CONFIG_REPO")" \
  --target="$(dirname -- "$CLAUDE_DIR")" "$(basename -- "$CLAUDE_CONFIG_REPO")"

echo "Claude configuration deployed successfully"
echo ""
echo "Next steps for Claude Code:"
echo "1. Add API credentials to ~/.claude/.credentials.json"
echo "2. Configure Linear integration if needed"
echo "3. Run 'claude' to verify installation"
echo ""
echo "To install Claude plugins:"
echo "  /plugin marketplace add https://github.com/EveryInc/compound-engineering-plugin"
echo "  /plugin marketplace add thedotmack/claude-mem"
echo "  /plugin install compound-engineering"
echo "  /plugin install claude-mem"
