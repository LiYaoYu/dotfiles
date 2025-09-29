#!/bin/bash

source "$CONFIG_DIR/colors.sh"

POPUP_STATE_FILE="/tmp/sketchybar_apple_popup_state"

# Handle mouse events for apple logo popup
if [ "$SENDER" = "mouse.entered" ]; then
    # Show popup and mark as active
    sketchybar --set apple.logo popup.drawing=on
    echo "active" > "$POPUP_STATE_FILE"

    # Set hover background color for menu items
    if [ "$NAME" != "apple.logo" ]; then
        sketchybar --set "$NAME" background.color=0x40ffffff
    fi

elif [ "$SENDER" = "mouse.exited" ]; then
    # Mark as inactive and start countdown
    echo "inactive" > "$POPUP_STATE_FILE"

    # Remove hover background color for menu items
    if [ "$NAME" != "apple.logo" ]; then
        sketchybar --set "$NAME" background.color=0x00000000
    fi

    # Wait and check if still inactive before hiding
    (
        sleep 0.1
        if [ -f "$POPUP_STATE_FILE" ] && [ "$(cat "$POPUP_STATE_FILE")" = "inactive" ]; then
            sketchybar --set apple.logo popup.drawing=off
            rm -f "$POPUP_STATE_FILE"
        fi
    ) &
fi