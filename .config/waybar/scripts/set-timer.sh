#!/usr/bin/env bash

# Function to format seconds 
format_duration() {
    local total_seconds=$1
    local hours=$((total_seconds / 3600))
    local minutes=$(((total_seconds % 3600) / 60))
    local seconds=$((total_seconds % 60))
    
    local formatted=""
    if [ $hours -gt 0 ]; then
        formatted="${hours}h"
    fi
    if [ $minutes -gt 0 ]; then
        if [ -n "$formatted" ]; then
            formatted="$formatted ${minutes}m"
        else
            formatted="${minutes}m"
        fi
    fi
    if [ $seconds -gt 0 ]; then
        if [ -n "$formatted" ]; then
            formatted="$formatted ${seconds}s"
        else
            formatted="${seconds}s"
        fi
    fi
    
    echo "$formatted"
}

# predetermined times
options="1 hour
30 minutes
15 minutes
10 minutes
9 minutes
5 minutes
3 minutes
1 minute"

# Show rofi menu
choice=$(echo -e "$options" | rofi -config $HOME/.config/rofi/clipboard.rasi -dmenu -p "Timer (or type custom):")

if [[ -z "$choice" ]]; then
    exit 0
fi

# Handle predetermined choices or custom input
case "$choice" in
    "1 minute")
        total_seconds=60
        ;;
    "3 minutes")
        total_seconds=180
        ;;
    "5 minutes")
        total_seconds=300
        ;;
    "9 minutes")
        total_seconds=540
        ;;
    "10 minutes")
        total_seconds=600
        ;;
    "15 minutes")
        total_seconds=900
        ;;
    "30 minutes")
        total_seconds=1800
        ;;
    "1 hour")
        total_seconds=3600
        ;;
    *)
        # Treat as custom input
        duration="$choice"
        
        # Parse hours, minutes, and seconds
        hours=$(echo "$duration" | grep -oP '\d+(?=h)' || echo 0)
        minutes=$(echo "$duration" | grep -oP '\d+(?=m)' || echo 0)
        seconds=$(echo "$duration" | grep -oP '\d+(?=s)' || echo 0)
        
        # Calculate total seconds
        total_seconds=$((hours * 3600 + minutes * 60 + seconds))
        
        # if no suffix treat as seconds directly
        if [[ "$duration" =~ ^[0-9]+$ ]]; then
            total_seconds=$duration
        fi
        
        # Check if total_seconds valid
        if ((total_seconds <= 0)); then
            notify-send "Timer" "Invalid timer duration: $choice"
            exit 1
        fi
        ;;
esac


echo $(( $(date +%s) + total_seconds )) > /tmp/waybar_timer

# Send notification 
formatted_time=$(format_duration $total_seconds)
notify-send "Timer" "Timer set for $formatted_time"
