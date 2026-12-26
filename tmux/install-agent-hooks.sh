#!/usr/bin/env bash
# Merge the tmux agent-state hooks into the global Claude Code and Codex
# settings on this machine. Existing settings and hooks are kept; running it
# again changes nothing. See the "Agent state" block in tmux.conf.
#
# Usage: install-agent-hooks.sh [--dry-run] [--remove]
#   --dry-run  show the resulting diff without writing anything
#   --remove   take these hooks out again, leaving everything else
set -euo pipefail

dry_run=0
mode=install
for arg in "$@"; do
  case "$arg" in
    --dry-run) dry_run=1 ;;
    --remove) mode=remove ;;
    -h|--help) sed -n '2,9p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) printf 'unknown option: %s\n' "$arg" >&2; exit 2 ;;
  esac
done

command -v jq >/dev/null 2>&1 || { printf 'jq is required\n' >&2; exit 1; }

# The commands are stored unexpanded so the same settings work on any machine.
# shellcheck disable=SC2016
state_cmd='"${TMUX_AGENT_INDICATOR_DIR:-$HOME/.config/tmux/plugins/tmux-agent-indicator}"/scripts/agent-state.sh'
# shellcheck disable=SC2016
running_cmd='"$HOME/.config/tmux/script/agent-running.sh"'

# One row per hook: event, command, and for Codex a matcher and status message.
wanted_hooks() {
  local agent="$1"
  jq -n --arg agent "$agent" --arg state "$state_cmd" --arg running "$running_cmd" '
    def plugin($event; $s; $matcher):
      {event: $event, command: "\($state) --agent \($agent) --state \($s)", matcher: $matcher,
       statusMessage: "tmux: \($agent) \($s | gsub("-"; " "))"};
    def mark($event; $arg; $matcher):
      {event: $event, command: "\($running) \($arg)", matcher: $matcher, statusMessage: null};
    [ plugin("UserPromptSubmit"; "running"; null),
      mark("UserPromptSubmit"; "on"; null),
      mark("PostToolUse"; "on"; "*"),
      plugin("PermissionRequest"; "needs-input"; "*"),
      mark("PermissionRequest"; "off"; "*"),
      plugin("Stop"; "done"; null),
      mark("Stop"; "off"; null),
      mark("SessionEnd"; "off"; null) ]
    # Claude Code needs neither the matcher nor the status message.
    | if $agent == "claude" then map(.matcher = null | .statusMessage = null) else . end'
}

merge_filter='
  def group($w):
    {hooks: [{type: "command", command: $w.command}
             + (if $w.statusMessage then {statusMessage: $w.statusMessage} else {} end)]}
    | if $w.matcher then {matcher: $w.matcher} + . else . end;
  if $mode == "install" then
    reduce $want[] as $w (.;
      .hooks[$w.event] = ((.hooks[$w.event] // [])
        | if any(.[]; any(.hooks[]?; .command == $w.command)) then . else . + [group($w)] end))
  else
    ($want | map(.command)) as $ours
    | if .hooks then
        .hooks |= with_entries(.value |= (
          map(if any(.hooks[]?; .command as $c | $ours | index($c))
              then .hooks |= map(select(.command as $c | $ours | index($c) | not))
              else . end
              | select(((.hooks // []) | length > 0) or (has("hooks") | not)))))
      else . end
  end'

apply_to() {
  local agent="$1" file="$2"
  local current updated backup

  if [[ -f "$file" ]]; then
    current="$(cat "$file")"
    jq -e . >/dev/null 2>&1 <<< "$current" || { printf '%s is not valid JSON; left untouched\n' "$file" >&2; return 1; }
  elif [[ "$mode" == remove ]]; then
    printf '%s: not found, nothing to remove\n' "$file"
    return 0
  else
    current='{}'
  fi

  updated="$(jq --indent 2 --arg mode "$mode" --argjson want "$(wanted_hooks "$agent")" "$merge_filter" <<< "$current")"

  if [[ "$(jq -S . <<< "$current")" == "$(jq -S . <<< "$updated")" ]]; then
    printf '%s: already up to date\n' "$file"
    return 0
  fi

  if (( dry_run )); then
    printf '%s: would change\n' "$file"
    diff <(jq --indent 2 . <<< "$current") <(printf '%s\n' "$updated") || true
    return 0
  fi

  mkdir -p "$(dirname "$file")"
  if [[ -f "$file" ]]; then
    backup="$file.bak-$(date +%y%m%d-%H%M%S)-agent-hooks"
    cp -p "$file" "$backup"
    printf '%s: backed up to %s\n' "$file" "$backup"
  fi
  printf '%s\n' "$updated" > "$file.tmp.$$"
  mv "$file.tmp.$$" "$file"
  printf '%s: %s\n' "$file" "$([[ "$mode" == install ]] && echo 'hooks merged' || echo 'hooks removed')"
}

apply_to claude "$HOME/.claude/settings.json"
apply_to codex "$HOME/.codex/hooks.json"

if [[ "$mode" == install ]] && (( ! dry_run )); then
  [[ -x "$HOME/.config/tmux/plugins/tmux-agent-indicator/scripts/agent-state.sh" ]] ||
    printf 'note: tmux-agent-indicator is not installed yet; press prefix + I in tmux\n'
  [[ -x "$HOME/.config/tmux/script/agent-running.sh" ]] ||
    printf 'note: ~/.config/tmux/script/agent-running.sh is missing; run tmux/manage-layout.sh install\n'
  printf 'note: Codex needs hooks enabled in ~/.codex/config.toml and asks to trust new hooks on its next start\n'
fi
