#!/usr/bin/env bash

datetime=(
    label="$(date '+%a %d %b %H:%M')"
    update_freq=30
    script="$PLUGIN_DIR/datetime.sh"
)

sketchybar --add item datetime right \
           --set datetime "${datetime[@]}" \
           --subscribe datetime system_woke
