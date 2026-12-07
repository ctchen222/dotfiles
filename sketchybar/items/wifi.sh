#!/bin/bash

wifi=(
  icon="􀙇"
  icon.color="$WHITE"
  label.drawing=off
  script="$PLUGIN_DIR/wifi.sh"
  padding_left=2
  padding_right=2
)

sketchybar --add item wifi right \
  --set wifi "${wifi[@]}" \
  --subscribe wifi wifi_change
