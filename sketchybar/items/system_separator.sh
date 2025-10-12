#!/bin/bash

# Separator between CPU/MEM and NET
sketchybar --add item system.separator right \
           --set system.separator icon="|" \
                                  icon.font="$FONT:Bold:20.0" \
                                  icon.color=0xff555555 \
                                  label.drawing=off \
                                  padding_left=8 \
                                  padding_right=8
