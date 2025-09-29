#!/bin/bash

# Note: This requires a GitHub token to be set in ~/.github_token
# echo "your_token_here" > ~/.github_token

if [ ! -f ~/.github_token ]; then
  sketchybar --set $NAME drawing=off
  exit 0
fi

TOKEN=$(cat ~/.github_token)
NOTIFICATIONS=$(curl -s -H "Authorization: token $TOKEN" https://api.github.com/notifications | jq '. | length')

if [ "$NOTIFICATIONS" -gt 0 ]; then
  sketchybar --set $NAME drawing=on icon=$BELL_DOT label="$NOTIFICATIONS"
else
  sketchybar --set $NAME drawing=on icon=$BELL label=""
fi