#!/bin/bash

source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/icons.sh"

FONT="Hack Nerd Font"
FONT_SIZE=16
CACHE_FILE="/tmp/sketchybar_bluetooth_cache"
CACHE_MAX_AGE=30  # Cache for 30 seconds

get_cached_device_batteries() {
    # Check if cache exists and is recent
    if [[ -f "$CACHE_FILE" ]]; then
        local cache_age=$(($(date +%s) - $(stat -f %m "$CACHE_FILE" 2>/dev/null || echo 0)))
        if [[ $cache_age -lt $CACHE_MAX_AGE ]]; then
            cat "$CACHE_FILE"
            return 0
        fi
    fi
    return 1
}

update_battery_cache() {
    # Get fresh battery data and cache it
    "/Users/yaoyu/Workspace/dotfiles/sketchybar/bluetooth_battery" 2>/dev/null > "$CACHE_FILE"
}

get_all_device_batteries() {
    # Try to get from cache first
    if get_cached_device_batteries; then
        return 0
    fi

    # Cache miss or expired, update cache and return fresh data
    update_battery_cache
    cat "$CACHE_FILE" 2>/dev/null
}


update_bluetooth() {
    # Check if Bluetooth is powered on
    BT_POWER=$(system_profiler SPBluetoothDataType | grep "State: On" | wc -l | tr -d ' ')

    # Get connected device names - handle the actual format from system_profiler
    CONNECTED_DEVICES=$(system_profiler SPBluetoothDataType | sed -n '/Connected:/,/Not Connected:/p' | grep ':$' | grep -v 'Connected:' | grep -v 'Not Connected:' | sed 's/^[[:space:]]*//' | sed 's/:$//' | head -5)
    BT_CONNECTED=$(echo "$CONNECTED_DEVICES" | grep -c .)

    if [[ $BT_POWER -gt 0 ]]; then
        if [[ $BT_CONNECTED -gt 0 ]]; then
            # Bluetooth on and connected
            BT_ICON="$BLUETOOTH_CONNECTED"
            BT_COLOR=$GREEN
            BT_STATUS="Connected ($BT_CONNECTED device$([ $BT_CONNECTED -gt 1 ] && echo 's'))"

            # Get device with minimum battery percentage (only currently connected devices with battery info)
            DEVICES_WITH_BATTERY=$(get_all_device_batteries)

            if [[ -n "$DEVICES_WITH_BATTERY" ]]; then
                # Find device with minimum battery from currently connected devices that have battery info
                min_battery=101
                min_device=""

                # Check each connected device to see if it has battery info
                while IFS= read -r connected_device; do
                    if [[ -n "$connected_device" ]]; then
                        # Look for this connected device in the battery data
                        battery_info=$(echo "$DEVICES_WITH_BATTERY" | grep "^$connected_device:")

                        if [[ -n "$battery_info" ]]; then
                            # This connected device has battery info
                            battery=$(echo "$battery_info" | cut -d':' -f2 | sed 's/%//')

                            if [[ -n "$battery" && "$battery" -lt "$min_battery" ]]; then
                                min_battery="$battery"
                                min_device="$connected_device"
                            fi
                        fi
                    fi
                done <<< "$CONNECTED_DEVICES"

                # Show minimum battery device name if found, otherwise fallback
                if [[ -n "$min_device" && "$min_battery" -lt 101 ]]; then
                    BT_LABEL="$min_device"
                else
                    # No connected devices with battery info, fallback to original logic
                    if [[ $BT_CONNECTED -eq 1 ]]; then
                        DEVICE_NAME=$(echo "$CONNECTED_DEVICES" | head -1)
                        BT_LABEL="$DEVICE_NAME"
                    else
                        BT_LABEL="${BT_CONNECTED}"
                    fi
                fi
            else
                # No battery info available, use original logic
                if [[ $BT_CONNECTED -eq 1 ]]; then
                    DEVICE_NAME=$(echo "$CONNECTED_DEVICES" | head -1)
                    BT_LABEL="$DEVICE_NAME"
                else
                    BT_LABEL="${BT_CONNECTED}"
                fi
            fi
        else
            # Bluetooth on but not connected
            BT_ICON="$BLUETOOTH_ON"
            BT_COLOR=$BLUE
            BT_STATUS="On • No devices connected"
            BT_LABEL=""
        fi
    else
        # Bluetooth off
        BT_ICON="$BLUETOOTH_OFF"
        BT_COLOR=$GREY
        BT_STATUS="Bluetooth is off"
        BT_LABEL=""
    fi

    sketchybar --set $NAME icon="$BT_ICON" \
                           label="$BT_LABEL" \
                           icon.color="$BT_COLOR"
}

# Handle mouse events for bluetooth popup
if [ "$SENDER" = "mouse.entered" ]; then
    # Clear any existing bluetooth device items
    sketchybar --remove '/bluetooth\.device\..*/' 2>/dev/null || true

    # Get all connected devices from system_profiler
    CONNECTED_DEVICES=$(system_profiler SPBluetoothDataType | sed -n '/Connected:/,/Not Connected:/p' | grep ':$' | grep -v 'Connected:' | grep -v 'Not Connected:' | sed 's/^[[:space:]]*//' | sed 's/:$//')

    if [[ -n "$CONNECTED_DEVICES" ]]; then
        # Get battery information
        DEVICES_WITH_BATTERY=$(get_all_device_batteries)

        # Create arrays to store devices with and without battery info
        declare -a devices_with_battery=()
        declare -a devices_without_battery=()

        # Process all connected devices
        while IFS= read -r connected_device; do
            if [[ -n "$connected_device" ]]; then
                # Check if this device has battery info
                battery_info=$(echo "$DEVICES_WITH_BATTERY" | grep "^$connected_device:")

                if [[ -n "$battery_info" ]]; then
                    # Device has battery info
                    battery=$(echo "$battery_info" | cut -d':' -f2 | sed 's/%//')
                    devices_with_battery+=("$battery:$connected_device")
                else
                    # Device without battery info
                    devices_without_battery+=("$connected_device")
                fi
            fi
        done <<< "$CONNECTED_DEVICES"

        # Sort devices with battery by percentage (lowest first)
        if [[ ${#devices_with_battery[@]} -gt 0 ]]; then
            IFS=$'\n' devices_with_battery=($(sort -n <<< "${devices_with_battery[*]}"))
        fi

        device_count=0

        # Add devices with battery info (sorted by battery level)
        for device_entry in "${devices_with_battery[@]}"; do
            battery_num=$(echo "$device_entry" | cut -d':' -f1)
            device_name=$(echo "$device_entry" | cut -d':' -f2-)

            battery_icon=""
            if [[ $battery_num -gt 75 ]]; then
                battery_icon="󰁹"  # battery full
            elif [[ $battery_num -gt 50 ]]; then
                battery_icon="󰂀"  # battery 75%
            elif [[ $battery_num -gt 25 ]]; then
                battery_icon="󰁾"  # battery 50%
            else
                battery_icon="󰁻"  # battery low
            fi

            device_label="$battery_icon ${battery_num}% $device_name"

            # Create popup item
            item_name=$(printf "bluetooth.device.%02d" "$device_count")
            sketchybar --add item "$item_name" popup.bluetooth \
                       --set "$item_name" \
                             label="$device_label" \
                             label.font="$FONT:Bold:$FONT_SIZE.0" \
                             label.max_chars=25 \
                             scroll_texts=true \
                             background.corner_radius=6 \
                             background.padding_left=8 \
                             background.padding_right=8

            ((device_count++))
        done

        # Add devices without battery info (with indicator)
        for device_name in "${devices_without_battery[@]}"; do
            device_label="󰂑 ??% $device_name"  # 󰂑 is a generic device icon with ??% to match battery format

            # Create popup item
            item_name=$(printf "bluetooth.device.%02d" "$device_count")
            sketchybar --add item "$item_name" popup.bluetooth \
                       --set "$item_name" \
                             label="$device_label" \
                             label.font="$FONT:Bold:$FONT_SIZE.0" \
                             label.max_chars=25 \
                             scroll_texts=true \
                             background.corner_radius=6 \
                             background.padding_left=8 \
                             background.padding_right=8

            ((device_count++))
        done
    else
        # Show no devices message
        sketchybar --add item bluetooth.device.none popup.bluetooth \
                   --set bluetooth.device.none \
                         label="No connected devices" \
                         label.font="$FONT:Regular:$FONT_SIZE.0" \
                         label.color=$GREY \
                         background.corner_radius=6 \
                         background.padding_left=8 \
                         background.padding_right=8
    fi

    sketchybar --set bluetooth popup.drawing=on

elif [ "$SENDER" = "mouse.exited" ]; then
    # Hide popup with delay, but check if mouse re-entered
    (
        sleep 0.1
        # Only hide if popup is still showing (mouse hasn't re-entered)
        current_state=$(sketchybar --query bluetooth | jq -r '.popup.drawing')
        if [ "$current_state" = "on" ]; then
            sketchybar --set bluetooth popup.drawing=off
        fi
    ) &

else
    # Regular update
    update_bluetooth

    # Periodically update battery cache in background to keep it fresh
    # Only update if cache is getting old (within 5 seconds of expiry)
    if [[ -f "$CACHE_FILE" ]]; then
        local cache_age=$(($(date +%s) - $(stat -f %m "$CACHE_FILE" 2>/dev/null || echo 0)))
        if [[ $cache_age -gt $((CACHE_MAX_AGE - 5)) ]]; then
            # Update cache in background to avoid blocking the UI
            (update_battery_cache) &
        fi
    else
        # No cache exists, create initial cache in background
        (update_battery_cache) &
    fi
fi
