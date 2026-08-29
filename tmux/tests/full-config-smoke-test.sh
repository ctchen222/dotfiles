#!/usr/bin/env bash
set -euo pipefail

tmux_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
test_root="$(mktemp -d /private/tmp/tmux-full-config-test.XXXXXX)"
test_home="$test_root/home"
socket="full-config-$$"
catppuccin_source="${TMUX_TEST_CATPPUCCIN_ROOT:-$HOME/.config/tmux/plugins/catppuccin-tmux}"
export TMUX_TMPDIR="$test_root/socket"

cleanup() {
  HOME="$test_home" tmux -L "$socket" kill-server 2>/dev/null || true
  case "$test_root" in
    /private/tmp/tmux-full-config-test.*) rm -rf -- "$test_root" ;;
  esac
}
trap cleanup EXIT

mkdir -p "$test_home/.config/tmux/plugins" "$TMUX_TMPDIR"
cp -R "$catppuccin_source" \
  "$test_home/.config/tmux/plugins/catppuccin-tmux"
mkdir -p "$test_home/.config/tmux/plugins/tpm"
cat > "$test_home/.config/tmux/plugins/tpm/tpm" <<'SCRIPT'
#!/usr/bin/env bash
"$HOME/.config/tmux/plugins/catppuccin-tmux/catppuccin.tmux"
SCRIPT
chmod +x "$test_home/.config/tmux/plugins/tpm/tpm"

TMUX_DOTFILES_HOME="$test_home" \
TMUX_DOTFILES_BACKUP_ROOT="$test_root/backups" \
  "$tmux_root/manage-layout.sh" install >/dev/null

HOME="$test_home" tmux -L "$socket" -f "$test_home/.config/tmux/tmux.conf" \
  new-session -d -s smoke
sleep 1

pane_count="$(HOME="$test_home" tmux -L "$socket" list-panes -a -F '#{pane_id}' | wc -l | tr -d ' ')"
[[ "$pane_count" == 1 ]] || {
  printf 'full config unexpectedly created %s panes\n' "$pane_count" >&2
  exit 1
}

status_right="$(HOME="$test_home" tmux -L "$socket" show-option -gqv status-right)"
[[ "$status_right" != *'tmux-agent-status'* ]] || {
  printf 'retired Agent Inbox remains in status-right:\n%s\n' "$status_right" >&2
  exit 1
}

prefix_s_binding="$(HOME="$test_home" tmux -L "$socket" list-keys -T prefix S)"
[[ "$prefix_s_binding" == *'choose-tree -s'* ]] || {
  printf 'Prefix + S did not return to tmux session chooser:\n%s\n' "$prefix_s_binding" >&2
  exit 1
}

for binding in N T V v; do
  HOME="$test_home" tmux -L "$socket" list-keys -T prefix "$binding" >/dev/null
done

[[ "$(HOME="$test_home" tmux -L "$socket" show-option -gqv pane-border-lines)" == spaces ]]
printf 'full tmux config smoke checks passed\n'
