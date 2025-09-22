#!/usr/bin/env bash

# Check if PlayerControl is running (be more specific)
if pgrep -f "PlayerWidget.qml" >/dev/null 2>&1; then
    # PlayerControl is running, kill only PlayerControl instances
    pkill -f "PlayerWidget.qml"
    echo "PlayerControl closed"
else
    # PlayerControl not running, launch it
    quickshell -p ~/.config/quickshell/modules/PlayerWidget.qml &
    echo "PlayerControl launched"
fi

