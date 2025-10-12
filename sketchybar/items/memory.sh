#!/bin/bash

# Memory percentage (bottom level) - takes actual horizontal width
sketchybar --add item memory.percent right \
           --set memory.percent update_freq=2 \
                                label="0%" \
                                label.font="$FONT:Regular:12.0" \
                                label.width=40 \
                                label.align=right \
                                label.padding_left=0 \
                                padding_left=0 \
                                y_offset=-6 \
                                width=40 \
                                icon.drawing=off \
                                script="$PLUGIN_DIR/system_stats.sh"
