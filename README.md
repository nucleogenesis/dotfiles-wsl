# dotfiles-wsl

Work-laptop environment: WSL2 Ubuntu + zsh + tmux + neovim (Vue 3/TS + Django/uv).

```sh
git clone <this repo> ~/dotfiles && ~/dotfiles/bootstrap.sh
```

Then do the manual steps it prints at the end (.wslconfig, Nerd Font, `wsl --shutdown`).

## Layout

| Path | Linked to |
|---|---|
| `zsh/.zshrc` | `~/.zshrc` (secrets / machine-local → `~/.zshrc.local`) |
| `tmux/.tmux.conf`, `tmux/scratch.conf`, `tmux/scripts/` | `~/.tmux.conf`, `~/.tmux/…` |
| `starship/starship.toml` | `~/.config/starship.toml` |
| `nvim/` | `~/.config/nvim` |
| `git/delta.gitconfig` | `[include]`d from `~/.gitconfig` |
| `windows/wsl.conf` | copied to `/etc/wsl.conf` |
| `windows/.wslconfig` | copy by hand to `C:\Users\<you>\.wslconfig` |
| `Brewfile` | `brew bundle` |

## Rules of thumb on WSL

- **Code lives in `~/`**, never `/mnt/c/...`. Crossing the 9P boundary makes git/node_modules ~10× slower.
- Windows PATH is **not** appended (`wsl.conf`); `explorer.exe`, `clip.exe`, `cmd.exe`, `powershell.exe`, `code` are shimmed in `~/.local/bin`. Add more there as needed.
- **Clipboard**: copying (tmux copy-mode `y`, mouse select, nvim yank) goes out via OSC 52 to Windows Terminal. Paste from Windows with Ctrl+Shift+V. In nvim, `"+p` pastes nvim's own last yank (WT can't answer OSC 52 reads).
- `,open <file|url>` / `$BROWSER` = `wslview` (Windows default app).
- WSL stops the distro when idle → tmux server dies. `,tmux` + continuum + the resurrect hook bring sessions back.

## Shell keys

- **Tab**: inline zsh completion; Tab again → small grid; Shift-Tab back.
- **→ / Ctrl-F**: accept autosuggestion.
- **Ctrl-R**: fzf history · **Ctrl-T**: fzf file → inserts path · **Alt-C**: fzf dir → cd.
- **Ctrl-X Ctrl-E**: edit current command in nvim · **Ctrl-B**: clear screen.
- `z <dir>` / `zi`: zoxide jump.

## tmux keys (prefix `C-a`)

`C-a Enter` sessionx · `C-a C-a` scratch popup · `C-a "`/`%` splits in cwd · `C-a C-s`/`C-r` resurrect save/restore · `C-h/j/k/l` across nvim splits and panes.
