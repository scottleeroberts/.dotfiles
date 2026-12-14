#!/bin/bash
# APT package installation for Ubuntu
set -eu

install_group() {
  local group=$1
  shift
  sudo apt install -y "$@" || {
    local status=$?
    printf 'APT install failed for %s (exit %s): %s\n' "$group" "$status" "$*" >&2
    exit "$status"
  }
}

echo "Installing APT packages..."

# Core system tools
install_group "core tools" \
  build-essential \
  git \
  curl \
  wget \
  stow \
  zsh \
  zsh-syntax-highlighting \
  tmux \
  openssh-client \
  unzip \
  ripgrep \
  xclip \
  xsel

# i3 window manager and utilities
install_group "i3 desktop" \
  i3 \
  i3blocks \
  i3lock \
  i3status \
  rofi \
  dunst \
  picom \
  feh \
  scrot \
  arandr

# Audio/Video
install_group "audio/video" \
  pavucontrol \
  alsa-utils

# Desktop applications
install_group "desktop applications" \
  firefox \
  evince \
  nemo

# Rex Rune runtime.
install_group "Rex Rune" \
  ca-certificates \
  fontconfig \
  libegl1 \
  libgl1 \
  libvulkan1 \
  libwayland-cursor0 \
  libwayland-egl1 \
  libx11-xcb1 \
  libxcb-shape0 \
  libxcb-xfixes0 \
  libxkbcommon-x11-0 \
  ncurses-bin \
  xdg-utils

# Development tools
install_group "development tools" \
  aspell \
  aspell-en

# Fonts
install_group "fonts" \
  fonts-dejavu-core \
  fonts-dejavu-mono \
  fonts-liberation \
  fonts-noto-core \
  fonts-noto-mono \
  fonts-noto-color-emoji \
  fonts-ubuntu

# Lilex Nerd Font (used by Rex Rune and Alacritty)
echo "Installing Lilex Nerd Font..."
mkdir -p ~/.local/share/fonts/lilex
LILEX_ZIP=$(mktemp)
trap 'rm -f -- "$LILEX_ZIP"' EXIT
curl -fsSL -o "$LILEX_ZIP" "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/Lilex.zip"
unzip -o "$LILEX_ZIP" 'LilexNerdFontMono-*' -d ~/.local/share/fonts/lilex/

# Font cache rebuild
fc-cache -f -v

echo "APT packages installed successfully"

# ARCHIVED: Not installed on current machine
# Uncomment if needed for your use case

# Cloud/Platform CLIs
# sudo apt install -y awscli  # Use aws-cli from pip instead
# sudo snap install heroku --classic

# Database Tools
# pip install pgcli  # PostgreSQL CLI with autocompletion

# Media/Communication
# sudo snap install signal-desktop --classic
# sudo apt install -y weechat  # IRC client

# Development utilities
# sudo apt install -y mosh  # Mobile shell
# sudo apt install -y ncdu  # Disk usage analyzer (use btop instead)
# pip install youtube-dl  # Video downloader (or yt-dlp)

# Fonts (replaced by system fonts)
# Manual font installation if needed:
# - Fantasque Sans Mono
# - Monaco
# - Victor Mono
# - Nerd Fonts (install from https://www.nerdfonts.com/)

# PulseAudio extensions
# sudo apt install -y pulseaudio-equalizer
# sudo apt install -y pulseaudio-bluetooth

# Security/Safety
# sudo apt install -y safe-rm  # Safer rm command

# Niche hardware tools
# sudo apt install -y teensy-loader-cli  # For Teensy hardware

# Alternative package managers
# gcalcli  # Google Calendar CLI - install via pip if needed

# Color temperature (redshift/gammastep)
# sudo apt install -y gammastep  # Blue light filter (if not using Flux/similar)
