#!/bin/bash

source "$CONFIG_DIR/colors.sh"

# Create datetime group without background for date and time stacked vertically
sketchybar --add bracket datetime_group time date \
           --set datetime_group background.drawing=off \
                              padding_left=50 \
                              padding_right=15

# No additional settings needed here as width is set in datetime.sh
sketchybar --set time background.drawing=off
sketchybar --set date background.drawing=off
