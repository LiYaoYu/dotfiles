#!/bin/bash

COUNT=$(brew outdated | wc -l | tr -d ' ')

if [ "$COUNT" -gt 0 ]; then
  sketchybar --set $NAME drawing=on icon.color=0xffed8796 label="$COUNT"
else
  sketchybar --set $NAME drawing=off
fi