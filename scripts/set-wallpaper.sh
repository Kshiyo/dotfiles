#!/usr/bin/env nix-shell
#!nix-shell -i bash -p python313Packages.colorthief

# Check if wallpaper path is provided
if [[ -z "$1" ]]; then
    echo "Usage: $0 <wallpaper_path>"
    exit 1
fi

WALLPAPER="$1"
CACHE_FILE="$HOME/.cache/wallpaper_colors.json"
TEMPLATE="$HOME/.cache/palette-output/"

# Create cache file if it doesn't exist
[[ -f "$CACHE_FILE" ]] || echo "{}" > "$CACHE_FILE"

# Check if wallpaper file exists
if [[ ! -f "$WALLPAPER" ]]; then
    echo "Wallpaper not found: $WALLPAPER"
    exit 1
fi

# Get file extension (convert to lowercase for comparison)
EXTENSION="${WALLPAPER##*.}"
EXTENSION_LOWER=$(echo "$EXTENSION" | tr '[:upper:]' '[:lower:]')

# Define video file extensions
VIDEO_EXTENSIONS=("mp4" "mkv" "avi" "mov" "webm" "flv" "wmv" "m4v" "mpg" "mpeg" "3gp" "ogv" "ts")

# Check if the file is a video
IS_VIDEO=false
for ext in "${VIDEO_EXTENSIONS[@]}"; do
    if [[ "$EXTENSION_LOWER" == "$ext" ]]; then
        IS_VIDEO=true
        break
    fi
done

# If it's a video file, call the video wallpaper script
if [[ "$IS_VIDEO" == true ]]; then
    echo "🎬 Video file detected: $(basename "$WALLPAPER")"
    echo "📞 Calling video wallpaper script..."

    # Replace this with the path to your video wallpaper script
    VIDEO_SCRIPT="$HOME/scripts/set-video-wallpaper.sh"

    if [[ -f "$VIDEO_SCRIPT" ]]; then
        "$VIDEO_SCRIPT" "$WALLPAPER"
        exit $?
    else
        echo "❌ Video wallpaper script not found: $VIDEO_SCRIPT"
        echo "💡 Please create the video wallpaper script or update the path in this script"
        exit 1
    fi
fi

# Continue with original image wallpaper logic for non-video files

#Kill mpvpaper if video wallpaper already running
pkill mpvpaper

echo "🖼️  Image file detected: $(basename "$WALLPAPER")"

WALL_NAME=$(basename "$WALLPAPER")

# Check if wallpaper color exists in cache
COLOR=$(jq -r --arg wall "$WALL_NAME" '.[$wall] // empty' "$CACHE_FILE")

if [[ -z "$COLOR" ]]; then
    echo "⏳ Generating accent color for $WALL_NAME"
    COLOR=$(python3 -c "
from colorthief import ColorThief
import colorsys
color_thief = ColorThief('$WALLPAPER')
palette = color_thief.get_palette(color_count=12)
def score_color(rgb):
    r, g, b = [x / 255.0 for x in rgb]
    h, l, s = colorsys.rgb_to_hls(r, g, b)
    score = s * (1 - abs(l - 0.5) * 2)
    return score
palette_sorted = sorted(palette, key=score_color, reverse=True)
accent_color = palette_sorted[0]
print('#%02x%02x%02x' % accent_color)
")

    # Save to cache
    tmpfile=$(mktemp)
    jq --arg wall "$WALL_NAME" --arg color "$COLOR" '.[$wall] = $color' "$CACHE_FILE" > "$tmpfile" && mv "$tmpfile" "$CACHE_FILE"
else
    echo "⚡ Using cached color for $WALL_NAME"
fi

MAT_COLOR="$COLOR"

# Generate Configs with Palette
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

# Apply wallpaper
swww img "$WALLPAPER" -t center --transition-step 30 --transition-fps 60 &

#Copy wallpaper
magick "$WALLPAPER" $HOME/.cache/wall.thmb &

#convert to blurred (ImageMagick)
magick "$WALLPAPER" -resize 960x540 -blur 0x32 $HOME/.cache/wall.blur &

#Apply Spicetify
spicetify apply -q -n

echo "✅ Accent color $COLOR applied, wallpaper set to $WALL_NAME"
