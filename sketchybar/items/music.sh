#!/bin/bash

music=(
  script="$PLUGIN_DIR/music.sh"
  icon="􁁒"
  icon.color="$MAGENTA"
  label=""
  label.font="$FONT:Medium:12.0"
  label.max_chars=25
  background.color="$BACKGROUND_1"
  background.corner_radius=6
  background.height=24
  padding_right=4
)

sketchybar --add item music right \
  --set music "${music[@]}" \
  --subscribe music media_change system_woke
