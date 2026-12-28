#!/usr/bin/env bash
set -euo pipefail

command -v tmux >/dev/null 2>&1 || exit 0

tmux_args=()
if [[ -n "${TMUX_SOCKET_NAME:-}" ]]; then
  tmux_args=(-L "$TMUX_SOCKET_NAME")
fi

tmux_call() {
  tmux ${tmux_args[@]+"${tmux_args[@]}"} "$@"
}

update_window() {
  local window_id="$1"
  local pane_count
  local border_status="off"
  local title_rows

  title_rows="$(tmux_call show-option -gqv @pane-title-rows 2>/dev/null || true)"
  if [[ "$title_rows" == "1" ]]; then
    pane_count="$(tmux_call display-message -p -t "$window_id" '#{window_panes}' 2>/dev/null)" || return 0
    if ((pane_count > 1)); then
      border_status="top"
    fi
  fi

  tmux_call set-option -w -t "$window_id" pane-border-status "$border_status"
}

if (($# > 0)); then
  update_window "$1"
  exit 0
fi

while read -r window_id; do
  [[ -n "$window_id" ]] || continue
  update_window "$window_id"
done < <(tmux_call list-windows -a -F '#{window_id}')
