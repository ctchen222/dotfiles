#!/usr/bin/env bash

show_git() {
  local index="$1"
  local icon color module text
  icon="$(get_tmux_option '@catppuccin_git_icon' '')"
  color="$(get_tmux_option '@catppuccin_git_color' '#cba6f7')"
  text="$(get_tmux_option '@catppuccin_git_text' '')"
  module="$(build_status_module "$index" "$icon" "$color" "$text")"
  printf '%s\n' "$module"
}
