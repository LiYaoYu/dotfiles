#!/bin/bash

source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/icons.sh"

# Get disk usage percentage for root filesystem
DISK_USAGE=$(df -h / | awk 'NR==2 {print $5}')
DISK_PERCENT=$(echo "$DISK_USAGE" | sed 's/%//' | awk '{print int($1)}')

# Determine color based on usage
if [ "$DISK_PERCENT" -lt 40 ]; then
    COLOR=$BLUE
elif [ "$DISK_PERCENT" -lt 80 ]; then
    COLOR=$YELLOW
elif [ "$DISK_PERCENT" -lt 90 ]; then
    COLOR=$ORANGE
else
    COLOR=$RED
fi

sketchybar --set $NAME icon.color="$COLOR" label="${DISK_USAGE}"
