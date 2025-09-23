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

# Path to tmp file
TIMER_FILE="/tmp/waybar_timer"
ALERTED_FILE="/tmp/waybar_timer_alerted"

if [ ! -f "$TIMER_FILE" ]; then
    echo ""
    exit 0
fi

expiry=$(cat "$TIMER_FILE")
now=$(date +%s)
remaining=$((expiry - now))

if (( remaining > 0 )); then
    # Format as mm:ss or hh:mm:ss if long enough
    if (( remaining >= 3600 )); then
        printf "󰔛 %2d:%02d:%02d\n" $((remaining/3600)) $(( (remaining%3600)/60 )) $((remaining%60))
    else
        printf "󰔛 %2d:%02d\n" $((remaining/60)) $((remaining%60))
    fi
    # Remove alerted marker if still running
    rm -f "$ALERTED_FILE"
else
   if [ ! -f "$ALERTED_FILE" ]; then
        touch "$ALERTED_FILE"
        {
            mpv "$HOME/.config/waybar/assets/timer_notification.mp3" --volume=150 --no-terminal --really-quiet --loop &
            action=$(notify-send "Timer" "Time's up!" --action="dismiss=Stop" -u critical -t 0 --wait)
            if [ "$action" = "dismiss" ]; then
                pkill -f "timer_notification.mp3"
            fi
        } &
    fi
    echo "󰔛" 
fi
