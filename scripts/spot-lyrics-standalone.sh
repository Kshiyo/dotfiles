#!/usr/bin/env bash

# Configuration
readonly TEMP_DIR="/tmp/lyrics"
readonly CACHE_FILE="$TEMP_DIR/lyrics-cache"
readonly LAST_SONG_FILE="$TEMP_DIR/last-song"
readonly DEBUG_LOG="$TEMP_DIR/debug.log"
readonly PLAYER="${LYRICS_PLAYER:-spotify}"
readonly MAX_CACHE_AGE=3600  # 1 hour in seconds
readonly FALLBACK_ICON="♪"
readonly WAITING_MSG="♪"

# Create temp directory if it doesn't exist
mkdir -p "$TEMP_DIR"

# Logging function (always enabled for debugging)
log_debug() {
    echo "[$(date '+%H:%M:%S')] $*" >> "$DEBUG_LOG"
}

# Error handling (removed strict mode temporarily for debugging)
# set -euo pipefail
trap 'echo "$FALLBACK_ICON"; exit 1' ERR

# Check dependencies
check_dependencies() {
    local missing_deps=()
    
    
    if [[ ${#missing_deps[@]} -gt 0 ]]; then
        log_debug "Missing dependencies: ${missing_deps[*]}"
        echo "Missing dependencies: ${missing_deps[*]}" >&2
        echo "$FALLBACK_ICON"
        exit 0
    fi
    
}

# URL encoding function (fallback if python3 not available)
url_encode() {
    local string="$1"
    if command -v python3 &> /dev/null; then
        python3 -c "import urllib.parse, sys; print(urllib.parse.quote(sys.argv[1]))" "$string"
    else
        # Basic URL encoding for common characters
        echo "$string" | sed 's/ /%20/g; s/&/%26/g; s/#/%23/g'
    fi
}

# Get player metadata with timeout
get_metadata() {
    local metadata
    
    if ! metadata=$(timeout 3 playerctl --player="$PLAYER" metadata --format '{{artist}}|||{{title}}' 2>&1); then
        return 1
    fi
    
    
    if [[ -z "$metadata" || "$metadata" == "|||" ]]; then
        return 1
    fi
    
    echo "$metadata"
}

# Get player position with timeout
get_position() {
    local pos
    
    if ! pos=$(timeout 3 playerctl --player="$PLAYER" position 2>&1); then
        return 1
    fi
    
    
    if [[ ! "$pos" =~ ^[0-9]+\.?[0-9]*$ ]]; then
        return 1
    fi
    
    echo "$pos"
}

# Fetch lyrics from API
fetch_lyrics() {
    local artist="$1"
    local title="$2"
    local encoded_artist encoded_title url response lyrics
    
    encoded_artist=$(url_encode "$artist")
    encoded_title=$(url_encode "$title")
    url="https://lrclib.net/api/get?artist_name=$encoded_artist&track_name=$encoded_title"
    
    
    if ! response=$(timeout 10 curl -s --fail "$url" 2>/dev/null); then
        return 1
    fi
    
    if ! lyrics=$(echo "$response" | jq -r '.syncedLyrics // empty' 2>/dev/null); then
        return 1
    fi
    
    if [[ -z "$lyrics" || "$lyrics" == "null" ]]; then
        return 1
    fi
    
    echo "$lyrics"
}

# Parse and cache lyrics
parse_and_cache_lyrics() {
    local lyrics="$1"
    local temp_cache="$CACHE_FILE.tmp"
    
    # Parse lyrics with improved regex and validation
    echo "$lyrics" | while IFS= read -r line; do
        if [[ $line =~ ^\[([0-9]{1,2}):([0-9]{2})\.([0-9]{2,3})\](.*) ]]; then
            local min sec cs text total
            min=$((10#${BASH_REMATCH[1]}))
            sec=$((10#${BASH_REMATCH[2]}))
            cs=${BASH_REMATCH[3]}
            text="${BASH_REMATCH[4]}"
            
            # Handle both 2 and 3 digit centiseconds
            if [[ ${#cs} -eq 3 ]]; then
                cs=$((10#${cs:0:2}))  # Take first 2 digits
            else
                cs=$((10#$cs))
            fi
            
            # Calculate total seconds with better precision
            total=$(awk "BEGIN {printf \"%.2f\", $min*60 + $sec + $cs/100}")
            echo "$total|$text"
        fi
    done > "$temp_cache"
    
    # Atomic move to prevent corruption
    if [[ -s "$temp_cache" ]]; then
        mv "$temp_cache" "$CACHE_FILE"
        return 0
    else
        rm -f "$temp_cache"
        return 1
    fi
}

# Check if cache needs refresh
needs_cache_refresh() {
    local current_song="$1"
    
    # Check if song changed
    if [[ ! -f "$LAST_SONG_FILE" ]] || [[ "$(cat "$LAST_SONG_FILE" 2>/dev/null)" != "$current_song" ]]; then
        return 0
    fi
    
    # Check if cache file exists and is not too old
    if [[ ! -f "$CACHE_FILE" ]]; then
        return 0
    fi

    
    return 1
}

# Find current lyric line
find_current_line() {
    local pos="$1"
    local current_line=""
    local line_found=0
    
    [[ ! -f "$CACHE_FILE" ]] && return 1
    
    # Use awk for better performance on large files
    current_line=$(awk -F'|' -v pos="$pos" '
        $1 ~ /^[0-9]+\.?[0-9]*$/ && $1 <= pos {
            current = $2
        }
        $1 ~ /^[0-9]+\.?[0-9]*$/ && $1 > pos {
            exit
        }
        END {
            if (current != "") print current
        }
    ' "$CACHE_FILE")
    
    if [[ -n "$current_line" ]]; then
        echo "$current_line"
        return 0
    fi
    
    return 1
}

# Main execution
main() {
    
    # Check dependencies
    check_dependencies
    
    # Get metadata
    local metadata
    if ! metadata=$(get_metadata); then
        echo "$WAITING_MSG"
        exit 0
    fi
    
    # Parse artist and title
    IFS='|||' read -r artist title <<< "$metadata"
    
    if [[ -z "$artist" || -z "$title" ]]; then
        echo "$WAITING_MSG"
        exit 0
    fi
    
    # Get position
    local pos
    if ! pos=$(get_position); then
        echo "$WAITING_MSG"
        exit 0
    fi
    
    local current_song="$artist - $title"
    
    # Check if we need to refresh cache
    if needs_cache_refresh "$current_song"; then
        echo "$current_song" > "$LAST_SONG_FILE"
        
        local lyrics
        if lyrics=$(fetch_lyrics "$artist" "$title") && parse_and_cache_lyrics "$lyrics"; then
            log_debug "Successfully fetched and cached lyrics"
        else
            echo "No synced lyrics available" > "$CACHE_FILE"
        fi
    fi
    
    # Find and display current line
    local current_line
    if current_line=$(find_current_line "$pos") && [[ -n "$current_line" && "$current_line" != "No synced lyrics available" ]]; then
        echo "$current_line"
    else
        echo "$FALLBACK_ICON"
    fi
    
}

# Run main function
main "$@"


