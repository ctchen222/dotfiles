#!/bin/bash

sketchybar --add event aerospace_workspace_change
sketchybar --add event aerospace_update_windows

for sid in $(aerospace list-workspaces --monitor 1); do
  sketchybar --add item space.$sid left \
    --subscribe space.$sid aerospace_workspace_change \
    --set space.$sid \
    click_script="aerospace workspace $sid" \
    drawing=off \
    background.color="$BACKGROUND_2" \
    background.corner_radius=0 \
    background.drawing=off \
    background.height=22 \
    icon="$sid" \
    icon.font="$FONT:Bold:12.0" \
    icon.color="$GREY" \
    icon.padding_left=6 \
    icon.padding_right=6 \
    label.drawing=off \
    script="$PLUGIN_DIR/aerospace.sh $sid"
done

# Load on startup
for sid in $(aerospace list-workspaces --monitor 1 --empty no); do
  sketchybar --set space.$sid drawing=on
done

# Initialize the focused workspace highlight after a bar reload.
CURRENT_WORKSPACE=$(aerospace list-workspaces --focused)
sketchybar --set space.$CURRENT_WORKSPACE background.drawing=on \
  background.corner_radius=4 background.color="$BLUE" icon.color="$BLACK"

sketchybar --add item space_separator left \
  --set space_separator icon="│" \
  icon.font="$FONT:Regular:11.0" \
  icon.color="0x88565F89" \
  icon.padding_left=6 \
  icon.padding_right=6 \
  label.drawing=off \
  background.drawing=off \
  script="$PLUGIN_DIR/space_windows.sh" \
  --subscribe space_separator aerospace_update_windows \
  --subscribe space_separator aerospace_workspace_change
