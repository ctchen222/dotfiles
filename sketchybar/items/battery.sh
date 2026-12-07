#!/bin/bash

battery=(
  script="$PLUGIN_DIR/battery.sh"
  icon.font="$FONT:Regular:16.0"
  label.font="$FONT:Medium:12.0"
  update_freq=120
  updates=on
  padding_left=2
  padding_right=8
)

sketchybar --add item battery right \
  --set battery "${battery[@]}" \
  --subscribe battery power_source_change system_woke

# Group right items
sketchybar --add bracket status wifi volume battery \
  --set status background.color="$BAR_COLOR" \
                background.corner_radius=0 \
                background.height=24
