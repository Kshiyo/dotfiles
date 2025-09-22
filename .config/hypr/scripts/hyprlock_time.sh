#!/usr/bin/env bash


USER=kshiyo 
primaryHex="#ff00ff"
current_hour=$(date +"%H")

if [ "$current_hour" -ge 5 ] && [ "$current_hour" -lt 12 ]; then
    echo "Good morning, $USER"
elif [ "$current_hour" -ge 12 ] && [ "$current_hour" -lt 18 ]; then
    echo "Good day, $USER"
elif [ "$current_hour" -ge 18 ] && [ "$current_hour" -lt 22 ]; then
    echo "Good evening, $USER"
else
    echo "Good night, $USER"
fi

