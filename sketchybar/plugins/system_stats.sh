#!/bin/bash

source "$CONFIG_DIR/colors.sh"

# Get CPU usage - using top -l 2 to get accurate reading (second sample is more stable)
# Parse user and sys percentages from "CPU usage" line
CPU_PERCENT=$(top -l 2 -n 0 | grep "CPU usage" | tail -1 | awk '{
    user = $3;
    sys = $5;
    gsub(/%/, "", user);
    gsub(/%/, "", sys);
    total = user + sys;
    printf "%.0f", total
}')

# Get Memory usage using vm_stat (matches Activity Monitor calculation)
# Memory Used = (active + wired + compressed) pages
MEMORY_USAGE=$(vm_stat | awk -v total_ram="$(sysctl -n hw.memsize)" '
    BEGIN { page_size = 4096 }
    /page size of ([0-9]+)/ { page_size = $8 }
    /Pages active/ { active = $3 + 0 }
    /Pages wired down/ { wired = $4 + 0 }
    /Pages occupied by compressor/ { compressed = $5 + 0 }
    END {
        used_bytes = (active + wired + compressed) * page_size
        percentage = (used_bytes / total_ram) * 100
        printf "%.0f", percentage
    }
')

# Get Disk usage
DISK_PERCENT=$(df -h / | awk 'NR==2 {print $5}' | sed 's/%//')

# Get Network throughput using netstat (matches Activity Monitor)
# Get the active network interface
INTERFACE=$(route -n get default 2>/dev/null | grep interface | awk '{print $2}')
# Fallback to en0 if no default route
INTERFACE=${INTERFACE:-en0}

CACHE_FILE="/tmp/sketchybar_network_${INTERFACE}.cache"
current_time=$(date +%s)

# Read cache ONCE at the start to avoid race conditions
if [ -f "$CACHE_FILE" ]; then
    cache_data=$(cat "$CACHE_FILE")
    cached_prev_rx=$(echo $cache_data | awk '{print $1}')
    cached_prev_tx=$(echo $cache_data | awk '{print $2}')
    cached_prev_time=$(echo $cache_data | awk '{print $3}')
    cached_calc_time=$(echo $cache_data | awk '{print $4}')
    cached_rx_bytes=$(echo $cache_data | awk '{print $5}')
    cached_tx_bytes=$(echo $cache_data | awk '{print $6}')
else
    cached_prev_rx=""
    cached_prev_tx=""
    cached_prev_time=""
    cached_calc_time=""
    cached_rx_bytes=""
    cached_tx_bytes=""
fi

# Reuse cached calculation if it's from the same second (handles race between upload/download items)
if [ -n "$cached_calc_time" ] && [ "$cached_calc_time" = "$current_time" ]; then
    # Use cached values from this second
    rx_bytes=$cached_rx_bytes
    tx_bytes=$cached_tx_bytes
else
    # Need to calculate new values
    # Get current bytes from Link layer entry only (most reliable)
    current_stats=$(netstat -ibn | awk '$1 == "'"$INTERFACE"'" && $3 ~ /Link/ {print $7, $10; exit}')
    current_rx=$(echo $current_stats | awk '{print $1}')
    current_tx=$(echo $current_stats | awk '{print $2}')

    # Validate that we got valid numbers
    if [ -n "$current_rx" ] && [ -n "$current_tx" ] && [[ "$current_rx" =~ ^[0-9]+$ ]] && [[ "$current_tx" =~ ^[0-9]+$ ]]; then
        # Use the cached values we read at the start (NOT re-reading the file)
        if [ -n "$cached_prev_rx" ] && [ -n "$cached_prev_tx" ] && [ -n "$cached_prev_time" ] && \
           [[ "$cached_prev_rx" =~ ^[0-9]+$ ]] && [[ "$cached_prev_tx" =~ ^[0-9]+$ ]] && [[ "$cached_prev_time" =~ ^[0-9]+$ ]]; then
            # Calculate bytes per second
            time_diff=$((current_time - cached_prev_time))
            if [ $time_diff -gt 0 ] && [ $current_rx -ge $cached_prev_rx ] && [ $current_tx -ge $cached_prev_tx ]; then
                # Normal case: counters increased
                rx_bytes=$(( (current_rx - cached_prev_rx) / time_diff ))
                tx_bytes=$(( (current_tx - cached_prev_tx) / time_diff ))
            else
                # Counter reset or no time passed - keep previous good values if available
                rx_bytes=${cached_rx_bytes:-0}
                tx_bytes=${cached_tx_bytes:-0}
            fi
        else
            # First run or invalid cache - initialize
            rx_bytes=0
            tx_bytes=0
        fi

        # Save new values atomically using temp file + rename
        TMP_FILE="${CACHE_FILE}.$$"
        echo "$current_rx $current_tx $current_time $current_time $rx_bytes $tx_bytes" > "$TMP_FILE"
        mv "$TMP_FILE" "$CACHE_FILE"
    else
        # Invalid current data - use old cached values if available
        rx_bytes=${cached_rx_bytes:-0}
        tx_bytes=${cached_tx_bytes:-0}
    fi
fi

# Convert to bits per second (multiply by 8) for network speed
rx_bits=$((rx_bytes * 8))
tx_bits=$((tx_bytes * 8))

# Format download speed with appropriate unit
if [ $rx_bits -gt 1000000 ]; then
    DOWNLOAD_SPEED=$(echo "scale=0; $rx_bits / 1000000" | bc)
    DOWNLOAD_UNIT="Mbps"
elif [ $rx_bits -gt 1000 ]; then
    DOWNLOAD_SPEED=$(echo "scale=0; $rx_bits / 1000" | bc)
    DOWNLOAD_UNIT="Kbps"
else
    DOWNLOAD_SPEED=$rx_bits
    DOWNLOAD_UNIT="bps"
fi

# Format upload speed with appropriate unit
if [ $tx_bits -gt 1000000 ]; then
    UPLOAD_SPEED=$(echo "scale=0; $tx_bits / 1000000" | bc)
    UPLOAD_UNIT="Mbps"
elif [ $tx_bits -gt 1000 ]; then
    UPLOAD_SPEED=$(echo "scale=0; $tx_bits / 1000" | bc)
    UPLOAD_UNIT="Kbps"
else
    UPLOAD_SPEED=$tx_bits
    UPLOAD_UNIT="bps"
fi

# Update items based on sender
case "$NAME" in
    "cpu.percent")
        sketchybar --set cpu.percent label="${CPU_PERCENT}%"
        ;;
    "memory.percent")
        sketchybar --set memory.percent label="${MEMORY_USAGE}%"
        ;;
    "disk.percent")
        sketchybar --set disk.percent label="${DISK_PERCENT}%"
        ;;
    "network.upload_value")
        sketchybar --set network.upload_value label="${UPLOAD_SPEED}${UPLOAD_UNIT}"
        ;;
    "network.download_value")
        sketchybar --set network.download_value label="${DOWNLOAD_SPEED}${DOWNLOAD_UNIT}"
        ;;
esac
