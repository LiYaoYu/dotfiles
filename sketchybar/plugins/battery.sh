#!/bin/bash

source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/icons.sh"

update_battery() {
    PERCENTAGE="$(pmset -g batt | grep -Eo "\d+%" | cut -d% -f1)"
    CHARGING="$(pmset -g batt | grep 'AC Power')"
    TIME_REMAINING="$(pmset -g batt | grep -Eo "\d+:\d+" | head -1)"

    if [ "$PERCENTAGE" = "" ]; then
        exit 0
    fi

    case "${PERCENTAGE}" in
        9[0-9]|100) ICON="$BATTERY_100"
        ;;
        [6-8][0-9]) ICON="$BATTERY_75"
        ;;
        [3-5][0-9]) ICON="$BATTERY_50"
        ;;
        [1-2][0-9]) ICON="$BATTERY_25"
        ;;
        *) ICON="$BATTERY_0"
    esac

    if [[ "$CHARGING" != "" ]]; then
        ICON="$BATTERY_CHARGING"
        STATUS="Charging"
        if [[ "$TIME_REMAINING" != "" ]]; then
            TIME_INFO="$TIME_REMAINING until full"
        else
            TIME_INFO="Calculating..."
        fi
    else
        STATUS="On Battery"
        if [[ "$TIME_REMAINING" != "" ]]; then
            TIME_INFO="$TIME_REMAINING remaining"
        else
            TIME_INFO="Time remaining unknown"
        fi
    fi

    sketchybar --set "$NAME" icon="$ICON" label="${PERCENTAGE}%" \
               --set battery.details icon="$STATUS" label="$TIME_INFO"
}

# Handle mouse events
if [ "$SENDER" = "mouse.entered" ]; then
    sketchybar --set "$NAME" popup.drawing=on
elif [ "$SENDER" = "mouse.exited" ]; then
    # Hide popup with delay, but check if mouse re-entered
    sleep 0.1
    # Only hide if popup is still showing (mouse hasn't re-entered)
    current_state=$(sketchybar --query "$NAME" | jq -r '.popup.drawing')
    if [ "$current_state" = "on" ]; then
        sketchybar --set "$NAME" popup.drawing=off
    fi
else
    update_battery
fi
