#!/usr/bin/env bash

if pgrep -f "WeatherPanel.qml" >/dev/null 2>&1; then
    pkill -f "WeatherPanel.qml"
    echo "WeatherPanel closed"
else
    quickshell -p ~/.config/quickshell/modules/WeatherPanel.qml &
    echo "WeatherPanel launched"
fi

