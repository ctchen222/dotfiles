#!/usr/bin/env bash
set -euo pipefail

tmux_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
test_root="$(mktemp -d /private/tmp/tmux-layout-test.XXXXXX)"
test_home="$test_root/home"
backup_root="$test_root/backups"

cleanup() {
  case "$test_root" in
    /private/tmp/tmux-layout-test.*) rm -rf -- "$test_root" ;;
  esac
}
trap cleanup EXIT

mkdir -p "$test_home/.config/tmux/script" "$test_home/.config/tmux/tests" \
  "$test_home/.config/tmux/plugins/catppuccin-tmux/custom" \
  "$test_home/.tmux/plugins/catppuccin-tmux/custom"
printf 'legacy config\n' > "$test_home/.config/tmux/tmux.conf"
printf 'legacy reset\n' > "$test_home/.config/tmux/tmux.reset.conf"
printf 'legacy script\n' > "$test_home/.config/tmux/script/legacy.sh"
printf 'legacy test\n' > "$test_home/.config/tmux/tests/legacy.sh"
printf 'xdg catppuccin git\n' > "$test_home/.config/tmux/plugins/catppuccin-tmux/custom/git.sh"
printf 'legacy-path catppuccin git\n' > "$test_home/.tmux/plugins/catppuccin-tmux/custom/git.sh"
# A prior Agent Inbox install leaves these managed links behind after its
# sources are removed.  Installation must retire only those known links.
ln -s "$tmux_root/vendor" "$test_home/.config/tmux/vendor"
ln -s "$tmux_root/catppuccin/agent.sh" \
  "$test_home/.config/tmux/plugins/catppuccin-tmux/custom/agent.sh"
ln -s "$tmux_root/catppuccin/agent.sh" \
  "$test_home/.tmux/plugins/catppuccin-tmux/custom/agent.sh"

TMUX_DOTFILES_HOME="$test_home" \
TMUX_DOTFILES_BACKUP_ROOT="$backup_root" \
  "$tmux_root/manage-layout.sh" install

for name in tmux.conf tmux.reset.conf script tests; do
  target="$test_home/.config/tmux/$name"
  [[ -L "$target" ]] || {
    printf 'expected symlink: %s\n' "$target" >&2
    exit 1
  }
done

for module in git kube node; do
  catppuccin_module="$test_home/.config/tmux/plugins/catppuccin-tmux/custom/$module.sh"
  [[ -L "$catppuccin_module" ]] || {
    printf 'expected Catppuccin custom module symlink: %s\n' "$catppuccin_module" >&2
    exit 1
  }
done

[[ "$(cat "$backup_root/latest")" == "$backup_root"/* ]]
[[ ! -e "$test_home/.config/tmux/vendor" && ! -L "$test_home/.config/tmux/vendor" ]]
[[ ! -e "$test_home/.config/tmux/plugins/catppuccin-tmux/custom/agent.sh" && ! -L "$test_home/.config/tmux/plugins/catppuccin-tmux/custom/agent.sh" ]]
[[ ! -e "$test_home/.tmux/plugins/catppuccin-tmux/custom/agent.sh" && ! -L "$test_home/.tmux/plugins/catppuccin-tmux/custom/agent.sh" ]]

first_backup="$(cat "$backup_root/latest")"
[[ -f "$first_backup/.layout-active" ]]
[[ "$(cat "$first_backup/catppuccin-git.sh")" == 'xdg catppuccin git' ]]
[[ "$(cat "$first_backup/legacy-catppuccin-git.sh")" == 'legacy-path catppuccin git' ]]
TMUX_DOTFILES_HOME="$test_home" \
TMUX_DOTFILES_BACKUP_ROOT="$backup_root" \
  "$tmux_root/manage-layout.sh" install
[[ "$(cat "$backup_root/latest")" == "$first_backup" ]]

# Replacing an active managed link is drift, not a new backup baseline.
xdg_git="$test_home/.config/tmux/plugins/catppuccin-tmux/custom/git.sh"
unlink "$xdg_git"
printf 'post-install drift\n' > "$xdg_git"
if TMUX_DOTFILES_HOME="$test_home" \
  TMUX_DOTFILES_BACKUP_ROOT="$backup_root" \
  "$tmux_root/manage-layout.sh" install; then
  printf 'layout reinstall must refuse to overwrite drifted targets\n' >&2
  exit 1
fi
[[ "$(cat "$xdg_git")" == 'post-install drift' ]]
[[ "$(cat "$first_backup/catppuccin-git.sh")" == 'xdg catppuccin git' ]]
if TMUX_DOTFILES_HOME="$test_home" \
  TMUX_DOTFILES_BACKUP_ROOT="$backup_root" \
  "$tmux_root/manage-layout.sh" rollback; then
  printf 'layout rollback must refuse to overwrite drifted targets\n' >&2
  exit 1
fi
[[ "$(cat "$xdg_git")" == 'post-install drift' ]]
rm -f -- "$xdg_git"
ln -s "$tmux_root/catppuccin/git.sh" "$xdg_git"

TMUX_DOTFILES_HOME="$test_home" \
TMUX_DOTFILES_BACKUP_ROOT="$backup_root" \
  "$tmux_root/manage-layout.sh" rollback

[[ ! -L "$test_home/.config/tmux/tmux.conf" ]]
[[ "$(cat "$test_home/.config/tmux/tmux.conf")" == 'legacy config' ]]
[[ "$(cat "$test_home/.config/tmux/script/legacy.sh")" == 'legacy script' ]]
[[ ! -e "$test_home/.config/tmux/vendor" && ! -L "$test_home/.config/tmux/vendor" ]]
for module in kube node; do
  [[ ! -e "$test_home/.config/tmux/plugins/catppuccin-tmux/custom/$module.sh" ]]
done
[[ "$(cat "$test_home/.config/tmux/plugins/catppuccin-tmux/custom/git.sh")" == 'xdg catppuccin git' ]]
[[ "$(cat "$test_home/.tmux/plugins/catppuccin-tmux/custom/git.sh")" == 'legacy-path catppuccin git' ]]
[[ ! -e "$backup_root/latest" ]]

# The configurable current root must never alias the legacy root; otherwise a
# dual-path migration could back up and restore the same target twice.
alias_home="$test_root/alias-home"
alias_backup_root="$test_root/alias-backups"
alias_root="$alias_home/.tmux/plugins/catppuccin-tmux/custom"
mkdir -p "$alias_root"
printf 'alias-root original\n' > "$alias_root/git.sh"
if TMUX_DOTFILES_HOME="$alias_home" \
  TMUX_DOTFILES_BACKUP_ROOT="$alias_backup_root" \
  TMUX_CATPPUCCIN_ROOT="$alias_home/.tmux/plugins/catppuccin-tmux/../catppuccin-tmux/custom" \
  "$tmux_root/manage-layout.sh" install; then
  printf 'layout install must reject aliased current and legacy roots\n' >&2
  exit 1
fi
[[ "$(cat "$alias_root/git.sh")" == 'alias-root original' ]]
[[ ! -e "$alias_backup_root/latest" ]]

printf 'layout install and rollback checks passed\n'
