#!/usr/bin/env bash

source "$CONFIG_DIR/colors.sh"

CURRENT_WORKSPACE=$(aerospace list-workspaces --focused)
PREVIOUS_STATE_FILE="/tmp/sketchybar_previous_workspace"

PREVIOUS_WORKSPACE=""

if [ -f "$PREVIOUS_STATE_FILE" ]; then
    PREVIOUS_WORKSPACE=$(cat "$PREVIOUS_STATE_FILE")
fi

# Only update if the workspace actually changed
if [ "$CURRENT_WORKSPACE" != "$PREVIOUS_WORKSPACE" ]; then
    if [ -n "$PREVIOUS_WORKSPACE" ]; then
        sketchybar --set space.$PREVIOUS_WORKSPACE icon.color=$GREY 2>/dev/null
    fi

    if [ -n "$CURRENT_WORKSPACE" ]; then
        sketchybar --set space.$CURRENT_WORKSPACE icon.color=$BLUE 2>/dev/null
    fi

    # Save current workspace as previous for next time
    echo "$CURRENT_WORKSPACE" > "$PREVIOUS_STATE_FILE"
fi
