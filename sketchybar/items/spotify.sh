#!/bin/bash

sketchybar --add item spotify e \
           --set spotify update_freq=1 \
                         icon=􀑪 \
                         icon.color=$GREEN \
                         script="$PLUGIN_DIR/spotify.sh" \
                         click_script="osascript -e 'tell application \"Spotify\" to playpause'"