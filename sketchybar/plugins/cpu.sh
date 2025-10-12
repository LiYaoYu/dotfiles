#!/bin/bash

source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/icons.sh"

CPU_USAGE=$(top -l 1 | grep -E "^CPU" | grep -o '[0-9]\+\.[0-9]\+%' | head -1)
CPU_PERCENT=$(echo "$CPU_USAGE" | sed 's/%//' | awk '{print int($1)}')

# Determine color based on usage
if [ "$CPU_PERCENT" -lt 40 ]; then
    COLOR=$BLUE
elif [ "$CPU_PERCENT" -lt 80 ]; then
    COLOR=$YELLOW
elif [ "$CPU_PERCENT" -lt 90 ]; then
    COLOR=$ORANGE
else
    COLOR=$RED
fi

sketchybar --set $NAME icon.color="$COLOR" label="${CPU_USAGE}"

# Push data to graph (normalize to 0-100 range)
sketchybar --push cpu.graph "$CPU_PERCENT"