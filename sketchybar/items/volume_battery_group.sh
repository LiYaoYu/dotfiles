#!/bin/bash

source "$CONFIG_DIR/colors.sh"

# Create volume_battery_wifi group with shared background
sketchybar --add bracket volume_battery_group wifi volume battery \
           --set volume_battery_group background.color=$BACKGROUND_1 \
                              background.corner_radius=16 \
                              background.height=32 \
                              background.border_width=2 \
                              background.border_color=$WHITE \
                              background.padding_left=14 \
                              background.padding_right=6 \
                              padding_left=15 \
                              padding_right=15

# Update individual items to match workspace group spacing
# First item (wifi) gets extra left padding
sketchybar --set wifi background.drawing=off \
                       icon.padding_left=11 \
                       icon.padding_right=11 \
                       padding_left=8 \
                       padding_right=0

# Middle item (volume)
sketchybar --set volume background.drawing=off \
                        icon.padding_left=11 \
                        icon.padding_right=11 \
                        padding_left=0 \
                        padding_right=0

# Last item (battery) gets extra right padding
sketchybar --set battery background.drawing=off \
                         icon.padding_left=11 \
                         icon.padding_right=11 \
                         padding_left=0 \
                         padding_right=8
