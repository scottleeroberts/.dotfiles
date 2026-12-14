#!/bin/bash
# Ubuntu i3 Installation Script
# Target: Ubuntu 24.04 desktop

# Exit on error, but allow individual steps to handle their own errors
set -e
dotfiles=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)

if [[ "${1:-}" == --simulate && $# -eq 1 ]]; then
  exec bash "$dotfiles/stow_all" --simulate
fi
if (( $# )); then
  echo "Usage: bash setup-ubuntu.sh [--simulate]" >&2
  exit 2
fi

# Detect if running in Docker
if [ -f /.dockerenv ]; then
  echo "⚠️  Docker environment detected"
  echo "Some features (snap, systemd services) may be skipped"
  echo ""
  export DOCKER_ENV=true
fi

echo "========================================"
echo "  Ubuntu i3 Dotfiles Installation"
echo "========================================"
echo ""

preflight_done=false
if command -v stow >/dev/null 2>&1; then
  bash "$dotfiles/stow_all" --simulate
  preflight_done=true
fi

# Refresh APT metadata without upgrading unrelated packages.
echo ""
echo "Refreshing APT package lists..."
sudo apt update

if ! "$preflight_done"; then
  sudo apt install -y stow
  bash "$dotfiles/stow_all" --simulate
fi
bash "$dotfiles/setup_steps/apt_packages.sh"

echo "Creating directory structure..."
mkdir -p ~/opt ~/src ~/.local/share ~/.local/bin

bash "$dotfiles/setup_steps/rex.sh"

# Deploy dotfiles before setup steps consume their configuration
echo ""
echo "========================================"
echo "  Deploying Dotfiles"
echo "========================================"
echo ""
bash "$dotfiles/stow_all"

# Execute installation steps
echo ""
echo "========================================"
echo "  Installing System Components"
echo "========================================"
echo ""

source "$dotfiles/setup_steps/homebrew.sh" || echo "Warning: Homebrew step had issues"
echo ""

source "$dotfiles/setup_steps/snap_packages.sh" || echo "Warning: Snap packages step had issues"
echo ""

source "$dotfiles/setup_steps/version_managers.sh" || echo "Warning: Version managers step had issues"
echo ""

source "$dotfiles/setup_steps/docker_setup.sh" || echo "Warning: Docker setup step had issues"
echo ""

source "$dotfiles/setup_steps/shell.sh" || echo "Warning: Shell setup step had issues"
echo ""

source "$dotfiles/setup_steps/ruby.sh" || echo "Warning: Ruby setup step had issues"
echo ""

if bash "$dotfiles/setup_steps/claude_config.sh"; then
  python3 ~/.local/share/claude-notifications/notifications.py --install || echo "Warning: Claude notification setup had issues"
else
  echo "Warning: Claude config setup failed. Resolve the reported issue before installing notification hooks."
fi
echo ""

# Optional components (commented by default)
# source "$dotfiles/setup_steps/gtk.sh"

echo ""
echo "========================================"
echo "  APT packages and dotfiles installed"
echo "========================================"
echo ""
echo "Next steps:"
echo "1. Log out and log back in for group changes to take effect"
echo "2. Run 'chsh -s /usr/bin/zsh' if shell wasn't changed"
echo "3. Start a new terminal to load ZSH configuration"
echo "4. Run 'claude' and sign in"
echo ""
echo "To verify installation:"
echo "  ruby --version    # Project version, or the global one in mise/.config/mise/config.toml"
echo "  nvim --version    # Should show latest stable"
echo "  node --version    # NodeSource line set in setup_steps/version_managers.sh"
echo "  docker ps         # Should work without sudo"
echo "  claude --version  # Verify Claude Code"
echo "  rex version"
echo "  rex-rune --version"
echo ""
