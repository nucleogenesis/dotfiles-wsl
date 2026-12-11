# Setup — WSL2 Ubuntu, one step at a time

Each step has **Run**, **Check**, and (where it tends to break) **If it fails**.
Don't move on until the Check passes. Steps are ordered so that nothing depends on a later one.

Where things come from:

- **apt**: everything where a 2024-era version is fine.
- **brew**: only the version-sensitive tools: `neovim` (config needs 0.11+, apt has 0.9.5), `fzf` (needs 0.48+, apt has 0.44), `tree-sitter-cli`, `starship`, `lazygit`, `uv`, `glow`, `mise`.
- **mise**: node and pnpm. **uv**: Python and Python CLI tools. **Mason** (inside nvim): LSPs and formatters.

---

## 0. Preflight

**Run** (PowerShell):
```powershell
wsl --version     # want WSL 2.x
wsl -l -v         # Ubuntu should show VERSION 2
```

**Run** (Ubuntu):
```sh
lsb_release -rs                         # 24.04 or 26.04 both fine
curl -sSI https://github.com | head -1  # want: HTTP/2 200
```

**If it fails:** if curl reports a certificate error, the network is doing TLS inspection. Do [Appendix A](#appendix-a-tls-inspection--corporate-ca) before anything else, or every install below will fail the same way.

---

## 1. Base packages (apt)

**Run:**
```sh
sudo apt update && sudo apt upgrade -y
sudo apt install -y \
  build-essential procps curl file git unzip libpq-dev \
  zsh zsh-autosuggestions zsh-syntax-highlighting tmux \
  ripgrep fd-find bat eza zoxide jq git-delta direnv gh btop
```

**Check:**
```sh
zsh --version; tmux -V; rg --version | head -1; eza --version | head -2 | tail -1
```

Note: Debian names two of these `batcat` and `fdfind`. Step 4 adds `bat` and `fd` shims.

---

## 2. Clone this repo

**Run:**
```sh
git clone https://github.com/nucleogenesis/dotfiles-wsl.git ~/dotfiles
```
(It's public, so no auth is needed yet. Step 8 sets up auth so you can push.)

**Check:** `ls ~/dotfiles` shows `zsh tmux nvim starship windows git`.

---

## 3. WSL config + restart

**Run** (Ubuntu). Copy the Windows-side file while `cmd.exe` is still on PATH:
```sh
WINUSER=$(cmd.exe /c 'echo %USERNAME%' 2>/dev/null | tr -d '\r'); echo "$WINUSER"
cp ~/dotfiles/windows/.wslconfig "/mnt/c/Users/$WINUSER/.wslconfig"
sudo cp ~/dotfiles/windows/wsl.conf /etc/wsl.conf
```
Open `C:\Users\<you>\.wslconfig` and set `memory=` to about half the laptop's RAM.

**Run** (PowerShell), then reopen Ubuntu:
```powershell
wsl --shutdown
```

**Check** (Ubuntu):
```sh
echo $PATH | tr : '\n' | grep -c /mnt/c   # want 0 (Windows PATH no longer appended)
systemctl is-system-running                # "running" or "degraded" both fine
```

Networking stays in WSL's default NAT mode (`networkingMode=mirrored` is commented out in `.wslconfig`).

---

## 4. Shims in `~/.local/bin`

The Windows PATH is gone, so link the few Windows tools you want back, plus the Debian renames.

**Run:**
```sh
mkdir -p ~/.local/bin && cd ~/.local/bin
ln -sf /usr/bin/batcat bat
ln -sf /usr/bin/fdfind fd
ln -sf ~/dotfiles/bin/winopen winopen      # opens files/URLs on Windows (replaces wslu, which 26.04 dropped)
ln -sf /mnt/c/Windows/explorer.exe explorer.exe
ln -sf /mnt/c/Windows/System32/clip.exe clip.exe
ln -sf /mnt/c/Windows/System32/cmd.exe cmd.exe
ln -sf /mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe powershell.exe
# VS Code, if installed:
ln -sf "/mnt/c/Users/$WINUSER/AppData/Local/Programs/Microsoft VS Code/bin/code" code
cd ~
```

**Check:** `ls -l ~/.local/bin`. Every link should point at a file that exists (`ls -lL` errors on dead ones). They become available as commands once zsh is running (step 7).

---

## 5. Homebrew + version-sensitive tools

**Run:**
```sh
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"    # this shell only; .zshrc does it from now on
brew install neovim fzf tree-sitter-cli starship lazygit uv glow mise
```

**Check:**
```sh
nvim --version | head -1     # ≥ 0.11
fzf --version                # ≥ 0.48
tree-sitter --version; starship --version | head -1; uv --version; mise --version
```

**If it fails:** if the installer complains about a missing compiler or `procps`, step 1 didn't fully run. Certificate errors mean Appendix A.

---

## 6. Link the configs

First make sure nothing is in the way. For a directory target like `~/.config/nvim`, `ln -s` doesn't refuse; it quietly creates the link *inside* the directory instead.

```sh
ls -d ~/.zshrc ~/.tmux.conf ~/.tmux/scratch.conf ~/.tmux/scripts ~/.config/starship.toml ~/.config/nvim
```
Every line should say "No such file or directory". Move anything that exists aside (`mv X X.bak`) first.

**Run:**
```sh
mkdir -p ~/.config ~/.tmux
ln -s ~/dotfiles/zsh/.zshrc              ~/.zshrc
ln -s ~/dotfiles/tmux/.tmux.conf         ~/.tmux.conf
ln -s ~/dotfiles/tmux/scratch.conf       ~/.tmux/scratch.conf
ln -s ~/dotfiles/tmux/scripts            ~/.tmux/scripts
ln -s ~/dotfiles/starship/starship.toml  ~/.config/starship.toml
ln -s ~/dotfiles/nvim                    ~/.config/nvim
```

**Check:** `ls -l ~/.zshrc ~/.tmux.conf ~/.tmux ~/.config/nvim ~/.config/starship.toml`. All should point into `~/dotfiles`.

---

## 7. zsh as login shell

**Run:**
```sh
chsh -s "$(command -v zsh)"
```
Close the terminal tab and open a new one.

**Check:**
- `echo $SHELL` → `/usr/bin/zsh`
- The prompt is the starship one, with icons. Boxes instead of icons are fine until the font is set ([step 13](#13-windows-terminal)).
- `cd ~/dot<Tab>` completes inline, and a second Tab shows a small grid.
- Typing a previous command shows grey autosuggest text; → accepts it.
- Ctrl-R opens fzf history, Ctrl-T picks a file, Alt-C picks a directory.
- `which bat fd nvim` all resolve.

---

## 8. git + GitHub auth

**Run:**
```sh
git config --global user.name  "<your name>"
git config --global user.email "<work email>"
git config --global --add include.path ~/dotfiles/git/delta.gitconfig
gh auth login        # GitHub.com → SSH → generate a new key → browser login (opens the Windows browser via winopen)
```
Optional: push to the dotfiles repo over SSH from now on:
```sh
git -C ~/dotfiles remote set-url origin git@github.com:nucleogenesis/dotfiles-wsl.git
```

**Check:** `git config --get core.pager` → `delta`; `ssh -T git@github.com` greets you by username.

**If it fails:** if `gh auth login` can't open a browser, `BROWSER=winopen` isn't set yet (are you in zsh?). Otherwise copy the URL it prints into your browser.

---

## 9. Node + pnpm (mise)

**Run:**
```sh
mise use -g node@lts pnpm@latest
```

**Check:** `node -v; pnpm -v`. In a project with a `.nvmrc` or `.node-version`, run `mise install` there and `node -v` switches when you `cd` in.

---

## 10. Python tools (uv)

**Run:**
```sh
uv python install 3.12          # or whatever the work projects use
uv tool install djlint          # Django template formatter (nvim uses it)
uv tool install pre-commit
```

**Check:** `djlint --version; pre-commit --version`. In a project: `uv venv && ,ae` gives you an activated `.venv`.

---

## 11. tmux

**Run:**
```sh
git clone --depth 1 https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
tmux
```
Inside tmux press **C-a I** (capital i) to install plugins. Wait for the "done" message, then press Enter.

**Check:**
- The status bar is at the top, with the session name in a blue pill.
- **C-a Enter** opens sessionx. **C-a C-a** opens the scratch popup, and C-a C-a again closes it.
- **Clipboard:** C-a [ to enter copy mode, `v`, move, `y`, then Ctrl+V into Notepad on Windows.
- **Resurrect:** C-a C-s shows "Tmux environment saved". Then `tmux kill-server`, run `,tmux`, and your session should come back.

**If it fails:** if clipboard copy doesn't reach Windows, tell me the output of `tmux info | grep -i clipboard` and `echo $TERM`, run from *outside* tmux.

---

## 12. Neovim

**Run:** `nvim`. On first launch lazy.nvim installs plugins and treesitter compiles parsers. Let it finish, then quit and reopen.

Formatters, which the LSPs don't install for you:
```
:MasonInstall prettier stylua
```
The LSPs (pyright, ruff, vue_ls, ts_ls) install automatically via mason-lspconfig. Watch `:Mason`.

**Check:**
- `:checkhealth` reports no errors under lazy, nvim-treesitter or mason.
- Open a `.py` file in a project with a `.venv`. `:checkhealth vim.lsp` should show pyright and ruff attached, and `gd` should jump into Django or site-packages code.
- Open a `.vue` file. vue_ls and ts_ls should be attached, and `K` should show hover info on a TS symbol in `<script setup>`.
- A `templates/*.html` in a Django project: `:set ft?` → `htmldjango`.
- `yy` in nvim, then Ctrl+V in Notepad, pastes the line.

**If it fails:** a parser failing to compile means the C compiler or tree-sitter CLI is missing (steps 1 and 5). If vue_ls attaches but TS features are missing in `.vue` files, check that `~/.local/share/nvim/mason/packages/vue-language-server` exists. ts_ls loads the Vue plugin from there.

---

## 13. Windows Terminal

1. Install **JetBrainsMono Nerd Font** (zip from nerdfonts.com, select all the `.ttf` files → right-click → Install). The per-user install doesn't need admin.
2. Windows Terminal → Settings → Ubuntu profile:
   - Appearance → Font face: `JetBrainsMono Nerd Font Mono`
   - General → Starting directory: `~` (if `~` doesn't work there, use command line `wsl.exe -d Ubuntu --cd ~`). Otherwise you start in `/mnt/c/...`.
3. Settings → Startup → Default profile: Ubuntu.

**Check:** the prompt shows icons, not boxes, and a new tab opens in `~`.

---

## 14. End-to-end checks

- `python3 -m http.server 8000`, then `curl -sI http://127.0.0.1:8000` in another pane, then open http://localhost:8000 in the Windows browser. If the browser fails but curl works, try http://127.0.0.1:8000 or start the server with `--bind ::`.
- `,open .` opens Explorer on the current directory. `,open https://example.com` opens the browser.
- Keep all code under `~/` (e.g. `~/code/...`), never `/mnt/c`.

---

## Appendix A: TLS inspection / corporate CA

Symptom: curl, git, brew, uv, npm and Mason all fail with `certificate verify failed`, `self-signed certificate in chain` or similar.

1. Get the corporate root CA as a PEM/Base-64 file. Ask IT, or export it on Windows: `certmgr.msc` → Trusted Root Certification Authorities → find the proxy's CA (e.g. Zscaler) → Export → Base-64 X.509.
2. Install it into Ubuntu:
   ```sh
   sudo cp /mnt/c/path/to/corporate-ca.cer /usr/local/share/ca-certificates/corporate-ca.crt   # must end in .crt
   sudo update-ca-certificates     # should say "1 added"
   ```
3. Point the tools that don't use the system store at it. Put these in `~/.zshrc.local`:
   ```sh
   export SSL_CERT_FILE=/etc/ssl/certs/ca-certificates.crt
   export REQUESTS_CA_BUNDLE=$SSL_CERT_FILE
   export NODE_EXTRA_CA_CERTS=$SSL_CERT_FILE
   export UV_SYSTEM_CERTS=true      # uv: use the system trust store (UV_NATIVE_TLS is the deprecated name)
   ```
4. If there's also an explicit proxy (IT will say), add `http_proxy`/`https_proxy`/`no_proxy` exports there too.

Bring me the exact error if a specific tool still fails after this.

## Appendix B: other known WSL annoyances

- **Local servers unreachable, even `curl 127.0.0.1` inside WSL times out:** mirrored networking can break loopback on some Windows setups. Keep `networkingMode=mirrored` commented out, `wsl --shutdown`, and check that `wslinfo --networking-mode` says `nat`.
- **Tab or command lookup is slow:** check that `/mnt/c` isn't back on PATH (step 3's check).
- **Clock wrong after sleep** (git/TLS complain about time): `sudo hwclock -s`.
- **WSL eats RAM:** lower `memory=` in `.wslconfig`, then `wsl --shutdown`.
- **tmux sessions gone after a break:** WSL stopped the VM. `,tmux` restores the last save, which continuum takes every 10 min.
