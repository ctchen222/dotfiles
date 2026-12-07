#!/bin/bash

source "$CONFIG_DIR/icons.sh"

if [ "$SENDER" = "volume_change" ]; then
  VOLUME="$INFO"

  case "$VOLUME" in
    [0-9]) ICON="$VOLUME_10" ;;
    [1-2][0-9]) ICON="$VOLUME_33" ;;
    [3-5][0-9]) ICON="$VOLUME_66" ;;
    [6-9][0-9]|100) ICON="$VOLUME_100" ;;
    *) ICON="$VOLUME_0" ;;
  esac

  sketchybar --set "$NAME" icon="$ICON"
fi
