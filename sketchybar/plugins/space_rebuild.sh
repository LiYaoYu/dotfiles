#!/usr/bin/env bash

source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/icons.sh"

STATE_FILE="/tmp/sketchybar_workspace_state"
BUILTIN_IS_MAIN=$(system_profiler SPDisplaysDataType | grep -B 10 "Main Display: Yes" | grep -q "Built-in" && echo "true" || echo "false")

get_monitor_scenario() {
    local monitor_count=$(aerospace list-monitors | wc -l | tr -d ' ')

    if [ "$monitor_count" = "1" ]; then
        if [ "$BUILTIN_IS_MAIN" = "true" ]; then
            echo "builtin_only"
        else
            echo "external_only"
        fi
    else
        echo "dual_monitor"
    fi
}

get_main_monitor_id() {
    if [ "$BUILTIN_IS_MAIN" = "true" ]; then
        aerospace list-monitors --format "%{monitor-id}:%{monitor-name}" | grep "Built-in" | cut -d':' -f1
    else
        aerospace list-monitors --format "%{monitor-id}" | head -n 1
    fi
}

get_current_state() {
    local scenario=$(get_monitor_scenario)
    local main_monitor=$(get_main_monitor_id)
    local workspaces=$(aerospace list-workspaces --monitor "$main_monitor" | tr '\n' ',' | sed 's/,$//')
    echo "${scenario}:${main_monitor}:${workspaces}"
}

is_state_changed() {
    local current_state=$(get_current_state)
    local stored_state=""

    if [ -f "$STATE_FILE" ]; then
        stored_state=$(cat "$STATE_FILE")
    fi

    [ "$current_state" != "$stored_state" ]
}

rebuild_workspaces() {
    sketchybar --remove '/space\..*/' 2>/dev/null

    MAIN_MONITOR=$(get_main_monitor_id)
    CURRENT_WORKSPACE=$(aerospace list-workspaces --focused)

    space_config=(
        label.drawing=on
        script="$PLUGIN_DIR/space_highlight.sh"
    )

    # Create workspace items for ALL workspaces on main monitor
    local all_workspaces=($(aerospace list-workspaces --monitor "$MAIN_MONITOR"))
    local count=${#all_workspaces[@]}

    for i in "${!all_workspaces[@]}"; do
        ws="${all_workspaces[$i]}"

        if [ "$CURRENT_WORKSPACE" = "$ws" ]; then
            SPACE_ICON_COLOR=$BLUE
        else
            SPACE_ICON_COLOR=$GREY
        fi

        # Set padding based on position
        if [ $i -eq 0 ]; then
            # First workspace - extra left padding
            LEFT_PAD=8
            RIGHT_PAD=0
        elif [ $i -eq $((count-1)) ]; then
            # Last workspace - extra right padding
            LEFT_PAD=0
            RIGHT_PAD=2
        else
            # Middle workspaces
            LEFT_PAD=0
            RIGHT_PAD=0
        fi

        sketchybar --add item space.$ws left \
                   --set space.$ws \
                         icon=$SPACE \
                         icon.color=$SPACE_ICON_COLOR \
                         icon.padding_left=11 \
                         icon.padding_right=11 \
                         icon.y_offset=1 \
                         padding_left=$LEFT_PAD \
                         padding_right=$RIGHT_PAD \
                         background.drawing=off \
                         click_script="aerospace workspace $ws" \
                         "${space_config[@]}" \
                   --move space.$ws before chevron 2>/dev/null
    done

    get_current_state > "$STATE_FILE"

    # Update previous workspace state to current for spaces_highlight
    echo "$CURRENT_WORKSPACE" > "/tmp/sketchybar_previous_workspace"

    # Rebuild the spaces group bracket
    source "$CONFIG_DIR/items/spaces_group.sh"
}

if is_state_changed; then
    rebuild_workspaces
fi
