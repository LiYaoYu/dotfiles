#!/bin/sh

# Source the icon mapping function
source "$HOME/.config/sketchybar/helpers/icon_map.sh"

# Some events send additional information specific to the event in the $INFO
# variable. E.g. the front_app_switched event sends the name of the newly
# focused application in the $INFO variable:
# https://felixkratz.github.io/SketchyBar/config/events#events-and-scripting

if [ "$SENDER" = "front_app_switched" ]; then
    # Get the app icon from the icon map
    __icon_map "$INFO"

    sketchybar --set "$NAME" \
        icon="$icon_result" \
        label="$INFO"
fi
