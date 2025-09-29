#!/bin/bash

source "$CONFIG_DIR/colors.sh"

FONT="Hack Nerd Font"
FONT_SIZE=16

update_datetime() {
    CURRENT_TIME=$(date '+%a %d %b %H:%M')
    sketchybar --set "$NAME" label="$CURRENT_TIME"
}

# Handle mouse events for datetime popup
if [ "$SENDER" = "mouse.entered" ]; then
    # Clear any existing calendar items
    sketchybar --remove '/datetime\.calendar\..*/' 2>/dev/null

    # Get calendar output
    cal_output=$(cal)

    # Pre-calculate all dimensions before rendering
    event_count=0

    while IFS= read -r line; do
        trimmed_line=$(echo "$line" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')

        if [ -n "$trimmed_line" ]; then
            item_name=$(printf "datetime.calendar.%02d" "$event_count")

            sketchybar --add item "$item_name" popup.datetime \
                       --set "$item_name" \
                             label="$line" \
                             label.width=215 \
                             label.font="$FONT:Bold:$FONT_SIZE.0" \
                             background.corner_radius=6 \
                             background.padding_left=8 \
                             background.padding_right=8

            ((event_count++))
        fi
    done <<< "$cal_output"

    # Show popup
    sketchybar --set datetime popup.drawing=on

elif [ "$SENDER" = "mouse.exited" ]; then
    # Hide popup with delay, but check if mouse re-entered
    sleep 0.1
    # Only hide if popup is still showing (mouse hasn't re-entered)
    current_state=$(sketchybar --query datetime | jq -r '.popup.drawing')
    if [ "$current_state" = "on" ]; then
        sketchybar --set datetime popup.drawing=off
    fi

else
    # Regular update
    update_datetime
fi
