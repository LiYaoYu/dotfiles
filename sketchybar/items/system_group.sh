#!/bin/bash

source "$CONFIG_DIR/colors.sh"

# Create system group with shared background - allow dynamic width
sketchybar --add bracket system_group battery volume wifi bluetooth \
           --set system_group background.color=$BACKGROUND_1 \
                              background.corner_radius=8 \
                              background.height=40 \
                              background.border_width=2 \
                              background.border_color=$WHITE

# Update individual items to show icons and labels with more space
sketchybar --set battery background.drawing=off \
                         icon.padding_left=8 \
                         icon.padding_right=3 \
                         label.padding_left=0 \
                         label.padding_right=8 \
                         label.max_chars=6

sketchybar --set volume background.drawing=off \
                        icon.padding_left=6 \
                        icon.padding_right=3 \
                        label.padding_left=0 \
                        label.padding_right=6 \
                        label.max_chars=6

sketchybar --set wifi background.drawing=off \
                      icon.padding_left=6 \
                      icon.padding_right=3 \
                      label.padding_left=0 \
                      label.padding_right=6 \
                      label.max_chars=8

sketchybar --set bluetooth background.drawing=off \
                           icon.padding_left=6 \
                           icon.padding_right=3 \
                           label.padding_left=0 \
                           label.padding_right=8 \
                           label.max_chars=8
