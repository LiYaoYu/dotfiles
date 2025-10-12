#!/bin/bash

# CPU label (top level) - width=0 to not take horizontal space
sketchybar --add item system.cpu_label right \
           --set system.cpu_label icon="CPU" \
                                  icon.font="$FONT:Bold:12.0" \
                                  icon.width=40 \
                                  icon.align=left \
                                  icon.padding_right=0 \
                                  padding_right=0 \
                                  label.drawing=off \
                                  y_offset=6 \
                                  width=0

# MEM label (bottom level) - takes actual horizontal width
sketchybar --add item system.mem_label right \
           --set system.mem_label icon="MEM" \
                                  icon.font="$FONT:Bold:12.0" \
                                  icon.width=40 \
                                  icon.align=left \
                                  icon.padding_right=0 \
                                  padding_right=0 \
                                  label.drawing=off \
                                  y_offset=-6 \
                                  width=40
