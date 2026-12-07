#!/bin/bash

volume=(
  icon="􀊩"
  icon.color="$WHITE"
  label.drawing=off
  script="$PLUGIN_DIR/volume.sh"
  padding_left=2
  padding_right=2
)

sketchybar --add item volume right \
  --set volume "${volume[@]}" \
  --subscribe volume volume_change
