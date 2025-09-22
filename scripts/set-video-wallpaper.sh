#!/usr/bin/env nix-shell
#!nix-shell -i bash -p python313Packages.colorthief ffmpeg

# Check if video path is provided
if [[ -z "$1" ]]; then
    echo "Usage: $0 <video_path>"
    exit 1
fi

VIDEO="$1"
CACHE_FILE="$HOME/.cache/video_wallpaper_colors.json"
TEMPLATE="$HOME/.cache/palette-output/"
TEMP_FRAME="$HOME/.cache/video_middle_frame.jpg"

# Create cache file if it doesn't exist
[[ -f "$CACHE_FILE" ]] || echo "{}" > "$CACHE_FILE"

# Check if video file exists
if [[ ! -f "$VIDEO" ]]; then
    echo "Video not found: $VIDEO"
    exit 1
fi

VIDEO_NAME=$(basename "$VIDEO")

# ALWAYS extract the middle frame first (needed for wall.thmb and wall.blur)
echo "🎬 Processing video: $VIDEO_NAME"

# Get video duration in seconds using ffprobe
echo " Getting video duration..."
DURATION=$(ffprobe -i "$VIDEO" -show_entries format=duration -v quiet -of csv="p=0")

if [[ -z "$DURATION" ]] || [[ "$DURATION" == "N/A" ]]; then
    echo " Could not determine video duration"
    exit 1
fi

# Calculate middle timestamp (duration / 2)
MIDDLE_TIMESTAMP=$(python3 -c "print(f'{float('$DURATION') / 2:.2f}')")

echo "⏱️  Video duration: ${DURATION}s, extracting frame at: ${MIDDLE_TIMESTAMP}s"

# Extract middle frame using ffmpeg (ALWAYS, regardless of cache)
echo "🖼️  Extracting middle frame..."
ffmpeg -i "$VIDEO" -ss "$MIDDLE_TIMESTAMP" -frames:v 1 -q:v 2 -y "$TEMP_FRAME" -loglevel quiet

if [[ ! -f "$TEMP_FRAME" ]]; then
    echo " Failed to extract frame from video"
    exit 1
fi

# Now check if video color exists in cache
COLOR=$(jq -r --arg video "$VIDEO_NAME" '.[$video] // empty' "$CACHE_FILE")

if [[ -z "$COLOR" ]]; then
    echo " Generating new accent color for $VIDEO_NAME"

    # Generate accent color from extracted frame using ColorThief
    COLOR=$(python3 -c "
from colorthief import ColorThief
import colorsys
import sys

try:
    color_thief = ColorThief('$TEMP_FRAME')
    palette = color_thief.get_palette(color_count=12)

    def score_color(rgb):
        r, g, b = [x / 255.0 for x in rgb]
        h, l, s = colorsys.rgb_to_hls(r, g, b)
        score = s * (1 - abs(l - 0.5) * 2)
        return score

    palette_sorted = sorted(palette, key=score_color, reverse=True)
    accent_color = palette_sorted[0]
    print('#%02x%02x%02x' % accent_color)

except Exception as e:
    print(f'Error extracting color: {e}', file=sys.stderr)
    sys.exit(1)
")

    if [[ -z "$COLOR" ]] || [[ "$COLOR" == *"Error"* ]]; then
        echo "❌ Failed to extract accent color from frame"
        exit 1
    fi

    # Save to cache
    tmpfile=$(mktemp)
    jq --arg video "$VIDEO_NAME" --arg color "$COLOR" '.[$video] = $color' "$CACHE_FILE" > "$tmpfile" && mv "$tmpfile" "$CACHE_FILE"

    echo " Saved color $COLOR to cache"
else
    echo " Using cached color $COLOR for $VIDEO_NAME"
fi

MAT_COLOR="$COLOR"

# Generate Configs with Palette
echo "Generating theme configs with accent color: $MAT_COLOR"
"$HOME/scripts/set-palette.sh" --accent "$MAT_COLOR"

#=============================================APPLY GENERATED CONFIGS================================================
#Mako
cp $TEMPLATE/mako_config $HOME/.config/mako/config
#Hyprland 
cp $TEMPLATE/hypr-colors.conf $HOME/.config/hypr/hyprland/hypr-colors.conf
#EWW
cp $TEMPLATE/eww.scss $HOME/.config/eww/calendar/colors.scss
#Quickshell
cp $TEMPLATE/Colors.qml $HOME/.config/quickshell/modules/Colors.qml
#Rofi
cp $TEMPLATE/rofi.rasi $HOME/.config/rofi/theme.rasi
#Vesktop
cp $TEMPLATE/vesktop-colors.css $HOME/.config/vesktop/themes/
#Spicetify
cp $TEMPLATE/spicetify.ini $HOME/.config/spicetify/Themes/text/color.ini
#======================================================================================================================

#Reload Mako
makoctl reload &

# Create thumbnail and blurred versions using the extracted frame
cp "$TEMP_FRAME" "$HOME/.cache/wall.thmb" 
magick "$TEMP_FRAME" -resize 960x540 -blur 0x32 "$HOME/.cache/wall.blur" 

# Apply video wallpaper using mpvpaper
pkill mpvpaper
mpvpaper -o "no-audio loop" DP-1 "$VIDEO" &


#Apply Spicetify
spicetify apply -q -n

echo "✅ Video wallpaper set! Accent color $COLOR applied for $VIDEO_NAME"
echo "🎯 Accent color extracted from middle frame at ${MIDDLE_TIMESTAMP}s"
echo "📁 Thumbnail and blur files updated in ~/.cache/"

# Clean up temp frame (optional - you can comment this out if you want to keep it)
# rm -f "$TEMP_FRAME"
