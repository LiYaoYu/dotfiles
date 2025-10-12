#!/usr/bin/env bash

apple_logo=(
    icon=$APPLE
    icon.color=$BLUE
    icon.font="$FONT:Bold:24.0"
    icon.y_offset=1
    script="$PLUGIN_DIR/apple.sh"
)

sketchybar --add item apple.logo left \
           --set apple.logo "${apple_logo[@]}" \
           --subscribe apple.logo mouse.clicked
