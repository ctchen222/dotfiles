#!/bin/bash

sketchybar --add item clock center \
    --set clock \
    update_freq=10 \
    icon=􀐫 \
    icon.color=$YELLOW \
    script="$PLUGIN_DIR/clock.sh"
