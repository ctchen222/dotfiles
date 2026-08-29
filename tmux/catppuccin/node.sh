#!/usr/bin/env bash

show_node() {
  local index="$1"
  local icon color module text
  icon="$(get_tmux_option '@catppuccin_node_icon' '󰎙')"
  color="$(get_tmux_option '@catppuccin_node_color' '#a6e3a1')"
  text="$(get_tmux_option '@catppuccin_node_text' '')"
  module="$(build_status_module "$index" "$icon" "$color" "$text")"
  printf '%s\n' "$module"
}
