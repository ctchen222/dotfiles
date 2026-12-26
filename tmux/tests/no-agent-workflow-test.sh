#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

# `@agent-indicator-*` belongs to accessd/tmux-agent-indicator, which is in use.
if rg -n -i -P 'tmux-agent-status|@agent-(?!indicator-)|catppuccin_agent|Agent Inbox' \
  "$repo_root/tmux/tmux.conf" \
  "$repo_root/tmux/manage-layout.sh" \
  "$repo_root/tmux/catppuccin" \
  "$repo_root/tmux/script" \
  "$repo_root/README.md"; then
  printf 'Agent workflow references remain\n' >&2
  exit 1
fi

[[ ! -e "$repo_root/tmux/vendor/tmux-agent-status" ]] || {
  printf 'vendored agent workflow remains\n' >&2
  exit 1
}

printf 'tmux agent workflow removal checks passed\n'
