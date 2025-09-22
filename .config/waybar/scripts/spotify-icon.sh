#!/usr/bin/env bash

# Check if Spotify is running
if ! pgrep -x spotify > /dev/null; then
    echo '{"text": "", "tooltip": ""}'
    exit 0
fi

# Fetch metadata
ARTIST=$(playerctl -p spotify metadata artist 2>/dev/null)
TITLE=$(playerctl -p spotify metadata title 2>/dev/null)

# Escape double quotes (just in case)
ARTIST_ESCAPED=$(echo "$ARTIST" | sed 's/"/\\"/g')
TITLE_ESCAPED=$(echo "$TITLE" | sed 's/"/\\"/g')

# Output JSON (note: using \\n for JSON newline)
printf '{"text": "", "tooltip": "%s\\n%s"}\n' "$ARTIST_ESCAPED" "$TITLE_ESCAPED"

