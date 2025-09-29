#!/bin/bash

sketchybar --add item brew right \
           --set brew update_freq=120 \
                      icon=􀐛 \
                      icon.color=$ORANGE \
                      script="$PLUGIN_DIR/brew.sh" \
                      click_script="sketchybar --set \$NAME popup.drawing=toggle"