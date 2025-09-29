#!/usr/bin/env bash

datetime=(
    label="$(date '+%a %d %b %H:%M')"
    update_freq=30
    script="$PLUGIN_DIR/datetime.sh"
    popup.align=right
    popup.background.color=$POPUP_BACKGROUND_COLOR
    popup.background.corner_radius=$POPUP_BACKGROUND_CORNER_RADIUS
)

sketchybar --add item datetime right \
           --set datetime "${datetime[@]}" \
           --subscribe datetime mouse.entered mouse.exited system_woke
