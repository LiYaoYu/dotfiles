#!/usr/bin/env bash

source "$CONFIG_DIR/colors.sh"

bluetooth=(
    update_freq=10
    script="$PLUGIN_DIR/bluetooth.sh"
    label.max_chars=7
    label.width=80
    scroll_texts=true
)

sketchybar --add item bluetooth right \
           --set bluetooth "${bluetooth[@]}" \
           --subscribe bluetooth system_woke
