# dotfiles-wsl

Work-laptop environment: WSL2 Ubuntu + zsh + tmux + neovim (Vue 3/TS + Django/uv) + starship.

Setup is manual and step-by-step: **[SETUP.md](SETUP.md)**.

## Layout

| Path | Goes to |
|---|---|
| `zsh/.zshrc` | `~/.zshrc` (secrets / machine-local → `~/.zshrc.local`) |
| `tmux/.tmux.conf`, `tmux/scratch.conf`, `tmux/scripts/` | `~/.tmux.conf`, `~/.tmux/…` |
| `starship/starship.toml` | `~/.config/starship.toml` |
| `nvim/` | `~/.config/nvim` |
| `git/delta.gitconfig` | `[include]`d from `~/.gitconfig` |
| `windows/wsl.conf` | `/etc/wsl.conf` |
| `windows/.wslconfig` | `C:\Users\<you>\.wslconfig` |

## Shell keys

- **Tab**: inline zsh completion; Tab again → small grid; Shift-Tab back.
- **→ / Ctrl-F**: accept autosuggestion.
- **Ctrl-R**: fzf history · **Ctrl-T**: fzf file → inserts path · **Alt-C**: fzf dir → cd.
- **Ctrl-X Ctrl-E**: edit current command in nvim · **Ctrl-B**: clear screen.
- `z <dir>` / `zi`: zoxide jump.

## tmux keys (prefix `C-a`)

`C-a Enter` sessionx · `C-a C-a` scratch popup · `C-a "`/`%` splits in cwd · `C-a C-s`/`C-r` resurrect save/restore · `C-h/j/k/l` across nvim splits and panes.

## Clipboard

Copying (tmux `y`, mouse select, nvim yank) reaches the Windows clipboard via OSC 52. Paste from Windows with Ctrl+Shift+V. Inside nvim, `"+p` pastes nvim's own last yank.
