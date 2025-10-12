#!/bin/bash

# Upload throughput value (top) - width=0 to not take horizontal space
sketchybar --add item network.upload_value right \
           --set network.upload_value update_freq=2 \
                                      label="0Kbps" \
                                      label.font="$FONT:Regular:12.0" \
                                      label.width=70 \
                                      label.align=right \
                                      label.padding_left=0 \
                                      padding_right=15 \
                                      y_offset=6 \
                                      width=0 \
                                      icon.drawing=off \
                                      script="$PLUGIN_DIR/system_stats.sh"

# Download throughput value (bottom) - takes actual horizontal width
sketchybar --add item network.download_value right \
           --set network.download_value update_freq=2 \
                                        label="0Kpbs" \
                                        label.font="$FONT:Regular:12.0" \
                                        label.width=70 \
                                        label.align=right \
                                        label.padding_left=0 \
                                        padding_right=15 \
                                        y_offset=-6 \
                                        width=70 \
                                        icon.drawing=off \
                                        script="$PLUGIN_DIR/system_stats.sh"

# Upload arrow (top) - width=0 to not take horizontal space
sketchybar --add item network.upload_arrow right \
           --set network.upload_arrow icon="↑" \
                                      icon.font="$FONT:Bold:12.0" \
                                      icon.padding_right=5 \
                                      label.drawing=off \
                                      y_offset=6 \
                                      width=0

# Download arrow (bottom) - width=0 to not take horizontal space
sketchybar --add item network.download_arrow right \
           --set network.download_arrow icon="↓" \
                                        icon.font="$FONT:Bold:12.0" \
                                        icon.padding_right=5 \
                                        label.drawing=off \
                                        y_offset=-6 \
                                        width=0

# Network icon (left of arrows)
sketchybar --add item network.icon right \
           --set network.icon icon=" " \
                              icon.font="$FONT:Bold:14.0" \
                              label.drawing=off \
                              padding_left=15
