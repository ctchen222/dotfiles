#!/usr/bin/env bash
set -euo pipefail

tmux_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
test_home="$(mktemp -d /private/tmp/tmux-agent-hooks-test.XXXXXX)"
installer="$tmux_root/install-agent-hooks.sh"

cleanup() {
  case "$test_home" in
    /private/tmp/tmux-agent-hooks-test.*) rm -rf -- "$test_home" ;;
  esac
}
trap cleanup EXIT

fail() {
  printf 'FAIL: %s\n' "$1" >&2
  exit 1
}

claude="$test_home/.claude/settings.json"
codex="$test_home/.codex/hooks.json"

# An existing Claude config with its own settings and a hook on a shared event.
mkdir -p "$test_home/.claude"
cat > "$claude" <<'JSON'
{
  "model": "keep-me",
  "hooks": {
    "Stop": [{"hooks": [{"type": "command", "command": "echo mine"}]}],
    "PreToolUse": []
  }
}
JSON
original="$(jq -S . "$claude")"

# Dry run writes nothing; Codex has no file yet.
HOME="$test_home" "$installer" --dry-run >/dev/null
[[ "$(jq -S . "$claude")" == "$original" ]] || fail 'dry run changed the Claude settings'
[[ ! -e "$codex" ]] || fail 'dry run created the Codex hooks file'

HOME="$test_home" "$installer" >/dev/null

[[ "$(jq -r .model "$claude")" == keep-me ]] || fail 'unrelated Claude setting was lost'
[[ "$(jq -r '.hooks.Stop[0].hooks[0].command' "$claude")" == 'echo mine' ]] || fail 'existing Stop hook was lost'
[[ "$(jq '.hooks.Stop | length' "$claude")" == 3 ]] || fail 'Stop should hold the existing hook plus two'
[[ "$(jq '[.hooks[][] .hooks[] | select(.command | test("agent-(state|running)\\.sh"))] | length' "$claude")" == 8 ]] ||
  fail 'Claude should have 8 agent hooks'
[[ "$(jq '[.hooks[][] .hooks[] | select(.command | test("agent-(state|running)\\.sh"))] | length' "$codex")" == 8 ]] ||
  fail 'Codex should have 8 agent hooks'
[[ "$(jq -r '.hooks.PermissionRequest[0].matcher' "$codex")" == '*' ]] || fail 'Codex PermissionRequest needs a matcher'
jq -e '.hooks.Stop[] | select(.hooks[0].command | test("--agent codex --state done"))' "$codex" >/dev/null ||
  fail 'Codex Stop hook is missing'
ls "$claude".bak-*-agent-hooks >/dev/null 2>&1 || fail 'no backup of the Claude settings'

# A second run is a no-op and makes no further backup.
after_first="$(cat "$claude")$(cat "$codex")"
backups_before="$(find "$test_home" -name '*.bak-*' | wc -l)"
HOME="$test_home" "$installer" >/dev/null
[[ "$(cat "$claude")$(cat "$codex")" == "$after_first" ]] || fail 'second run changed the files'
[[ "$(find "$test_home" -name '*.bak-*' | wc -l)" == "$backups_before" ]] || fail 'second run made a backup'

# Removal takes out only what was added.
HOME="$test_home" "$installer" --remove >/dev/null
[[ "$(jq -S . "$claude")" == "$(jq -S '.hooks += {UserPromptSubmit: [], PostToolUse: [], PermissionRequest: [], SessionEnd: []}' <<< "$original")" ]] ||
  fail 'removal did not restore the Claude settings'
[[ "$(jq '[.hooks[][]] | length' "$codex")" == 0 ]] || fail 'removal left Codex hooks behind'

printf 'agent hook install checks passed\n'
