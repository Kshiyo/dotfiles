#!/usr/bin/env bash

VIDEO="$1"
OUTPUT="${VIDEO%.*}_fixed.mp4"
ffmpeg -i "$VIDEO" -c:v libx264 -preset veryfast -crf 26 -vf "scale=2048x1024" -r 60 -threads 0 -c:a aac -b:a 128k -ac 2 -ar 48000 -movflags faststart "$OUTPUT"
1