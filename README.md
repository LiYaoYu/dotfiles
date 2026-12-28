# Yao-Yu's Dotfiles
My dotfiles for Debian/Ubuntu and Arch based Linux systems.

## What's Inside
| Directory | Content |
|---|---|
| `zsh/` | zsh config with [zplug](https://github.com/zplug/zplug) plugins |
| `tmux/` | tmux config |
| `nvim/` | Neovim config with [lazy.nvim](https://github.com/folke/lazy.nvim) (LSP, treesitter, telescope, gitsigns, claudecode.nvim) |
| `herdr/` | [herdr](https://herdr.dev) key config, toggled as a separate tmux session with `C-a H` |
| `git/` | gitconfig and commit message template |
| `kitty/` | kitty terminal config |
| `acpi/` | ACPI event handler |
| `claude/` | Claude Code skills, linked into `~/.claude/skills`. `grilling`, `grill-with-docs` and `domain-modeling` come from [mattpocock/skills](https://github.com/mattpocock/skills), `asd-ste100` from [danyuchn/asd-ste100-skill](https://github.com/danyuchn/asd-ste100-skill) (both MIT, each skill keeps its own `LICENSE`) |
| `tools/` | helper scripts, see below |

### Tools
* `claude-attach-or-start`: used by Neovim and `ca` to start (or reuse) a background Claude Code
  session for the current directory and attach to it.
* `pty-focus-nudge`: wraps `claude attach` so the TUI resyncs its size when the pane
  regains focus.
* `gdrive_sync.py`, `colors.sh`, `useradd.sh`: standalone utilities.

## Installation
Clone this repository and run the installer from its root:
```
./install.sh
```
It installs the required packages (needs `sudo`), then links the configs into
`$HOME` (`~/.zshrc`, `~/.tmux.conf`, `~/.config/nvim`, `~/.config/herdr/config.toml`,
the two scripts above into `~/.local/bin` and each skill into `~/.claude/skills`).
If `claude` is installed, it also installs the `ponytail` and `i-have-adhd` plugins, pinned to a version in `install.sh` on a fresh install (edit it there to upgrade). A machine that already has them keeps its current marketplace: run `claude plugin marketplace remove <name>` first to apply the pin.
`~/.gitconfig` is copied, not linked.
Supported distributions: Ubuntu, elementary, Arch and Manjaro.

## Claude Code token
`CLAUDE_CODE_OAUTH_TOKEN` is not stored in this repository. On the first interactive
zsh start without it, the shell prints how to create one with `claude setup-token`
and saves the pasted value to `~/.zshrc.local` (not tracked by git).
