#!/usr/bin/env bash
set -euo pipefail

tmux_root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
managed_home="${TMUX_DOTFILES_HOME:-$HOME}"
config_root="$managed_home/.config/tmux"
backup_root="${TMUX_DOTFILES_BACKUP_ROOT:-$managed_home/.local/share/dotfiles-backups/tmux-agent-workflow}"

managed_names=(tmux.conf tmux.reset.conf script tests)
catppuccin_modules=(git kube node)
catppuccin_root="${TMUX_CATPPUCCIN_ROOT:-$config_root/plugins/catppuccin-tmux/custom}"
legacy_catppuccin_root="$managed_home/.tmux/plugins/catppuccin-tmux/custom"

canonicalize_directory_path() {
  local raw_path="$1"
  [[ "$raw_path" == /* ]] || raw_path="$PWD/$raw_path"

  local part
  local -a input_parts normalized_parts
  IFS='/' read -r -a input_parts <<< "$raw_path"
  for part in "${input_parts[@]}"; do
    case "$part" in
      ''|.) ;;
      ..)
        if (( ${#normalized_parts[@]} > 0 )); then
          unset "normalized_parts[$((${#normalized_parts[@]} - 1))]"
        fi
        ;;
      *) normalized_parts+=("$part") ;;
    esac
  done

  local normalized_path joined suffix=""
  if (( ${#normalized_parts[@]} == 0 )); then
    normalized_path="/"
  else
    joined="$(IFS=/; printf '%s' "${normalized_parts[*]}")"
    normalized_path="/$joined"
  fi

  local existing_path="$normalized_path"
  while [[ ! -d "$existing_path" && "$existing_path" != / ]]; do
    suffix="/$(basename "$existing_path")$suffix"
    existing_path="$(dirname "$existing_path")"
  done
  printf '%s%s\n' "$(cd "$existing_path" && pwd -P)" "$suffix"
}

assert_distinct_catppuccin_roots() {
  local current_root legacy_root
  current_root="$(canonicalize_directory_path "$catppuccin_root")"
  legacy_root="$(canonicalize_directory_path "$legacy_catppuccin_root")"
  [[ "$current_root" != "$legacy_root" ]] || {
    printf 'refusing layout operation; current and legacy Catppuccin roots alias: %s\n' \
      "$current_root" >&2
    exit 1
  }
}

source_for() {
  printf '%s/%s\n' "$tmux_root" "$1"
}

is_managed_link() {
  local name="$1"
  local target="$config_root/$name"
  local source
  source="$(source_for "$name")"
  [[ -L "$target" && "$(readlink "$target")" == "$source" ]]
}

catppuccin_source_for() {
  printf '%s/catppuccin/%s.sh\n' "$tmux_root" "$1"
}

catppuccin_target_for() {
  printf '%s/%s.sh\n' "$catppuccin_root" "$1"
}

is_catppuccin_managed() {
  local module="$1" source target
  source="$(catppuccin_source_for "$module")"
  target="$(catppuccin_target_for "$module")"
  [[ -L "$target" && "$(readlink "$target")" == "$source" ]]
}

retire_agent_workflow_artifacts() {
  local target source
  for target in "$config_root/vendor" \
    "$catppuccin_root/agent.sh" \
    "$legacy_catppuccin_root/agent.sh"; do
    case "$target" in
      "$config_root/vendor") source="$tmux_root/vendor" ;;
      *) source="$tmux_root/catppuccin/agent.sh" ;;
    esac

    [[ -e "$target" || -L "$target" ]] || continue
    [[ -L "$target" && "$(readlink "$target")" == "$source" ]] || {
      printf 'refusing to remove unmanaged retired agent artifact: %s\n' "$target" >&2
      exit 1
    }
    unlink "$target"
  done
}

install_layout() {
  local name module
  assert_distinct_catppuccin_roots
  retire_agent_workflow_artifacts
  local latest_file="$backup_root/latest"
  local backup_dir=""
  if [[ -f "$latest_file" && -d "$(cat "$latest_file")" ]]; then
    backup_dir="$(cat "$latest_file")"
  else
    backup_dir="$backup_root/$(date '+%Y%m%d-%H%M%S')-$$"
  fi

  # A marked backup is the immutable baseline for one active installation.
  # Never replace drifted targets or rewrite entries in that baseline.
  if [[ -f "$backup_dir/.layout-active" ]]; then
    for name in "${managed_names[@]}"; do
      is_managed_link "$name" || {
        printf 'refusing layout reinstall; managed target drifted: %s/%s\n' \
          "$config_root" "$name" >&2
        exit 1
      }
    done
    for module in "${catppuccin_modules[@]}"; do
      is_catppuccin_managed "$module" || {
        printf 'refusing layout reinstall; managed Catppuccin target drifted: %s\n' \
          "$(catppuccin_target_for "$module")" >&2
        exit 1
      }
      local legacy_active_target="$legacy_catppuccin_root/$module.sh"
      [[ ! -e "$legacy_active_target" && ! -L "$legacy_active_target" ]] || {
        printf 'refusing layout reinstall; legacy Catppuccin target changed after install: %s\n' \
          "$legacy_active_target" >&2
        exit 1
      }
    done
    printf 'tmux layout already managed\n'
    return
  fi

  mkdir -p "$config_root" "$backup_dir" "$catppuccin_root"

  # Validate every source and backup destination before the first mutation.
  # This also upgrades backups created by the earlier legacy-path installer,
  # but refuses any ambiguous collision instead of overwriting the baseline.
  for name in "${managed_names[@]}"; do
    local source target backup
    source="$(source_for "$name")"
    target="$config_root/$name"
    backup="$backup_dir/$name"
    [[ -e "$source" ]] || {
      printf 'missing managed source: %s\n' "$source" >&2
      exit 1
    }
    if ! is_managed_link "$name" \
      && [[ -e "$target" || -L "$target" ]] \
      && [[ -e "$backup" || -L "$backup" ]]; then
      printf 'refusing layout install; baseline entry already exists: %s\n' "$backup" >&2
      exit 1
    fi
  done
  for module in "${catppuccin_modules[@]}"; do
    local catppuccin_source catppuccin_target catppuccin_backup
    local legacy_target legacy_backup
    catppuccin_source="$(catppuccin_source_for "$module")"
    catppuccin_target="$(catppuccin_target_for "$module")"
    catppuccin_backup="$backup_dir/catppuccin-$module.sh"
    legacy_target="$legacy_catppuccin_root/$module.sh"
    legacy_backup="$backup_dir/legacy-catppuccin-$module.sh"
    [[ -e "$catppuccin_source" ]] || {
      printf 'missing Catppuccin module source: %s\n' "$catppuccin_source" >&2
      exit 1
    }
    if ! is_catppuccin_managed "$module" \
      && [[ -e "$catppuccin_target" || -L "$catppuccin_target" ]] \
      && [[ -e "$catppuccin_backup" || -L "$catppuccin_backup" ]]; then
      printf 'refusing layout install; baseline entry already exists: %s\n' \
        "$catppuccin_backup" >&2
      exit 1
    fi
    if [[ -e "$legacy_target" || -L "$legacy_target" ]] \
      && [[ -e "$legacy_backup" || -L "$legacy_backup" ]]; then
      printf 'refusing layout install; legacy baseline entry already exists: %s\n' \
        "$legacy_backup" >&2
      exit 1
    fi
  done

  for name in "${managed_names[@]}"; do
    local source
    local target="$config_root/$name"
    source="$(source_for "$name")"

    if is_managed_link "$name"; then
      continue
    fi

    if [[ -e "$target" || -L "$target" ]]; then
      mv "$target" "$backup_dir/$name"
    fi
    ln -s "$source" "$target"
  done

  for module in "${catppuccin_modules[@]}"; do
    local catppuccin_source catppuccin_target
    catppuccin_source="$(catppuccin_source_for "$module")"
    catppuccin_target="$(catppuccin_target_for "$module")"
    if ! is_catppuccin_managed "$module"; then
      if [[ -e "$catppuccin_target" || -L "$catppuccin_target" ]]; then
        mv "$catppuccin_target" "$backup_dir/catppuccin-$module.sh"
      fi
      ln -s "$catppuccin_source" "$catppuccin_target"
    fi

    # Preserve the legacy-path state as part of the same immutable baseline.
    local legacy_target="$legacy_catppuccin_root/$module.sh"
    if [[ -e "$legacy_target" || -L "$legacy_target" ]]; then
      mv "$legacy_target" "$backup_dir/legacy-catppuccin-$module.sh"
    fi
  done

  : > "$backup_dir/.layout-active"
  printf '%s\n' "$backup_dir" > "$backup_root/latest"
  printf 'tmux layout installed; backup: %s\n' "$backup_dir"
}

rollback_layout() {
  assert_distinct_catppuccin_roots
  local latest_file="$backup_root/latest"
  [[ -f "$latest_file" ]] || {
    printf 'no tmux layout backup found\n' >&2
    exit 1
  }

  local backup_dir
  backup_dir="$(cat "$latest_file")"
  [[ -d "$backup_dir" ]] || {
    printf 'tmux layout backup is missing: %s\n' "$backup_dir" >&2
    exit 1
  }
  [[ -f "$backup_dir/.layout-active" ]] || {
    printf 'refusing layout rollback; active-install marker is missing: %s\n' \
      "$backup_dir/.layout-active" >&2
    exit 1
  }

  local name module
  for name in "${managed_names[@]}"; do
    local target="$config_root/$name"
    if [[ -e "$target" || -L "$target" ]]; then
      is_managed_link "$name" || {
        printf 'refusing to overwrite unmanaged target: %s\n' "$target" >&2
        exit 1
      }
    fi
  done
  for module in "${catppuccin_modules[@]}"; do
    local catppuccin_target
    catppuccin_target="$(catppuccin_target_for "$module")"
    if [[ -e "$catppuccin_target" || -L "$catppuccin_target" ]]; then
      is_catppuccin_managed "$module" || {
        printf 'refusing to overwrite unmanaged target: %s\n' "$catppuccin_target" >&2
        exit 1
      }
    fi
    local legacy_target="$legacy_catppuccin_root/$module.sh"
    if [[ -e "$legacy_target" || -L "$legacy_target" ]]; then
      printf 'refusing to overwrite legacy Catppuccin target: %s\n' \
        "$legacy_target" >&2
      exit 1
    fi
  done

  for name in "${managed_names[@]}"; do
    local target="$config_root/$name"
    local backup="$backup_dir/$name"
    if [[ -L "$target" ]]; then
      unlink "$target"
    fi
    if [[ -e "$backup" || -L "$backup" ]]; then
      mv "$backup" "$target"
    fi
  done

  for module in "${catppuccin_modules[@]}"; do
    local catppuccin_target backup legacy_target legacy_backup
    catppuccin_target="$(catppuccin_target_for "$module")"
    backup="$backup_dir/catppuccin-$module.sh"
    legacy_target="$legacy_catppuccin_root/$module.sh"
    legacy_backup="$backup_dir/legacy-catppuccin-$module.sh"
    if [[ -L "$catppuccin_target" ]]; then
      unlink "$catppuccin_target"
    fi
    if [[ -e "$backup" || -L "$backup" ]]; then
      mv "$backup" "$catppuccin_target"
    fi
    if [[ -e "$legacy_backup" || -L "$legacy_backup" ]]; then
      mkdir -p "$legacy_catppuccin_root"
      mv "$legacy_backup" "$legacy_target"
    fi
  done

  printf 'tmux layout restored from: %s\n' "$backup_dir"
  rm -f -- "$backup_dir/.layout-active"
  rm -f -- "$latest_file"
}

case "${1:-}" in
  install) install_layout ;;
  rollback) rollback_layout ;;
  *)
    printf 'usage: %s install|rollback\n' "$0" >&2
    exit 2
    ;;
esac
