#!/bin/bash

battery_icon=(
    update_freq=120
    script="$PLUGIN_DIR/battery.sh"
    label.width=45
    label.drawing=off
)

sketchybar --add item battery right \
           --set battery "${battery_icon[@]}" \
           --subscribe battery system_woke power_source_change mouse.entered mouse.exited
