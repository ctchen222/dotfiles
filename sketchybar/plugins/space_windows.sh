#!/bin/bash

if [ "$SENDER" = "aerospace_workspace_change" ]; then
  # Hide previous workspace if empty
  prevapps=$(aerospace list-windows --workspace "$PREV_WORKSPACE" 2>/dev/null | wc -l)
  if [ "$prevapps" -eq 0 ]; then
    sketchybar --set space.$PREV_WORKSPACE drawing=off
  fi

  # Always show focused workspace
  sketchybar --set space.$FOCUSED_WORKSPACE drawing=on
fi