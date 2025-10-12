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
        COLOR=$GREEN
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

        # Determine color based on battery percentage
        if [ "$PERCENTAGE" -ge 70 ]; then
            COLOR=$GREEN
        elif [ "$PERCENTAGE" -ge 40 ]; then
            COLOR=$YELLOW
        elif [ "$PERCENTAGE" -ge 20 ]; then
            COLOR=$ORANGE
        else
            COLOR=$RED
        fi
    fi

    sketchybar --set "$NAME" icon="$ICON" icon.color="$COLOR" label="${PERCENTAGE}%"
}

# Handle different events
if [ "$SENDER" = "mouse.entered" ]; then
    sketchybar --set "$NAME" label.drawing=on
elif [ "$SENDER" = "mouse.exited" ]; then
    sketchybar --set "$NAME" label.drawing=off
else
    update_battery
fi
