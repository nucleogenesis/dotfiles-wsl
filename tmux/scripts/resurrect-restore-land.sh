#!/usr/bin/env bash
# tmux-resurrect post-restore hook (wired via @resurrect-hook-post-restore-all).
#
# Problem this solves: on a fresh boot, running `tmux` creates a throwaway
# numbered session, then continuum restores the saved sessions *around* it,
# leaving you parked in the empty new one. Those throwaways then get saved,
# restored, and accumulate (sessions "12", "13", ...).
#
# After restore completes this script:
#   1. switches every client to the session that was active at save time
#      (the `state` line in the resurrect file), falling back to any restored
#      session if that one is missing;
#   2. kills the session the client was parked on IF it wasn't part of the
#      save — i.e. it's the fresh auto-created placeholder, not real work.

resurrect_last=""
for d in "$(tmux show -gqv @resurrect-dir)" \
         "$HOME/.tmux/resurrect" \
         "${XDG_DATA_HOME:-$HOME/.local/share}/tmux/resurrect"; do
    if [ -n "$d" ] && [ -f "$d/last" ]; then
        resurrect_last="$d/last"
        break
    fi
done
[ -n "$resurrect_last" ] || exit 0

# `state<TAB>active_session<TAB>alternate_session`
target="$(awk -F'\t' '$1 == "state" { print $2; exit }' "$resurrect_last")"
saved_sessions="$(awk -F'\t' '$1 == "window" { print $2 }' "$resurrect_last" | sort -u)"

for client in $(tmux list-clients -F '#{client_name}'); do
    parked="$(tmux display-message -p -t "$client" '#{client_session}')"

    dest="$target"
    if [ -z "$dest" ] || ! tmux has-session -t "=$dest" 2>/dev/null; then
        dest="$(printf '%s\n' "$saved_sessions" | head -1)"
    fi

    if [ -n "$dest" ] && [ "$dest" != "$parked" ] && tmux has-session -t "=$dest" 2>/dev/null; then
        tmux switch-client -c "$client" -t "=$dest"
        # Only kill the parked session if it wasn't in the save file.
        if ! printf '%s\n' "$saved_sessions" | grep -qxF "$parked"; then
            tmux kill-session -t "=$parked" 2>/dev/null
        fi
    fi
done
