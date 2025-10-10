#!/usr/bin/env bash

control_center=(
    icon=$CONTROL_CENTER
    icon.color=$BLUE
    script="$PLUGIN_DIR/control_center.sh"
)

sketchybar --add item control_center right \
           --set control_center "${control_center[@]}" \
           --subscribe control_center mouse.clicked
