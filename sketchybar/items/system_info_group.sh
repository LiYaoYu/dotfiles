#!/bin/bash

source "$CONFIG_DIR/colors.sh"

# Create system_info group with shared background for 5 items
sketchybar --add bracket system_info_group wifi bluetooth cpu memory disk \
           --set system_info_group background.color=$BACKGROUND_1 \
                              background.corner_radius=16 \
                              background.height=32 \
                              background.border_width=2 \
                              background.border_color=$WHITE \
                              background.padding_left=6 \
                              background.padding_right=6 \
                              padding_left=15 \
                              padding_right=15

# Update individual items to remove their backgrounds and balance spacing
# First item (wifi) gets extra left padding
sketchybar --set wifi background.drawing=off \
                      icon.padding_left=0 \
                      icon.padding_right=0 \
                      padding_left=8 \
                      padding_right=6

# Middle items
sketchybar --set bluetooth background.drawing=off \
                           icon.padding_left=0 \
                           icon.padding_right=0 \
                           padding_left=6 \
                           padding_right=6

sketchybar --set cpu background.drawing=off \
                     icon.padding_left=0 \
                     icon.padding_right=0 \
                     padding_left=6 \
                     padding_right=6

sketchybar --set memory background.drawing=off \
                        icon.padding_left=0 \
                        icon.padding_right=0 \
                        padding_left=6 \
                        padding_right=6

# Last item (disk) gets extra right padding
sketchybar --set disk background.drawing=off \
                      icon.padding_left=0 \
                      icon.padding_right=0 \
                      padding_left=6 \
                      padding_right=4
