#!/usr/bin/env bash
set -euo pipefail

tmux_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
config="$tmux_root/tmux.conf"
border_script="$tmux_root/script/update-pane-borders.sh"
socket="streamlined-ui-test-$$"

cleanup() {
  tmux -L "$socket" kill-server 2>/dev/null || true
}
trap cleanup EXIT

assert_equal() {
  local expected="$1"
  local actual="$2"
  local label="$3"
  if [[ "$expected" != "$actual" ]]; then
    printf 'FAIL: %s\nexpected: <%s>\nactual:   <%s>\n' "$label" "$expected" "$actual" >&2
    exit 1
  fi
}

grep -Fq 'set -g pane-border-status off' "$config"
grep -Fq 'set-hook -g window-layout-changed' "$config"
grep -Fq '@catppuccin_status_modules_right "git directory date_time"' "$config"
grep -Fq 'status-context.sh #{q:pane_current_path}' "$config"
grep -Fq 'set -g allow-set-title off' "$config"

tmux -L "$socket" -f /dev/null new-session -d -s streamlined
window_id="$(tmux -L "$socket" display-message -p '#{window_id}')"

border_status() {
  TMUX_SOCKET_NAME="$socket" "$border_script" "$window_id"
  tmux -L "$socket" show-options -w -v -t "$window_id" pane-border-status
}

# Title rows are opt-in: without @pane-title-rows the border status stays off.
assert_equal "off" "$(border_status)" "one pane hides the title border"

tmux -L "$socket" split-window -d -t "$window_id"
assert_equal "off" "$(border_status)" "two panes stay untitled by default"

tmux -L "$socket" set-option -g @pane-title-rows 1
assert_equal "top" "$(border_status)" "two panes show the title border when title rows are on"

pane_to_kill="$(tmux -L "$socket" list-panes -t "$window_id" -F '#{pane_id}' | tail -n 1)"
tmux -L "$socket" kill-pane -t "$pane_to_kill"
assert_equal "off" "$(border_status)" "returning to one pane hides the title border"

tmux -L "$socket" split-window -d -t "$window_id"
tmux -L "$socket" set-option -g @pane-title-rows 0
assert_equal "off" "$(border_status)" "turning title rows off hides the title border again"

printf 'pane border checks passed\n'
