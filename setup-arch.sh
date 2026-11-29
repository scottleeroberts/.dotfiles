#!/usr/bin/env bash
set -e

dotfiles=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
mkdir -p "$HOME/opt" "$HOME/src" "$HOME/.local/share"
export PATH="$HOME/.local/bin:$PATH"

sudo pacman -Syu --needed \
  alacritty aspell-en chromium ctags curl docker docker-compose dunst evince \
  fd feh firefox gammastep git i3-wm i3blocks libnotify make mise mosh ncdu nemo \
  neovim nodejs openssh pavucontrol python python-pynvim python-websocket-client \
  ripgrep rofi ruby scrot signal-desktop speedtest-cli stow tig tmate tmux \
  ttf-fantasque-sans-mono ttf-lilex-nerd unzip weechat xclip yt-dlp zsh \
  zsh-syntax-highlighting

bash "$dotfiles/stow_all"
fc-cache -f -v

sudo systemctl enable sshd
sudo systemctl enable docker.service
sudo usermod -aG docker "$(id -un)"

source "$dotfiles/setup_steps/shell.sh"
source "$dotfiles/setup_steps/ruby.sh"

bash "$dotfiles/setup_steps/claude_config.sh"
python3 "$HOME/.local/share/claude-notifications/notifications.py" --install

source "$dotfiles/setup_steps/gtk.sh"
source "$dotfiles/setup_steps/tmux_plugins.sh"
