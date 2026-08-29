#!/usr/bin/env bash

show_kube() {
  local index="$1"
  local icon color module text
  icon="$(get_tmux_option '@catppuccin_kube_icon' '⎈')"
  color="$(get_tmux_option '@catppuccin_kube_color' '#89b4fa')"
  text="$(get_tmux_option '@catppuccin_kube_text' '')"
  module="$(build_status_module "$index" "$icon" "$color" "$text")"
  printf '%s\n' "$module"
}
