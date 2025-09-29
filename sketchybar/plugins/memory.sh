#!/bin/bash

MEMORY_USAGE=$(top -l 1 | grep PhysMem | awk '{
    used = $2; total = $4;
    gsub(/M/, "", used); gsub(/M/, "", total);
    printf "%.1f%%", (used/total)*100
}')

sketchybar --set $NAME label="${MEMORY_USAGE}"