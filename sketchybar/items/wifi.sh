#!/bin/bash

source "$CONFIG_DIR/colors.sh"

wifi=(
    script="$PLUGIN_DIR/wifi.sh"
    icon.font="$FONT:Bold:18.0"
    icon.padding_left=2
    icon.padding_right=2
    label.drawing=off
)


sketchybar --add item wifi right \
           --set wifi "${wifi[@]}" \
           --subscribe wifi wifi_change system_woke mouse.entered mouse.exited
