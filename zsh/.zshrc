# ~/.zshrc — WSL work laptop. No framework: everything is in this file.
# Machine-local / secret stuff goes in ~/.zshrc.local (sourced at the end, not in the repo).

# ── PATH ───────────────────────────────────────────────────────────
[ -x /home/linuxbrew/.linuxbrew/bin/brew ] && eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
export VOLTA_HOME="$HOME/.volta"
export PNPM_HOME="$HOME/.local/share/pnpm"
typeset -U path   # dedupe
path=("$HOME/.local/bin" "$HOME/bin" "$VOLTA_HOME/bin" "$PNPM_HOME" $path)

# ── Env ────────────────────────────────────────────────────────────
export EDITOR=nvim
export VISUAL=nvim
export LC_COLLATE=C
export BROWSER=wslview          # wslu: gh browse / gh auth open the Windows browser
export FZF_DEFAULT_OPTS="--height=40% --reverse --border"
export FZF_DEFAULT_COMMAND="fd --type f --hidden --exclude .git"
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_ALT_C_COMMAND="fd --type d --hidden --exclude .git"

# ── History ────────────────────────────────────────────────────────
HISTFILE=~/.zsh_history
HISTSIZE=100000
SAVEHIST=100000
setopt share_history hist_ignore_all_dups hist_ignore_space hist_reduce_blanks extended_history

# ── Shell options ──────────────────────────────────────────────────
setopt interactive_comments     # allow `# comments` at the prompt
setopt no_beep
setopt auto_pushd pushd_ignore_dups   # `cd -<Tab>` walks recent dirs
unsetopt flow_control           # frees Ctrl-S / Ctrl-Q

# ── Keys (emacs-style, same as bash readline) ──────────────────────
bindkey -e
autoload -Uz edit-command-line && zle -N edit-command-line
bindkey '^X^E' edit-command-line          # edit current line in nvim
bindkey '^B' clear-screen                 # was the bash Ctrl-B clear
bindkey '^[[1;5C' forward-word            # Ctrl-Right
bindkey '^[[1;5D' backward-word           # Ctrl-Left
bindkey '^[[3~' delete-char               # Delete
# Up/Down: history search on what's already typed
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search; zle -N down-line-or-beginning-search
bindkey '^[[A' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search

# ── Completion: plain zsh, inline, no external picker ──────────────
# Tab completes in place; a second Tab shows a small grid you move through
# with Tab/arrows. Nothing full-screen, nothing slow.
autoload -Uz compinit
compinit
zmodload zsh/complist
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=*'   # case-insensitive, then fuzzy-ish on . _ -
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' group-name ''
zstyle ':completion:*:descriptions' format '%F{blue}-- %d --%f'
bindkey -M menuselect '^[[Z' reverse-menu-complete   # Shift-Tab goes back

# ── Tool integrations ──────────────────────────────────────────────
command -v fzf      >/dev/null && source <(fzf --zsh)    # Ctrl-R history, Ctrl-T files, Alt-C cd. Tab is untouched unless you type **
command -v zoxide   >/dev/null && eval "$(zoxide init zsh)"   # `z foo`, `zi` = interactive
command -v direnv   >/dev/null && eval "$(direnv hook zsh)"
command -v starship >/dev/null && eval "$(starship init zsh)"
command -v uv       >/dev/null && eval "$(uv generate-shell-completion zsh)"

if [ -n "$HOMEBREW_PREFIX" ]; then
  [ -f "$HOMEBREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh" ] && \
    source "$HOMEBREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh"
  # → accepts the grey suggestion; Ctrl-F also works (emacs forward-char)
fi

# ── Core aliases ───────────────────────────────────────────────────
alias ,,="source ~/.zshrc"
alias ,ezsh="nvim ~/.zshrc"
alias ls="eza --group-directories-first"
alias ,la="eza -alh --git --group-directories-first"
alias ,ll="eza -lh --git --group-directories-first"
alias ,lt="eza --tree --level=2 --git-ignore"
alias cat="bat --paging=never --style=plain"
alias ,open="wslview"            # open file/URL with the Windows default app
alias ,explorer="explorer.exe ."  # current dir in Windows Explorer

alias ,cc="claude"
alias ,cr=",cc -r"

# Git / worktree
alias ,gf="git fetch --all"
alias ,gwa="git worktree add"
alias ,lg="lazygit"
alias gh-worktree="uvx gh-worktree"

# Python venv (uv)
alias ,ae="source .venv/bin/activate"
alias ,de="deactivate"

# Kolibri / Studio
alias ,kpip="uv pip install -r requirements.txt; uv pip install -r requirements/base.txt; uv pip install -r requirements/test.txt; uv pip install -r requirements/dev.txt; uv pip install -e .;pre-commit install;pnpm i"
alias ,kvenv="uv venv -p 3.9"
alias ,ksetup=",kvenv;,ae;,kpip;"
alias ,kps="ps aux | grep kolibri"
alias ,spip="uv pip install -r requirements.txt; uv pip install -r requirements/base.txt; uv pip install -r requirements/test.txt; uv pip install -r requirements.txt; uv pip install -r requirements-dev.txt; uv pip install -e .;pre-commit install; pnpm i"
alias ,svenv="uv venv -p 3.10"
alias ,ssetup=",svenv;,ae;,spip;"

alias ,cdle="cd ~/LE"
alias ,cdk="cd ~/LE/repos/kolibri"
alias ,cdds="cd ~/LE/repos/kolibri-design-system/"
alias ,gbk="gh browse --repo learningequality/kolibri"
alias ,gbs="gh browse --repo learningequality/studio"

# Containers — uncomment whichever you end up running inside WSL
# alias docker="podman"
# alias docker-compose="podman-compose"

# ── tmux ───────────────────────────────────────────────────────────
alias ,trw="tmux rename-window"
alias ,trs="tmux rename-session"
# Rename window to <abbrev-of-parent-dir>/<branch>, or the dir name outside git
_trg() {
  local parent abbrev branch
  branch=$(git branch --show-current 2>/dev/null)
  if [ -z "$branch" ]; then
    tmux rename-window "$(basename "$PWD")"
  else
    parent=$(basename "$(dirname "$PWD")")
    if [[ "$parent" == *-* ]]; then
      abbrev=$(echo "$parent" | awk -F- '{for(i=1;i<=NF;i++) printf "%s", substr($i,1,1)}')
    else
      abbrev="$parent"
    fi
    tmux rename-window "$abbrev/$branch"
  fi
}
alias ,trg=_trg
# Attach, or on a fresh server let continuum restore and the resurrect hook
# (~/.tmux/scripts/resurrect-restore-land.sh) land you in the last session.
# On WSL a "fresh server" happens whenever WSL has shut the distro down.
,tmux() {
  if tmux has-session 2>/dev/null; then
    tmux attach-session "$@"
  else
    tmux new-session "$@"
  fi
}

# ── Functions ──────────────────────────────────────────────────────
# Pretty-print package.json scripts
pj() {
  if [[ ! -f package.json ]]; then
    echo 'no package.json'; return 1
  fi
  if [[ -z "$(jq -r '.scripts // empty' package.json)" ]]; then
    echo 'no scripts in package.json'; return 1
  fi
  jq -r '
    .scripts | to_entries |
    (map(.key | length) | max) as $pad |
    sort_by(.key)[] |
    "\u001b[36m\(.key):\u001b[0m\(" " * ($pad - (.key | length) + 4))\u001b[2m\(.value)\u001b[0m"' package.json
}

# mkdir + cd
,mkcd() { mkdir -p "$1" && cd "$1"; }

# ── Local overrides (not in the repo) ──────────────────────────────
[ -f ~/.zshrc.local ] && source ~/.zshrc.local

# Must be last: wraps every widget defined above.
[ -n "$HOMEBREW_PREFIX" ] && [ -f "$HOMEBREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ] && \
  source "$HOMEBREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
