#!/usr/bin/env bash

# Time item (bottom) - added first, takes no horizontal space
time_item=(
    label="$(date '+%H:%M')"
    update_freq=30
    y_offset=-6
    label.font="$FONT:Bold:14.0"
    label.width=70
    label.align=center
    icon.drawing=off
    width=0
    script="$PLUGIN_DIR/datetime.sh"
)

# Date item (top) - added second, takes the actual space
date_item=(
    label="$(date '+%a %d %b')"
    update_freq=30
    y_offset=6
    label.font="$FONT:Bold:10.0"
    label.width=70
    label.align=center
    icon.drawing=off
    script="$PLUGIN_DIR/datetime.sh"
)

sketchybar --add item time right \
           --set time "${time_item[@]}" \
                      click_script="$PLUGIN_DIR/../popup/popup 'control-center'" \
           --subscribe time system_woke

sketchybar --add item date right \
           --set date "${date_item[@]}" \
                      padding_left=15 \
                      click_script="$PLUGIN_DIR/../popup/popup 'control-center'" \
           --subscribe date system_woke
