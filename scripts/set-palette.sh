#!/usr/bin/env bash
set -euo pipefail

accent="#A48CB2"  #default accent
while [[ $# -gt 0 ]]; do
    case "$1" in
        --accent) accent="$2"; shift 2 ;;
        *) echo "Unknown option: $1" >&2; exit 1 ;;
    esac
done

# mix function
mix() {
    local c1=$1 c2=$2 p=$3
    local r1=$((16#${c1:1:2})); local g1=$((16#${c1:3:2})); local b1=$((16#${c1:5:2}))
    local r2=$((16#${c2:1:2})); local g2=$((16#${c2:3:2})); local b2=$((16#${c2:5:2}))

    local r=$(printf "%02X" $(( (r1*(100-p) + r2*p) / 100 )))
    local g=$(printf "%02X" $(( (g1*(100-p) + g2*p) / 100 )))
    local b=$(printf "%02X" $(( (b1*(100-p) + b2*p) / 100 )))

    echo "#$r$g$b"
}

# Extract RGB components from hex (sets global variables r, g, b)
extract_rgb() {
    local hex=$1
    r=$((16#${hex:1:2}))
    g=$((16#${hex:3:2}))
    b=$((16#${hex:5:2}))
}

# hex to rgb conversion for templates
hex_to_rgb() {
    local hex=$1
    extract_rgb "$hex"
    echo "$r, $g, $b"
}

# calculate luminance and determine text colors
calculate_text_colors() {
    local hex=$1
    extract_rgb "$hex"
    
    # Calculate luminance using standard formula
    local luminance=$(( (r*299 + g*587 + b*114) / 1000 ))
    
    if (( luminance > 128 )); then
        TEXT_COLOR=$dark90
        TEXT_COLOR_OPP=$light90
    else
        TEXT_COLOR=$light90
        TEXT_COLOR_OPP=$dark90
    fi
}

# generate all format variants for a color
generate_formats() {
    local color=$1
    local name=$2
    
    # Full hex with #
    eval "${name}=\"$color\""
    
    # Hex without #
    eval "${name}_HEX=\"${color#'#'}\""
    
    # RGB format
    eval "${name}_RGB=\"$(hex_to_rgb "$color")\""
    
    # RGBA format (alpha = 1)
    eval "${name}_RGBA=\"$(hex_to_rgb "$color"), 1\""
}

# Generate base palette 
light10=$(mix "$accent" "#FFFFFF" 10)
light30=$(mix "$accent" "#FFFFFF" 30)
light50=$(mix "$accent" "#FFFFFF" 50)
light70=$(mix "$accent" "#FFFFFF" 70)
light90=$(mix "$accent" "#FFFFFF" 90) #Lightest
dark10=$(mix "$accent" "#000000" 10)
dark30=$(mix "$accent" "#000000" 30)
dark50=$(mix "$accent" "#000000" 50)
dark70=$(mix "$accent" "#000000" 70)
dark80=$(mix "$accent" "#000000" 80)
dark90=$(mix "$accent" "#000000" 90) #Darkest
muted50=$(mix "$accent" "#808080" 50)

# calculate text colors based on accent luminance
calculate_text_colors "$accent"
text=$TEXT_COLOR
text_opp=$TEXT_COLOR_OPP

# Generate all format variants 
colors=("accent" "light10" "light30" "light50" "light70" "light90" "dark10" "dark30" "dark50" "dark70" "dark80" "dark90" "muted50" "text" "text_opp")

for color in "${colors[@]}"; do
    generate_formats "${!color}" "$color"
done

# Template processing
TEMPLATE_DIR="$HOME/.config/palette/templates"
OUTPUT_DIR="$HOME/.cache/palette-output"

mkdir -p "$TEMPLATE_DIR"
mkdir -p "$OUTPUT_DIR"

# Check for templates
shopt -s nullglob
templates=("$TEMPLATE_DIR"/*)
shopt -u nullglob

if [ ${#templates[@]} -eq 0 ]; then
    echo "❌ No templates found in $TEMPLATE_DIR" >&2
    exit 1
fi

for template in "${templates[@]}"; do
    [ -f "$template" ] || continue
    name=$(basename "$template")       
    output="$OUTPUT_DIR/$name"

    content=$(<"$template")
    
    # Replace all format variants
    for color in "${colors[@]}"; do
        # Full hex with #
        content=${content//__PALETTE_${color^^}__/${!color}}
        
        # Hex without #
        hex_var="${color}_HEX"
        content=${content//__PALETTE_${color^^}_HEX__/${!hex_var}}
        
        # RGB format
        rgb_var="${color}_RGB"
        content=${content//__PALETTE_${color^^}_RGB__/${!rgb_var}}
        
        # RGBA format
        rgba_var="${color}_RGBA"
        content=${content//__PALETTE_${color^^}_RGBA__/${!rgba_var}}
    done

    echo "$content" > "$output"
    echo "🎨 Generated $output"
done
