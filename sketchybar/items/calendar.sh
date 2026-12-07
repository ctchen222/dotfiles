#!/bin/bash

calendar=(
  icon="􀧞"
  icon.color="$ACCENT"
  update_freq=30
  script="$PLUGIN_DIR/calendar.sh"
  background.color="$BAR_COLOR"
  background.corner_radius=0
  background.height=24
  padding_left=4
)

sketchybar --add item calendar right \
  --set calendar "${calendar[@]}" \
  --subscribe calendar system_woke
