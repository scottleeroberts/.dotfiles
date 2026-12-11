# dotfiles

## Setup for Ubuntu

These instructions are for a fresh Ubuntu installation (tested on Ubuntu 24.04+).

### Prerequisites

1. Install Ubuntu (minimal or full installation)
2. Update system: `sudo apt update && sudo apt upgrade -y`
3. Install Git: `sudo apt install -y git`
4. Add your SSH key to GitHub for cloning repositories

### Installation

```bash
# Clone dotfiles
git clone git@github.com:scottleeroberts/.dotfiles.git ~/.dotfiles
cd ~/.dotfiles

# Run setup script
bash setup-ubuntu.sh
```

The installer also works from a checkout outside `~/.dotfiles`. With GNU Stow
installed, preview the links and check for conflicts with
`bash setup-ubuntu.sh --simulate`. If a path conflicts, back it up or merge it
manually, then rerun. Setup leaves existing files and backups in place.

To override the shared Git identity on a machine, set it in `~/.gitconfig.local`.

```bash
git config --file ~/.gitconfig.local user.name "Your Name"
git config --file ~/.gitconfig.local user.email "you@example.com"
```

`git up` fetches remotes and fast-forwards branches with a configured upstream.
Local branches with missing or divergent upstreams are preserved.

Zsh offers the tmux session picker in local interactive terminals. Run
`opentmux` to open it manually. Set `DOTFILES_AUTO_TMUX=0` in
`~/.zshrc.local` to disable automatic launch, or set it to `1` to also
offer the picker over interactive SSH.

The script will:
- Install system packages via APT (i3, rofi, dunst, fonts, etc.)
- Install Homebrew and development tools (gh, tig, fzf, btop, etc.)
- Set up version managers (bob for Neovim, mise for Ruby)
- Configure Docker
- Deploy dotfiles via GNU Stow
- Clone and deploy Claude Code configuration
- Set ZSH as default shell

### Post-Installation

1. **Log out and log back in** for group changes (Docker) to take effect
2. Start a new terminal to load ZSH configuration
3. Configure Claude Code:
   ```bash
   # Add API credentials
   vim ~/.claude/.credentials.json

   # Install plugins
   /plugin marketplace add https://github.com/EveryInc/compound-engineering-plugin
   /plugin marketplace add thedotmack/claude-mem
   /plugin install compound-engineering
   /plugin install claude-mem
   ```
4. Verify installations:
   ```bash
   ruby --version    # Should show the project version or global Ruby 4.0.4
   nvim --version    # Should show latest stable
   node --version    # Should show latest v24.x LTS
   docker --version  # Should work without sudo
   claude --version  # Verify Claude Code
   ```

### Validation Checklist

After running the setup script, verify:

- [ ] ZSH is the default shell: `echo $SHELL` → `/usr/bin/zsh`
- [ ] Homebrew is installed: `brew --version`
- [ ] Ruby via mise: `ruby --version`
- [ ] Neovim (latest stable) via bob: `nvim --version`
- [ ] Node v24.x LTS (latest): `node --version`
- [ ] Python 3.13.x: `python3 --version`
- [ ] Docker without sudo: `docker ps` (no permission error)
- [ ] GitHub CLI: `gh --version`
- [ ] Alacritty: `alacritty --version`
- [ ] i3 is running: `i3 --version`
- [ ] Dotfiles are stowed: `ls -la ~/ | grep "^l"` (check for symlinks)
- [ ] Claude Code: `claude --version`
- [ ] Claude config: `ls -la ~/.claude/skills`
- [ ] Git configuration: `git config --show-origin --get user.name`

### Optional Components

#### Claude Code notifications in tmux on Linux

The Ubuntu and Arch setup scripts stow the notification script and register its Claude hooks.
For an existing installation, stow the module and register the hooks:

```bash
bash setup_steps/stow_packages.sh "$PWD" "$HOME" claude-notifications
python3 ~/.local/share/claude-notifications/notifications.py --install
tmux source-file "$PWD/tmux/.tmux.conf"
```

Start a fresh `claude` session. The tab shows a cyan moon while any split is
working, a yellow bubble when input is needed and no split is working, and a
green checkmark when a reply is ready. Desktop alerts use `notify-send` and
also work outside tmux. Input requests ring the pane’s terminal bell so
Alacritty can mark its i3 tab or workspace urgent while it is unfocused.

If you tried the earlier Code-Notify setup, use `cn off claude` before switching.
Check `/hooks` for any other older notification commands to avoid duplicate
toasts. The installer preserves unrelated settings and hooks.

Run `python3 ~/.local/share/claude-notifications/notifications.py --disable` to remove these hooks.
An interruption without a Claude hook event can leave the working marker up
until the next prompt, session exit, or pane closure.

#### GTK Theme
To install the Numix Solarized GTK theme:
```bash
source ~/.dotfiles/setup_steps/gtk.sh
```

#### Nerd Fonts
For additional fonts with icon support, visit https://www.nerdfonts.com/ and install manually.

### Notes

- **USB WiFi Adapter (rtl88x2bu)**: Install `rtl88x2bu-dkms-git` if using USB WiFi on Arch-based systems
- **Archived Packages**: See comments in `setup_steps/apt_packages.sh` for packages not installed by default (mosh, ncdu, weechat, etc.)

## Setup for Arch-based systems

For Manjaro/Arch installations, see `setup-arch.sh` (formerly `setup`).

These instructions are for a fresh Manjaro i3 edition install.

Before running the below commands make sure you can clone from GitHub by adding your SSH key to your profile.

```bash
git clone git@github.com:scottleeroberts/.dotfiles.git ~/.dotfiles
cd ~/.dotfiles
bash setup-arch.sh
```

If Stow reports conflicts, back up the listed files and rerun the script.
Setup installs Claude Code and deploys the separate `claude-config` checkout
before registering the notification hooks.
Install any extra AUR applications or fonts, such as Enpass or Monaco, separately.

Note: rtl88x2bu-dkms-git needed for USB WiFi adapter in Arch.
