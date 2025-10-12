#!/bin/bash

# CPU percentage (top level) - width=0 to not take horizontal space
sketchybar --add item cpu.percent right \
           --set cpu.percent update_freq=2 \
                             label="0%" \
                             label.font="$FONT:Regular:12.0" \
                             label.width=40 \
                             label.align=right \
                             label.padding_left=0 \
                             padding_left=0 \
                             y_offset=6 \
                             width=0 \
                             icon.drawing=off \
                             script="$PLUGIN_DIR/system_stats.sh"