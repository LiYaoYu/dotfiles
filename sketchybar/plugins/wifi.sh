#!/bin/bash

source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/icons.sh"

update_wifi() {
    WIFI_INTERFACE=$(networksetup -listallhardwareports | awk '/Wi-Fi/{getline; print $2}')

    # Check if WiFi is powered on
    WIFI_POWER=$(networksetup -getairportpower $WIFI_INTERFACE | grep -o "On\|Off")

    if [[ "$WIFI_POWER" == "On" ]]; then
        # WiFi is on, check connection status
        # Use ipconfig method which works on macOS Tahoe (26+) where other methods return <redacted>
        WIFI_SSID=$(ipconfig getsummary $WIFI_INTERFACE | awk -F ' SSID : ' '/ SSID : / {print $2}')

        # Check if we have an IP address on the wifi interface (means actually connected)
        HAS_IP=$(ifconfig $WIFI_INTERFACE | grep "inet " | wc -l | tr -d ' ')

        if [[ -n $WIFI_SSID && $HAS_IP -gt 0 ]]; then
            # Connected to a network
            WIFI_ICON="$WIFI_CONNECTED"
            WIFI_COLOR=$BLUE
            SSID_DISPLAY="$WIFI_SSID"
            STATUS_DISPLAY="Connected • Active"
            # Show full SSID
            WIFI_LABEL="$WIFI_SSID"
        else
            # WiFi on but not connected
            WIFI_ICON="$WIFI_DISCONNECTED"
            WIFI_COLOR=$YELLOW
            SSID_DISPLAY="No Network"
            STATUS_DISPLAY="WiFi on but not connected"
            WIFI_LABEL="No Network"
        fi
    else
        # WiFi is off
        WIFI_ICON="$WIFI_DISCONNECTED"
        WIFI_COLOR=$GREY
        SSID_DISPLAY="WiFi Off"
        STATUS_DISPLAY="WiFi is turned off"
        WIFI_LABEL="Off"
    fi

    sketchybar --set $NAME icon="$WIFI_ICON" \
                           icon.color="$WIFI_COLOR" \
                           label="$WIFI_LABEL"
}

# Handle different events
if [ "$SENDER" = "mouse.entered" ]; then
    sketchybar --set "$NAME" label.drawing=on
elif [ "$SENDER" = "mouse.exited" ]; then
    sketchybar --set "$NAME" label.drawing=off
else
    update_wifi
fi