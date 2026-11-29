# vi: set ft=sh :
mkdir ~/opt
mkdir ~/src
mkdir -p ~/.local/share

#sudo cp ~/.dotfiles/common/safe-rm.conf /etc/safe-rm.conf

mv ~/.Xresources ~/.Xresources.original
mv ~/.gtkrc-2.0 ~/.gtkrc-2.0.original
mv ~/.config/gtk-3.0 ~/.config/gtk-3.0.original
mv ~/.config/dunst ~/.config/dunst.original
mv ~/.config/picom.conf ~/.config/picom.conf.orig

sudo pacman -Syu

sudo pacman -S --noconfirm pacaur stow

if bash ~/.dotfiles/stow_all; then
  python3 ~/.local/share/claude-notifications/notifications.py --install || echo "Warning: Claude notification setup had issues"
fi

pacaur -S --noconfirm \
  alacritty \
  aspell-en \
  aws-cli \
  chromium \
  chruby \
  docker \
  docker-compose \
  dunst-git \
  enpass-bin \
  evince \
  feh \
  firefox \
  gcalcli \
  gdk-pixbuf2 \
  gitflow-avh \
  glib2 \
  heroku-cli \
  i3blocks \
  mosh \
  ncdu \
  nemo \
  neovim \
  nerd-fonts-complete \
  nodejs \
  openssh \
  pa-applet \
  pavucontrol \
  pgcli-git \
  pulseaudio-bluetooth \
  pulseaudio-equalizer \
  python-neovim \
  python-websocket-client \
  gammastep \
  ripgrep \
  rofi \
  ruby-install \
  safe-rm \
  scrot \
  signal-desktop \
  speedtest-cli \
  teensy-loader-cli \
  tig \
  tmate \
  tmux \
  ttf-fantasque-sans-mono \
  ttf-monaco \
  ttf-victor-mono \
  universal-ctags-git \
  unzip \
  urlview-git \
  weechat \
  xclip \
  youtube-dl \
  zsh \
  zsh-syntax-highlighting \
  rg \
  rose-pine-gtk-theme
  fd \

fc-cache -f -v

sudo systemctl enable sshd
sudo systemctl enable docker.service
sudo usermod -aG docker $USER

. ~/.dotfiles/setup_steps/shell.sh
. ~/.dotfiles/setup_steps/ruby.sh
. ~/.dotfiles/setup_steps/gtk.sh
. ~/.dotfiles/setup_steps/tmux_plugins.sh

