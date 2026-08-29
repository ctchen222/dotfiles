#!/usr/bin/env bash
set -euo pipefail

tmux_root="/Users/ctchen/.config/tmux"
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

TMUX_SOCKET_NAME="$socket" "$border_script" "$window_id"
actual="$(tmux -L "$socket" show-options -w -v -t "$window_id" pane-border-status)"
assert_equal "off" "$actual" "one pane hides the title border"

tmux -L "$socket" split-window -d -t "$window_id"
TMUX_SOCKET_NAME="$socket" "$border_script" "$window_id"
actual="$(tmux -L "$socket" show-options -w -v -t "$window_id" pane-border-status)"
assert_equal "top" "$actual" "two panes show the title border"

pane_to_kill="$(tmux -L "$socket" list-panes -t "$window_id" -F '#{pane_id}' | tail -n 1)"
tmux -L "$socket" kill-pane -t "$pane_to_kill"
TMUX_SOCKET_NAME="$socket" "$border_script" "$window_id"
actual="$(tmux -L "$socket" show-options -w -v -t "$window_id" pane-border-status)"
assert_equal "off" "$actual" "returning to one pane hides the title border"

printf 'pane border checks passed\n'
