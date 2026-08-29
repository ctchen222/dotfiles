#!/usr/bin/env bash
set -euo pipefail

tmux_root="/Users/ctchen/.config/tmux"
context_script="$tmux_root/script/status-context.sh"
fixture_root="$(mktemp -d)"
stub_bin="$fixture_root/bin"
state_dir="$fixture_root/claude-state"

cleanup() {
  rm -rf "$fixture_root"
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

mkdir -p "$stub_bin" "$state_dir" "$fixture_root/plain"

printf '%s\n' '#!/usr/bin/env bash' 'printf "v22.22.2\n"' > "$stub_bin/node"
printf '%s\n' '#!/usr/bin/env bash' 'printf "corp/dev-cluster\n"' > "$stub_bin/kubectl"
chmod +x "$stub_bin/node" "$stub_bin/kubectl"

test_path="$stub_bin:/usr/bin:/bin:/usr/sbin:/sbin"

actual="$(CLAUDE_WAIT_STATE_DIR="$state_dir" PATH="$test_path" "$context_script" "$fixture_root/plain")"
assert_equal "" "$actual" "plain directory stays quiet"

mkdir -p "$fixture_root/node-project/apps/web/src"
git -C "$fixture_root/node-project" init -q
touch "$fixture_root/node-project/package.json"
actual="$(CLAUDE_WAIT_STATE_DIR="$state_dir" PATH="$test_path" "$context_script" "$fixture_root/node-project/apps/web/src")"
assert_equal "󰎙 v22.22.2  " "$actual" "Node marker is found up to the Git root"

mkdir -p "$fixture_root/kube-project/service" "$fixture_root/kube-project/charts"
git -C "$fixture_root/kube-project" init -q
actual="$(CLAUDE_WAIT_STATE_DIR="$state_dir" PATH="$test_path" "$context_script" "$fixture_root/kube-project/service")"
assert_equal "⎈ dev-cluster  " "$actual" "Kubernetes marker renders the shortened context"

mkdir -p "$fixture_root/outside-parent/child"
touch "$fixture_root/outside-parent/package.json"
actual="$(CLAUDE_WAIT_STATE_DIR="$state_dir" PATH="$test_path" "$context_script" "$fixture_root/outside-parent/child")"
assert_equal "" "$actual" "non-Git paths inspect only the current directory"

printf 'invalid\n' > "$state_dir/invalid"
actual="$(CLAUDE_WAIT_STATE_DIR="$state_dir" PATH="$test_path" "$context_script" "$fixture_root/plain")"
assert_equal "" "$actual" "invalid Claude state is ignored"

printf 'session|window|pane 1|project\n' > "$state_dir/valid"
touch "$fixture_root/node-project/Chart.yaml"
actual="$(CLAUDE_WAIT_STATE_DIR="$state_dir" PATH="$test_path" "$context_script" "$fixture_root/node-project/apps/web/src")"
assert_equal "󰚩 1 · ⎈ dev-cluster · 󰎙 v22.22.2  " "$actual" "contexts use stable order and separators"

actual="$(CLAUDE_WAIT_STATE_DIR="$state_dir" PATH="$test_path" "$context_script" "$fixture_root/missing")"
assert_equal "" "$actual" "missing paths fail silently"

printf 'status context checks passed\n'
