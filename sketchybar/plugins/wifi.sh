#!/bin/bash

source "$CONFIG_DIR/icons.sh"

WIFI=$(/System/Library/PrivateFrameworks/Apple80211.framework/Versions/Current/Resources/airport -I | grep -o 'SSID:.*' | cut -d ' ' -f2-)

if [ -z "$WIFI" ]; then
  ICON="$WIFI_DISCONNECTED"
else
  ICON="$WIFI_CONNECTED"
fi

sketchybar --set "$NAME" icon="$ICON"
