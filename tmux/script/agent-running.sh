#!/usr/bin/env bash
# Mark the calling pane as "agent running" (or clear the mark) for the window
# capsules in tmux.conf. Called from Claude Code and Codex hooks.
#
# tmux-agent-indicator cannot color a running agent's window: it skips the
# window you are looking at, and you are always looking at it when you submit a
# prompt. A pane option is read by the capsule format instead, and it goes away
# with the pane.
#
# Usage: agent-running.sh on|off
[[ -n "${TMUX:-}" && -n "${TMUX_PANE:-}" ]] || exit 0
command -v tmux >/dev/null 2>&1 || exit 0

case "${1:-}" in
  on) tmux set-option -p -t "$TMUX_PANE" @agent_running 1 2>/dev/null ;;
  off) tmux set-option -p -u -t "$TMUX_PANE" @agent_running 2>/dev/null ;;
esac
tmux refresh-client -S >/dev/null 2>&1
exit 0
