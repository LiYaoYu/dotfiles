#!/bin/bash

source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/icons.sh"

update_volume() {
    VOLUME=$(osascript -e "output volume of (get volume settings)")
    MUTED=$(osascript -e "output muted of (get volume settings)")

    if [ "$MUTED" = "true" ]; then
        ICON="$VOLUME_0"
        VOLUME_LABEL="Mute"
        MUTE_STATUS="Muted (click to unmute)"
        COLOR=$RED
    else
        case "$VOLUME" in
            [6-9][0-9]|100) ICON="$VOLUME_100" ;;
            [3-5][0-9]) ICON="$VOLUME_66" ;;
            [1-9]|[1-2][0-9]) ICON="$VOLUME_33" ;;
            *) ICON="$VOLUME_0" ;;
        esac
        VOLUME_LABEL="${VOLUME}%"
        MUTE_STATUS="Unmuted (click to mute)"

        # Determine color based on volume level
        if [ "$VOLUME" -ge 70 ]; then
            COLOR=$GREEN
        elif [ "$VOLUME" -ge 40 ]; then
            COLOR=$YELLOW
        elif [ "$VOLUME" -ge 20 ]; then
            COLOR=$ORANGE
        else
            COLOR=$RED
        fi
    fi

    sketchybar --set "$NAME" icon="$ICON" icon.color="$COLOR" label="$VOLUME_LABEL"
}

handle_scroll() {
    # Scale scroll delta for more responsive control
    VOLUME_CHANGE=$((SCROLL_DELTA / 2))
    [ "$VOLUME_CHANGE" -eq 0 ] && VOLUME_CHANGE=$((SCROLL_DELTA > 0 ? 1 : -1))

    # Get current volume and calculate new volume in a single AppleScript call
    NEW_VOLUME=$(
        osascript -e "
        set currentVol to output volume of (get volume settings)
        set newVol to currentVol + $VOLUME_CHANGE
        if newVol < 0 then set newVol to 0
        if newVol > 100 then set newVol to 100
        set volume output volume newVol
        return newVol"
    )

    # Update display immediately with calculated icon and color
    case "$NEW_VOLUME" in
        [6-9][0-9]|100) ICON="$VOLUME_100" ;;
        [3-5][0-9]) ICON="$VOLUME_66" ;;
        [1-9]|[1-2][0-9]) ICON="$VOLUME_33" ;;
        *) ICON="$VOLUME_0" ;;
    esac

    # Determine color based on volume level
    if [ "$NEW_VOLUME" -ge 70 ]; then
        COLOR=$GREEN
    elif [ "$NEW_VOLUME" -ge 40 ]; then
        COLOR=$YELLOW
    elif [ "$NEW_VOLUME" -ge 20 ]; then
        COLOR=$ORANGE
    else
        COLOR=$RED
    fi

    sketchybar --set "$NAME" icon="$ICON" icon.color="$COLOR" label="${NEW_VOLUME}%"
}

handle_click() {
    # Handle click events for mute/unmute
    osascript -e "set volume output muted not (output muted of (get volume settings))"
    update_volume
}

# Handle different events
if [ "$SENDER" = "mouse.scrolled" ]; then
    handle_scroll
elif [ "$SENDER" = "mouse.clicked" ]; then
    handle_click
elif [ "$SENDER" = "mouse.entered" ]; then
    sketchybar --set "$NAME" label.drawing=on
elif [ "$SENDER" = "mouse.exited" ]; then
    sketchybar --set "$NAME" label.drawing=off
elif [ "$SENDER" = "volume_change" ]; then
    update_volume
else
    # Initial load or other events
    update_volume
fi
