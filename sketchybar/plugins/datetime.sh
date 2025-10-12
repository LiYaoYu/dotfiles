#!/bin/bash

source "$CONFIG_DIR/colors.sh"

update_datetime() {
    CURRENT_DATE=$(date '+%a %d %b')
    CURRENT_TIME=$(date '+%H:%M')

    sketchybar --set date label="$CURRENT_DATE" \
               --set time label="$CURRENT_TIME"
}

update_datetime
