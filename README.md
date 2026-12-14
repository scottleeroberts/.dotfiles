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
`bash setup-ubuntu.sh --simulate`. Setup never moves or overwrites existing
files: if Stow reports a conflict, it stops before installing anything else.
Back up or merge the listed files, then rerun.

The script will, in order:
- Install system packages via APT (i3, rofi, dunst, fonts including Lilex Nerd Font, etc.)
- Install Rex, Rex Rune, and the Rex navigator for Neovim
- Deploy dotfiles via GNU Stow
- Install Homebrew and development tools (gh, tig, fzf, btop, mise, Python, etc.; see `setup_steps/homebrew.sh`)
- Install Alacritty via snap
- Install Node.js from NodeSource and Neovim via bob (see `setup_steps/version_managers.sh`)
- Configure Docker
- Set ZSH as default shell
- Install Ruby via mise
- Install Claude Code, deploy the `claude-config` checkout, and register the notification hooks

### Post-Installation

1. **Log out and log back in** for group changes (Docker) to take effect
2. Start a new terminal to load ZSH configuration
3. Run `claude` and sign in, then install plugins from inside Claude Code:
   ```
   /plugin marketplace add https://github.com/EveryInc/compound-engineering-plugin
   /plugin marketplace add thedotmack/claude-mem
   /plugin install compound-engineering
   /plugin install claude-mem
   ```
4. Verify installations:
   ```bash
   ruby --version    # Project version, or the global one in mise/.config/mise/config.toml
   nvim --version    # Should show latest stable
   node --version    # NodeSource line set in setup_steps/version_managers.sh
   docker --version  # Should work without sudo
   claude --version  # Verify Claude Code
   rex version
   rex-rune --version
   ```

### Validation Checklist

After running the setup script, verify:

- [ ] ZSH is the default shell: `echo $SHELL` → `/usr/bin/zsh`
- [ ] Homebrew is installed: `brew --version`
- [ ] Ruby via mise: `ruby --version`
- [ ] Neovim (latest stable) via bob: `nvim --version`
- [ ] Node from NodeSource: `node --version`
- [ ] Python from Homebrew: `python3 --version`
- [ ] Docker without sudo: `docker ps` (no permission error)
- [ ] GitHub CLI: `gh --version`
- [ ] Rex Rune opens with **Super+Enter**, and your regular Zsh prompt and aliases load in its panes
- [ ] Alacritty: `alacritty --version`
- [ ] i3 is running: `i3 --version`
- [ ] Dotfiles are stowed: `ls -la ~/ | grep "^l"` (check for symlinks)
- [ ] Claude Code: `claude --version`
- [ ] Claude config: `ls -la ~/.claude/skills`
- [ ] Git configuration: `git config user.email`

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

## Setup for Arch-based systems

These instructions are for a fresh Manjaro i3 edition install, using `setup-arch.sh`.

Before running the below commands make sure you can clone from GitHub by adding your SSH key to your profile.

```bash
git clone git@github.com:scottleeroberts/.dotfiles.git ~/.dotfiles
cd ~/.dotfiles
bash setup-arch.sh
```

Use `bash setup-arch.sh --simulate` with Stow installed to preview links
without running the installer. If Stow reports conflicts, back up or merge
the listed files and rerun the script. Setup installs Rex and Rex Rune
before deploying dotfiles. It also installs Claude Code and deploys the
separate `claude-config` checkout before registering the notification hooks.
Install any extra AUR applications or fonts, such as Enpass or Monaco, separately.

Note: rtl88x2bu-dkms-git needed for USB WiFi adapter in Arch.

## Everyday use

`git up` fetches remotes and fast-forwards branches with a configured upstream.
Local branches with missing or divergent upstreams are preserved.

### Rex Rune

**Super+Enter** opens Rex Rune. The launcher starts your personal Rex server
on demand and returns to the last session. Rune creates its preferences
from `~/.config/rex/rune-defaults.json` on first launch and saves subsequent
changes to `~/.config/rex-rune/workspace.json`.

Rex panes use your regular Zsh startup files, including the Filthy prompt,
Git aliases, and `wd`. In Rune, press **Ctrl+Space**, then **s** to switch
sessions, or **Ctrl+Shift+N** to create one. In Neovim, **Ctrl+h/j/k/l**
moves through splits and continues into the adjacent Rex pane at the edge.

Run `opentmux` when you want the tmux session picker. To opt into automatic
tmux launch from other terminals, set `DOTFILES_AUTO_TMUX=1` in
`~/.zshrc.local`.

For an existing dotfiles installation, deploy just the Rex package from
the checkout. The pins for Rex, Rune and the navigator are in
[`setup_steps/rex.sh`](setup_steps/rex.sh).

```bash
bash setup_steps/stow_packages.sh "$PWD" "$HOME" --simulate rex
bash setup_steps/rex.sh
bash setup_steps/stow_packages.sh "$PWD" "$HOME" rex
i3-msg reload
```
