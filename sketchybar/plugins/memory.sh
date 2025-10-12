#!/bin/bash

source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/icons.sh"

MEMORY_USAGE=$(top -l 1 | grep PhysMem | awk '{
    used = $2; total = $4;
    gsub(/M/, "", used); gsub(/M/, "", total);
    printf "%.1f%%", (used/total)*100
}')
MEMORY_PERCENT=$(echo "$MEMORY_USAGE" | sed 's/%//' | awk '{print int($1)}')

# Determine color based on usage
if [ "$MEMORY_PERCENT" -lt 40 ]; then
    COLOR=$BLUE
elif [ "$MEMORY_PERCENT" -lt 80 ]; then
    COLOR=$YELLOW
elif [ "$MEMORY_PERCENT" -lt 90 ]; then
    COLOR=$ORANGE
else
    COLOR=$RED
fi

sketchybar --set $NAME icon.color="$COLOR" label="${MEMORY_USAGE}"