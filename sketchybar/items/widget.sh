#!/usr/bin/env bash

widget=(
    icon=$WIDGET
    icon.color=$BLUE
    script="$PLUGIN_DIR/widget.sh"
)

sketchybar --add item widget right \
           --set widget "${widget[@]}" \
           --subscribe widget mouse.clicked
