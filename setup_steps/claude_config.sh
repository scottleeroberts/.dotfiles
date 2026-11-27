#!/bin/bash
# Claude Code configuration setup
set -euo pipefail

echo "Setting up Claude Code configuration..."

CLAUDE_CONFIG_REPO="${CLAUDE_CONFIG_REPO:-$HOME/scottleeroberts/claude-config}"
CLAUDE_DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"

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

# Keep existing credentials and session data in place. Stow reports conflicts
# before creating links, so the user can reconcile an existing settings file.
mkdir -p -- "$CLAUDE_DIR"
stow --verbose --no-folding --ignore='^\.claude$' --dir="$CLAUDE_CONFIG_REPO" --target="$CLAUDE_DIR" .claude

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
