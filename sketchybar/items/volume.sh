#!/bin/bash

source "$CONFIG_DIR/colors.sh"

volume_icon=(
    script="$PLUGIN_DIR/volume.sh"
    label.width=45
)

sketchybar --add item volume right \
           --set volume script="$PLUGIN_DIR/volume.sh" \
           --subscribe volume volume_change mouse.scrolled mouse.clicked
