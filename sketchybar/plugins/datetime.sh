#!/bin/bash

source "$CONFIG_DIR/colors.sh"

update_datetime() {
    CURRENT_TIME=$(date '+%a %d %b %H:%M')
    sketchybar --set "$NAME" label="$CURRENT_TIME"
}

update_datetime
