#!/usr/bin/env bash

# Initial trigger to build workspaces
source "$PLUGIN_DIR/space_rebuild.sh"
rebuild_workspaces

sketchybar --add event aerospace_workspace_change

# Item for handling display changes (rebuilding workspace list)
sketchybar \
    --add item spaces_display left \
    --set spaces_display drawing=off script="$PLUGIN_DIR/space_rebuild.sh" \
    --subscribe spaces_display display_change

# Item for handling workspace changes (updating highlighting)
sketchybar \
    --add item spaces_highlight left \
    --set spaces_highlight drawing=off script="$PLUGIN_DIR/space_highlight.sh" \
    --subscribe spaces_highlight aerospace_workspace_change
