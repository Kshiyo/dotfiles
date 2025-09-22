#!/usr/bin/env bash

SOURCE="alsa_input.pci-0000_00_1f.3.analog-stereo" # <-- replace with yours

current=$(pactl get-source-mute "$SOURCE" | awk '{print $2}')

if [ "$current" = "yes" ]; then
  pactl set-source-mute "$SOURCE" 0
  notify-send -i /home/kshiyo/Downloads/microphone.png "Mic" "Unmuted" -t 1500
 else
  pactl set-source-mute "$SOURCE" 1
  notify-send -i /home/kshiyo/Downloads/mute-microphone.png "Mic" "Muted" -t 1500
fi
