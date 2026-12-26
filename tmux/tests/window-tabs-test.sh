#!/usr/bin/env bash
set -euo pipefail

tmux_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
test_root="$(mktemp -d /private/tmp/tmux-window-tabs-test.XXXXXX)"
test_home="$test_root/home"
socket="window-tabs-$$"
catppuccin_source="${TMUX_TEST_CATPPUCCIN_ROOT:-$HOME/.config/tmux/plugins/catppuccin-tmux}"
export TMUX_TMPDIR="$test_root/socket"

cleanup() {
  HOME="$test_home" tmux -L "$socket" kill-server 2>/dev/null || true
  case "$test_root" in
    /private/tmp/tmux-window-tabs-test.*) rm -rf -- "$test_root" ;;
  esac
}
trap cleanup EXIT

mkdir -p "$test_home/.config/tmux/plugins" "$TMUX_TMPDIR"
cp -R "$catppuccin_source" "$test_home/.config/tmux/plugins/catppuccin-tmux"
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
  new-session -d -s tabs -n editor
sleep 1

tmux_option() {
  HOME="$test_home" tmux -L "$socket" show-option -gqv "$1"
}

assert_option() {
  local option="$1"
  local expected="$2"
  local actual
  actual="$(tmux_option "$option")"
  [[ "$actual" == "$expected" ]] || {
    printf '%s: expected %q, got %q\n' "$option" "$expected" "$actual" >&2
    exit 1
  }
}

expected_default='#[fg=#1a2640 bg=default nobold]#[bg=#1a2640]#[fg=#{?window_bell_flag,#e0af68,#{?#{P:#{?@agent_running,1,}},#e0af68,default}}]#I #W#{?window_zoomed_flag, 󰍊,}#[fg=#1a2640 bg=default nobold]#[default]'
expected_current='#[fg=#3d59a1 bg=default nobold]#[bg=#3d59a1]#[fg=#7dcfff bold]#I #[fg=#ffffff]#W#{?window_zoomed_flag, 󰍊,}#[fg=#3d59a1 bg=default nobold]#[default]'

assert_option window-style 'bg=default'
assert_option window-active-style 'bg=default'
assert_option status-bg 'default'
assert_option window-status-separator '  '
assert_option window-status-style 'fg=#737daa'
assert_option window-status-current-style 'default'
assert_option window-status-format "$expected_default"
assert_option window-status-current-format "$expected_current"

prefix_n_binding="$(HOME="$test_home" tmux -L "$socket" list-keys -T prefix n)"
[[ "$prefix_n_binding" == *'command-prompt'*'rename-window'* ]] || {
  printf 'Prefix + n is not bound to rename-window:\n%s\n' "$prefix_n_binding" >&2
  exit 1
}

HOME="$test_home" tmux -L "$socket" rename-window -t tabs:editor renamed
renamed_window="$(HOME="$test_home" tmux -L "$socket" display-message -p -t tabs:renamed '#W')"
[[ "$renamed_window" == renamed ]]
expanded_current="$(HOME="$test_home" tmux -L "$socket" display-message -p -t tabs:renamed '#{T:window-status-current-format}')"
[[ "$expanded_current" == *'renamed'* ]]

printf 'tmux window tab checks passed\n'
