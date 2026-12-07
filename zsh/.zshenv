# Prefer Homebrew ripgrep over Codex bundled rg, which can hang in this environment.
if [[ -x /opt/homebrew/bin/rg ]]; then
  rg() {
    command /opt/homebrew/bin/rg "$@"
  }
fi
. "$HOME/.cargo/env"
