#!/usr/bin/env bash

# Configuration path
CONFIG_PATH="/home/kshiyo/.config/eww/calendar/"

# Check if the calendar window is currently open
if eww -c "$CONFIG_PATH" active-windows | grep -q "calendar"; then
    # Calendar is open, close it
    eww -c "$CONFIG_PATH" close calendar
    echo "Calendar closed"
else
    # Calendar is closed, open it
    eww -c "$CONFIG_PATH" open calendar
    echo "Calendar opened"
fi
