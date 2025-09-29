#!/bin/bash

RUNNING=$(osascript -e 'application "Spotify" is running')

if [ $RUNNING = "false" ]; then
  sketchybar --set $NAME drawing=off
  exit 0
fi

TRACK=$(osascript -e 'tell application "Spotify" to name of current track as string')
ARTIST=$(osascript -e 'tell application "Spotify" to artist of current track as string')
PLAYER_STATE=$(osascript -e 'tell application "Spotify" to player state as string')

if [ "$PLAYER_STATE" = "playing" ]; then
  ICON="􀊄"
else
  ICON="􀊂"
fi

if [ ${#TRACK} -gt 20 ]; then
  TRACK=$(echo "$TRACK" | cut -c 1-20)
  TRACK="${TRACK}..."
fi

sketchybar --set $NAME drawing=on \
                    icon="$ICON" \
                    label="$TRACK - $ARTIST"