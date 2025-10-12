#!/bin/bash

# Disk percentage (bottommost level) - takes actual horizontal width
sketchybar --add item disk.percent right \
           --set disk.percent update_freq=30 \
                              label="0%" \
                              label.font="$FONT:Regular:9.0" \
                              label.width=30 \
                              label.align=right \
                              y_offset=-10 \
                              width=30 \
                              icon.drawing=off \
                              script="$PLUGIN_DIR/system_stats.sh"
