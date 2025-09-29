#!/bin/bash

source "$CONFIG_DIR/colors.sh"

wifi=(
    script="$PLUGIN_DIR/wifi.sh"
    label.max_chars=7
    label.width=80
    scroll_texts=true
)


sketchybar --add item wifi right \
           --set wifi "${wifi[@]}" \
           --subscribe wifi wifi_change system_woke

