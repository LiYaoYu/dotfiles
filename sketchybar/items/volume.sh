#!/bin/bash

source "$CONFIG_DIR/colors.sh"

volume_icon=(
    script="$PLUGIN_DIR/volume.sh"
    label.width=45
    label.drawing=off
)

sketchybar --add item volume right \
           --set volume "${volume_icon[@]}" \
           --subscribe volume volume_change mouse.scrolled mouse.clicked mouse.entered mouse.exited
