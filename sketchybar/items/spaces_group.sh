#!/bin/bash

source "$CONFIG_DIR/colors.sh"

# Remove old spaces_group if exists
sketchybar --remove spaces_group 2>/dev/null

# Get all workspace items - hardcode for reliability
WORKSPACE_ITEMS="space.1 space.2 space.3 space.4 space.5"

# Create spaces group with shared background
sketchybar --add bracket spaces_group $WORKSPACE_ITEMS \
           --set spaces_group background.color=$BACKGROUND_1 \
                              background.corner_radius=16 \
                              background.height=32 \
                              background.border_width=2 \
                              background.border_color=$WHITE \
                              background.padding_left=14 \
                              background.padding_right=6 \
                              padding_right=15

# Update individual workspace items - set equal width and center icons
# First workspace gets extra left padding
sketchybar --set space.1 background.drawing=off \
                   icon.padding_left=11 \
                   icon.padding_right=11 \
                   icon.y_offset=1 \
                   padding_left=8 \
                   padding_right=0 2>/dev/null

# Middle workspaces
for i in 2 3 4; do
    sketchybar --set space.$i background.drawing=off \
                       icon.padding_left=11 \
                       icon.padding_right=11 \
                       icon.y_offset=1 \
                       padding_left=0 \
                       padding_right=0 2>/dev/null
done

# Last workspace gets extra right padding
sketchybar --set space.5 background.drawing=off \
                   icon.padding_left=11 \
                   icon.padding_right=11 \
                   icon.y_offset=1 \
                   padding_left=0 \
                   padding_right=2 2>/dev/null
