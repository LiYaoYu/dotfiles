#!/bin/bash

source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/icons.sh"

update_wifi() {
    WIFI_INTERFACE=$(networksetup -listallhardwareports | awk '/Wi-Fi/{getline; print $2}')
    
    # Use system_profiler to get current network - more reliable
    WIFI_SSID=$(system_profiler SPAirPortDataType | awk '/Current Network Information:/{getline; if($0 ~ /:$/) {gsub(/:$/, ""); gsub(/^[[:space:]]*/, ""); print; exit}}')
    
    # Check if we have an IP address on the wifi interface (means actually connected)
    HAS_IP=$(ifconfig $WIFI_INTERFACE | grep "inet " | wc -l | tr -d ' ')
    
    if [[ -n $WIFI_SSID && $WIFI_SSID != "Current Network Information" && $HAS_IP -gt 0 ]]; then
        # Connected to a network
        WIFI_ICON="$WIFI_CONNECTED"
        WIFI_COLOR=$GREEN
        SSID_DISPLAY="$WIFI_SSID"
        STATUS_DISPLAY="Connected • Active"
        # Show SSID truncated to fit in bar
        if [[ ${#WIFI_SSID} -gt 8 ]]; then
            WIFI_LABEL="${WIFI_SSID:0:8}..."
        else
            WIFI_LABEL="$WIFI_SSID"
        fi
    else
        # Not connected to any network
        WIFI_ICON="$WIFI_DISCONNECTED"
        WIFI_COLOR=$RED
        SSID_DISPLAY="No Network"
        STATUS_DISPLAY="WiFi not connected to any network"
        WIFI_LABEL="No Network"
    fi
    
    sketchybar --set $NAME icon="$WIFI_ICON" \
                           label="$WIFI_LABEL"
}

update_wifi