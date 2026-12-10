#!/usr/bin/env bash
# bootstrap.sh — set up a fresh WSL Ubuntu from this repo. Safe to re-run.
#
#   git clone <this repo> ~/dotfiles && ~/dotfiles/bootstrap.sh
#
# Configs are symlinked into place (edit them in the repo, commit, done).
# Anything already at a target that isn't our symlink is moved to *.bak.<timestamp>.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TS="$(date +%Y%m%d-%H%M%S)"
step() { printf '\n\033[1;34m==> %s\033[0m\n' "$*"; }
warn() { printf '\033[1;33m!! %s\033[0m\n' "$*"; }

if ! grep -qi microsoft /proc/version 2>/dev/null; then
  warn "This doesn't look like WSL. Continuing anyway (Ctrl-C to stop)."; sleep 3
fi

# ── 1. apt: what brew can't or shouldn't own ───────────────────────
step "apt packages"
sudo apt-get update
sudo apt-get install -y \
  build-essential procps curl file git unzip zsh wslu \
  libpq-dev    # psycopg builds (Studio / Postgres)

# ── 2. /etc/wsl.conf ───────────────────────────────────────────────
step "/etc/wsl.conf"
if ! cmp -s "$REPO/windows/wsl.conf" /etc/wsl.conf; then
  if [ -f /etc/wsl.conf ]; then sudo cp /etc/wsl.conf "/etc/wsl.conf.bak.$TS"; fi
  sudo cp "$REPO/windows/wsl.conf" /etc/wsl.conf
  NEED_WSL_RESTART=1
fi

# ── 3. Homebrew + Brewfile ─────────────────────────────────────────
step "Homebrew"
if [ ! -x /home/linuxbrew/.linuxbrew/bin/brew ]; then
  NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
brew bundle --file="$REPO/Brewfile"

# ── 4. Node (Volta) + pnpm ─────────────────────────────────────────
step "Volta / node / pnpm"
export VOLTA_HOME="$HOME/.volta"; export PATH="$VOLTA_HOME/bin:$PATH"
command -v volta >/dev/null || curl -fsSL https://get.volta.sh | bash -s -- --skip-setup
volta install node@lts pnpm

# ── 5. Python tools (uv) ───────────────────────────────────────────
step "uv tools"
uv tool install --upgrade djlint       # Django template formatter (conform)
uv tool install --upgrade pre-commit

# ── 6. Link configs ────────────────────────────────────────────────
link() {  # link <repo-relative src> <target>
  local src="$REPO/$1" dst="$2"
  mkdir -p "$(dirname "$dst")"
  if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then return; fi
  if [ -e "$dst" ] || [ -L "$dst" ]; then mv "$dst" "$dst.bak.$TS"; echo "  backed up $dst"; fi
  ln -s "$src" "$dst"; echo "  $dst -> $src"
}
step "Linking configs"
link zsh/.zshrc                        "$HOME/.zshrc"
link tmux/.tmux.conf                   "$HOME/.tmux.conf"
link tmux/scratch.conf                 "$HOME/.tmux/scratch.conf"
link tmux/scripts                      "$HOME/.tmux/scripts"
link starship/starship.toml            "$HOME/.config/starship.toml"
link nvim                              "$HOME/.config/nvim"
chmod +x "$REPO/tmux/scripts/"*.sh

# git: include our delta/defaults file; identity stays in ~/.gitconfig
if ! git config --global --get-all include.path 2>/dev/null | grep -qxF "$REPO/git/delta.gitconfig"; then
  git config --global --add include.path "$REPO/git/delta.gitconfig"
fi
git config --global user.name  >/dev/null || warn "set: git config --global user.name  '...'"
git config --global user.email >/dev/null || warn "set: git config --global user.email '...'"

# ── 7. Windows exe shims (Windows PATH is no longer appended) ──────
step "Windows shims in ~/.local/bin"
mkdir -p "$HOME/.local/bin"
for exe in \
  /mnt/c/Windows/explorer.exe \
  /mnt/c/Windows/System32/clip.exe \
  /mnt/c/Windows/System32/cmd.exe \
  /mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe; do
  if [ -e "$exe" ]; then ln -sfn "$exe" "$HOME/.local/bin/$(basename "$exe")"; fi
done
# VS Code's `code` shim, if installed on the Windows side
WINUSER="$(/mnt/c/Windows/System32/cmd.exe /c 'echo %USERNAME%' 2>/dev/null | tr -d '\r' || true)"
VSCODE="/mnt/c/Users/$WINUSER/AppData/Local/Programs/Microsoft VS Code/bin/code"
if [ -n "$WINUSER" ] && [ -e "$VSCODE" ]; then ln -sfn "$VSCODE" "$HOME/.local/bin/code"; fi

# ── 8. tmux plugins ────────────────────────────────────────────────
step "TPM + tmux plugins"
[ -d "$HOME/.tmux/plugins/tpm" ] || git clone --depth 1 https://github.com/tmux-plugins/tpm "$HOME/.tmux/plugins/tpm"
"$HOME/.tmux/plugins/tpm/bin/install_plugins" || warn "TPM install failed; run C-a I inside tmux"

# ── 9. Neovim plugins, parsers, LSPs (headless) ────────────────────
step "Neovim: lazy sync + Mason"
nvim --headless "+Lazy! sync" +qa || warn "lazy sync had errors; open nvim and run :Lazy"
nvim --headless "+lua require('lazy').load({ plugins = { 'mason.nvim' } })" \
  "+MasonInstall pyright ruff vue-language-server typescript-language-server" +qa \
  || warn "Mason install had errors; open nvim and run :Mason"

# ── 10. Login shell ────────────────────────────────────────────────
step "Default shell → zsh"
if [ "$(getent passwd "$USER" | cut -d: -f7)" != "$(command -v zsh)" ]; then
  sudo chsh -s "$(command -v zsh)" "$USER"
fi

# ── Done: things that live on the Windows side ─────────────────────
step "Manual steps left"
cat <<EOF
  1. Copy windows/.wslconfig to C:\\Users\\<you>\\.wslconfig (adjust memory=).
       cp "$REPO/windows/.wslconfig" "/mnt/c/Users/${WINUSER:-<you>}/.wslconfig"
  2. Install a Nerd Font on Windows (e.g. JetBrainsMono Nerd Font) and set it
     in Windows Terminal → Ubuntu profile → Appearance.
  3. In PowerShell: wsl --shutdown   then reopen Ubuntu.${NEED_WSL_RESTART:+  (wsl.conf changed: required)}
  4. gh auth login   (opens the Windows browser via wslview)
  5. Machine-local env / secrets → ~/.zshrc.local
EOF
