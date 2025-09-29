#!/bin/bash

battery_icon=(
    update_freq=120
    script="$PLUGIN_DIR/battery.sh"
    label.width=45
    popup.align=right
    popup.background.color=$POPUP_BACKGROUND_COLOR
    popup.background.corner_radius=$POPUP_BACKGROUND_CORNER_RADIUS
    popup.background.shadow.drawing=on
)

battery_details=(
    icon.font="$FONT:Bold:$FONT_SIZE.0"
    label.font="$FONT:Bold:$FONT_SIZE.0"
)

sketchybar --add item battery right \
           --set battery "${battery_icon[@]}" \
           --subscribe battery system_woke power_source_change mouse.entered mouse.exited \
           --add item battery.details popup.battery \
           --set battery.details "${battery_details[@]}"
