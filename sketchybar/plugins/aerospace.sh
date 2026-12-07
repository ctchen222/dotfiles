#!/bin/bash

source "$CONFIG_DIR/colors.sh"

if [ "$SENDER" = "aerospace_workspace_change" ]; then
  if [ "$1" = "$FOCUSED_WORKSPACE" ]; then
    sketchybar --set "$NAME" background.drawing=on \
                           background.corner_radius=4 \
                           background.color="$BLUE" \
                           icon.color="$BLACK"
  else
    sketchybar --set "$NAME" background.drawing=off \
                           background.corner_radius=0 \
                           icon.color="$GREY"
  fi
else
  CURRENT_WORKSPACE=$(aerospace list-workspaces --focused)
  if [ "$1" = "$CURRENT_WORKSPACE" ]; then
    sketchybar --set "$NAME" background.drawing=on \
                           background.corner_radius=4 \
                           background.color="$BLUE" \
                           icon.color="$BLACK"
  else
    sketchybar --set "$NAME" background.drawing=off \
                           background.corner_radius=0 \
                           icon.color="$GREY"
  fi
fi
