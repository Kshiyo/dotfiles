#!/usr/bin/env bash

# Get the workspace Spotify is on
WINDOW_ADDRESS=$(hyprctl clients -j | jq -r '.[] | select(.class=="Spotify") | .workspace.id' | head -n 1)

# If found, switch to it
if [ -n "$WINDOW_ADDRESS" ]; then
    hyprctl dispatch workspace "$WINDOW_ADDRESS"
fi
