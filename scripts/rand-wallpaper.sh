#!/usr/bin/env nix-shell
#!nix-shell -i bash -p python313Packages.colorthief jq

WALLPAPER_DIR="$HOME/Pictures/WallPapers"
CACHE_FILE="$HOME/.cache/wallpaper_colors.json"
TEMPLATE="$HOME/.cache/palette-output/"


[[ -f "$CACHE_FILE" ]] || echo "{}" > "$CACHE_FILE"

# Get current wallpaper to avoid repeat
CURRENT_WALL=$(swww query | grep -o 'image: .*' | cut -d' ' -f2 | xargs -I {} basename {} | sort -u)

if [[ -z "$CURRENT_WALL" ]]; then
    WALLPAPER=$(find "$WALLPAPER_DIR" -type f ! -name "wallpaper_colors.json" | shuf -n 1)
else
    WALLPAPER=$(find "$WALLPAPER_DIR" -type f ! -name "$(basename "$CURRENT_WALL")" ! -name "wallpaper_colors.json" | shuf -n 1)
fi

if [[ ! -f "$WALLPAPER" ]]; then
    echo "Wallpaper not found: $WALLPAPER"
    exit 1
fi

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

# Keep it raw and powerful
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
swww img "$WALLPAPER" -t random --transition-step 30 --transition-fps 60 &

#Copy wallpaper
magick "$WALLPAPER" $HOME/.cache/wall.thmb &

#convert to blurred (ImageMagick)
magick "$WALLPAPER" -resize 960x540 -blur 0x32 $HOME/.cache/wall.blur &

#Apply Spicetify
spicetify apply -q -n

echo "✅ Accent color $COLOR applied, wallpaper set to $WALL_NAME"


# Material-style transformation
#MAT_COLOR=$(python3 -c "
#import colorsys
#hex_color = '$COLOR'.lstrip('#')
#r, g, b = tuple(int(hex_color[i:i+2], 16) for i in (0, 2, 4))
#h, l, s = colorsys.rgb_to_hls(r/255, g/255, b/255)
#l = min(l + 0.15, 1.0)
#s = max(s * 0.6, 0.3)
#r, g, b = colorsys.hls_to_rgb(h, l, s)
#print('#%02x%02x%02x' % (int(r*255), int(g*255), int(b*255)))
#")
