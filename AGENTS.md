# Agent instructions

## README

When a change alters what a setup script installs, the order it runs in, or a command, flag, file or path that `README.md` mentions, update `README.md` in the same commit. Point to the file that sets a version rather than copying the version number into the README.

## Commit messages

Write every commit subject as `<area>: <summary>`:

- **area**: the one part of the repo the change is mainly about, in lowercase. When a commit touches several parts, use the main one rather than listing several.
- **summary**: a short phrase saying what changed, in lowercase except for names and acronyms (`Ubuntu`, `PATH`). Aim for about 50 characters and never go over 72.
- **body**: optional. Leave it out unless the reason for the change isn't obvious from the diff.

Areas, matched to the paths they cover:

| Area | Covers |
|---|---|
| `vim` | `neovim/` and anything else Neovim-related (never `nvim` or `neovim`) |
| `setup` | `setup-*.sh`, `setup_steps/`, `stow_all`, `tests/` |
| `zsh`, `bash`, `git`, `i3`, `tmux`, `alacritty`, `rofi`, `dunst`, `picom`, `mise` | the Stow package with that name |
| `agents` | `AGENTS.md`, `CLAUDE.md` |
| `system` | changes spread across the desktop that fit no single package |

For any other Stow package, use the package's directory name as the area.

Examples from the history:

```
vim: use gitsigns to do git blame
zsh: include `.npm-global/bin` in path
git: auto-track branches when they are pushed
setup: deprecate arch script and add clipboard packages
i3: fix external monitor control
```

Model new subjects on these examples rather than on the latest `git log`: many commits from 2026 left out the area prefix.
