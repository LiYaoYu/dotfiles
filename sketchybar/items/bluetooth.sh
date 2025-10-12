#!/usr/bin/env bash

source "$CONFIG_DIR/colors.sh"

bluetooth=(
    update_freq=10
    script="$PLUGIN_DIR/bluetooth.sh"
    icon.font="$FONT:Bold:18.0"
    icon.padding_left=2
    icon.padding_right=2
    label.drawing=off
)

sketchybar --add item bluetooth right \
           --set bluetooth "${bluetooth[@]}" \
           --subscribe bluetooth system_woke
