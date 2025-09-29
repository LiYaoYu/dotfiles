#!/bin/bash

sketchybar --add item github.bell right \
           --set github.bell update_freq=180 \
                             icon=$BELL \
                             icon.color=$RED \
                             script="$PLUGIN_DIR/github.sh" \
                             click_script="sketchybar --set \$NAME popup.drawing=toggle"