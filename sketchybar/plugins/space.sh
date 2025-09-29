#!/usr/bin/env bash

source "$CONFIG_DIR/colors.sh"

# Set font and font size if not already defined
FONT=${FONT:-"Hack Nerd Font"}
FONT_SIZE=${FONT_SIZE:-16}

# State file to track current configuration
STATE_FILE="/tmp/sketchybar_workspace_state"

# Function to get current monitor scenario
get_monitor_scenario() {
    local monitor_count=$(aerospace list-monitors | wc -l | tr -d ' ')
    local builtin_is_main=$(system_profiler SPDisplaysDataType | grep -B 10 "Main Display: Yes" | grep -q "Built-in" && echo "true" || echo "false")

    if [ "$monitor_count" = "1" ]; then
        if [ "$builtin_is_main" = "true" ]; then
            echo "builtin_only"
        else
            echo "external_only"
        fi
    else
        echo "dual_monitor"
    fi
}

# Function to get main monitor ID
get_main_monitor() {
    if system_profiler SPDisplaysDataType | grep -B 10 "Main Display: Yes" | grep -q "Built-in"; then
        aerospace list-monitors --format "%{monitor-id}:%{monitor-name}" | grep "Built-in" | cut -d':' -f1
    else
        aerospace list-monitors --format "%{monitor-id}" | head -n 1
    fi
}

# Function to get current state signature
get_current_state() {
    local scenario=$(get_monitor_scenario)
    local main_monitor=$(get_main_monitor)
    local workspaces=$(aerospace list-workspaces --monitor "$main_monitor" | tr '\n' ',' | sed 's/,$//')
    echo "${scenario}:${main_monitor}:${workspaces}"
}

# Function to check if rebuild is needed
needs_rebuild() {
    local current_state=$(get_current_state)
    local stored_state=""

    if [ -f "$STATE_FILE" ]; then
        stored_state=$(cat "$STATE_FILE")
    fi

    [ "$current_state" != "$stored_state" ]
}

# Function to rebuild workspace items for main monitor
rebuild_workspaces() {
    echo "Rebuilding workspaces..."

    # Remove all existing workspace items
    sketchybar --remove '/space\..*/' 2>/dev/null

    MAIN_MONITOR=$(get_main_monitor)
    CURRENT_WORKSPACE=$(aerospace list-workspaces --focused)

    space_config=(
        icon.font="$FONT:Bold:$FONT_SIZE.0"
        label.drawing=off
        script="$PLUGIN_DIR/space.sh"
    )

    # Create workspace items for ALL workspaces on main monitor
    for ws in $(aerospace list-workspaces --monitor "$MAIN_MONITOR"); do
        if [ "$CURRENT_WORKSPACE" = "$ws" ]; then
            SPACE_ICON_COLOR=$BLUE
        else
            SPACE_ICON_COLOR=$GREY
        fi

        sketchybar --add item space.$ws left \
                   --set space.$ws \
                         icon=● \
                         icon.color=$SPACE_ICON_COLOR \
                         "${space_config[@]}" \
                   --subscribe space.$ws aerospace_workspace_change
    done

    # Save current state
    get_current_state > "$STATE_FILE"

    # Update previous workspace state to current
    echo "$CURRENT_WORKSPACE" > "/tmp/sketchybar_previous_workspace"
}

# Function to update workspace highlighting
update_highlighting() {
    CURRENT_WORKSPACE=$(aerospace list-workspaces --focused)
    PREVIOUS_STATE_FILE="/tmp/sketchybar_previous_workspace"

    # Get the previous workspace from our state file
    PREVIOUS_WORKSPACE=""
    if [ -f "$PREVIOUS_STATE_FILE" ]; then
        PREVIOUS_WORKSPACE=$(cat "$PREVIOUS_STATE_FILE")
    fi

    # Only update if the workspace actually changed
    if [ "$CURRENT_WORKSPACE" != "$PREVIOUS_WORKSPACE" ]; then
        # Clear previous workspace highlighting
        if [ -n "$PREVIOUS_WORKSPACE" ]; then
            sketchybar --set space.$PREVIOUS_WORKSPACE icon.color=$GREY 2>/dev/null
        fi

        # Set current workspace highlighting
        if [ -n "$CURRENT_WORKSPACE" ]; then
            sketchybar --set space.$CURRENT_WORKSPACE icon.color=$BLUE 2>/dev/null
        fi

        # Save current workspace as previous for next time
        echo "$CURRENT_WORKSPACE" > "$PREVIOUS_STATE_FILE"
    fi
}

# Handle different event types
if [ "$SENDER" = "display_change" ]; then
    if needs_rebuild; then
        rebuild_workspaces
    fi
elif [ "$SENDER" = "aerospace_workspace_change" ]; then
    update_highlighting
else
    # Initial load - always rebuild on first run
    rebuild_workspaces
fi
