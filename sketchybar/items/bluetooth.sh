#!/usr/bin/env bash

source "$CONFIG_DIR/colors.sh"

bluetooth=(
    update_freq=10
    script="$PLUGIN_DIR/bluetooth.sh"
    label.max_chars=7
    label.width=80
    scroll_texts=true
    popup.align=right
    popup.background.color=$POPUP_BACKGROUND_COLOR
    popup.background.corner_radius=$POPUP_BACKGROUND_CORNER_RADIUS
)

sketchybar --add item bluetooth right \
           --set bluetooth "${bluetooth[@]}" \
           --subscribe bluetooth mouse.entered mouse.exited system_woke
