#!/bin/bash

source "$CONFIG_DIR/colors.sh"

# Create calendar group with shared background  
# sketchybar --add bracket calendar_group calendar \
#            --set calendar_group background.color=$BACKGROUND_1 \
#                                 background.corner_radius=8 \
#                                 background.height=40 \
#                                 background.border_width=0 \
#                                 background.padding_right=20

# Update calendar item styling to fit in group
sketchybar --set calendar background.drawing=off \
                          icon.padding_left=8 \
                          icon.padding_right=3 \
                          label.padding_left=0 \
                          label.padding_right=8
