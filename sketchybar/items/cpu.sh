#!/bin/bash

sketchybar --add item cpu center \
    --set cpu \
    update_freq=3 \
    icon=􀧓 \
    icon.color=$CYAN \
    script="$PLUGIN_DIR/cpu.sh"
