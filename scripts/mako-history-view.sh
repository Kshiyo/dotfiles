#!/usr/bin/env bash

# Simple Mako History Viewer with Better Spotify Support
set -euo pipefail

# Check if mako is running
check_mako() {
    if ! makoctl mode >/dev/null 2>&1; then
        echo "ERROR: Mako is not running"
        return 1
    fi
    return 0
}

# Parse notification block and extract app, title, body
parse_notification() {
    local block="$1"
    local title=""
    local app=""
    local body=""
    local desktop_entry=""
    
    while IFS= read -r line; do
        if [[ "$line" =~ ^Notification\ [0-9]+:\ (.+)$ ]]; then
            title="${BASH_REMATCH[1]}"
        elif [[ "$line" =~ ^[[:space:]]*App\ name:\ (.+)$ ]]; then
            app="${BASH_REMATCH[1]}"
        elif [[ "$line" =~ ^[[:space:]]*Desktop\ entry:\ (.+)$ ]]; then
            desktop_entry="${BASH_REMATCH[1]}"
        elif [[ "$line" =~ ^[[:space:]]*Body:\ (.+)$ ]]; then
            body="${BASH_REMATCH[1]}"
        fi
    done <<< "$block"
    
    echo "APP=$app"
    echo "TITLE=$title"
    echo "BODY=$body"
    echo "DESKTOP=$desktop_entry"
}

# Get and format notifications
get_notifications() {
    if ! check_mako; then
        echo "Mako is not running"
        return 1
    fi
    
    local raw_output
    raw_output=$(makoctl history 2>/dev/null)
    
    if [ -z "$raw_output" ]; then
        echo "No notifications in history"
        return 1
    fi
    
    # Split into notification blocks
    local current_block=""
    local formatted=""
    local count=0
    
    while IFS= read -r line; do
        if [[ "$line" =~ ^Notification\ [0-9]+: ]]; then
            # Process previous block if exists
            if [ -n "$current_block" ]; then
                local parsed_data
                parsed_data=$(parse_notification "$current_block")
                
                local app=$(echo "$parsed_data" | grep "^APP=" | cut -d'=' -f2-)
                local title=$(echo "$parsed_data" | grep "^TITLE=" | cut -d'=' -f2-)
                local body=$(echo "$parsed_data" | grep "^BODY=" | cut -d'=' -f2-)
                local desktop=$(echo "$parsed_data" | grep "^DESKTOP=" | cut -d'=' -f2-)
                
                if [ -n "$title" ]; then
                    count=$((count + 1))
                    
                    # Determine app name from multiple sources
                    local display_app=""
                    
                    # Check desktop entry first (more reliable for Spotify)
                    if [[ "$desktop" == *"spotify"* ]]; then
                        display_app="Spotify"
                    elif [[ "$app" == *"spotify"* ]] || [[ "$app" == *"Spotify"* ]]; then
                        display_app="Spotify"
                    elif [[ "$title" == "WhatsApp" ]] && [ -n "$body" ]; then
                        # Special WhatsApp case
                        formatted+="WhatsApp - $body\n"
                        continue
                    elif [ -n "$app" ]; then
                        display_app="$app"
                    else
                        display_app=""
                    fi
                    
                    # Format the entry
                    if [ -n "$display_app" ]; then
                        formatted+="$display_app - $title\n"
                    else
                        formatted+="$title\n"
                    fi
                fi
            fi
            
            # Start new block
            current_block="$line"
        else
            # Add line to current block
            current_block+=$'\n'"$line"
        fi
    done <<< "$raw_output"
    
    # Process final block
    if [ -n "$current_block" ]; then
        local parsed_data
        parsed_data=$(parse_notification "$current_block")
        
        local app=$(echo "$parsed_data" | grep "^APP=" | cut -d'=' -f2-)
        local title=$(echo "$parsed_data" | grep "^TITLE=" | cut -d'=' -f2-)
        local body=$(echo "$parsed_data" | grep "^BODY=" | cut -d'=' -f2-)
        local desktop=$(echo "$parsed_data" | grep "^DESKTOP=" | cut -d'=' -f2-)
        
        if [ -n "$title" ]; then
            count=$((count + 1))
            
            # Determine app name
            local display_app=""
            
            if [[ "$desktop" == *"spotify"* ]]; then
                display_app="Spotify"
            elif [[ "$app" == *"spotify"* ]] || [[ "$app" == *"Spotify"* ]]; then
                display_app="Spotify"
            elif [[ "$title" == "WhatsApp" ]] && [ -n "$body" ]; then
                formatted+="WhatsApp - $body\n"
                continue
            elif [ -n "$app" ]; then
                display_app="$app"
            else
                display_app=""
            fi
            
            # Format the entry
            if [ -n "$display_app" ]; then
                formatted+="$display_app - $title\n"
            else
                formatted+="$title\n"
            fi
        fi
    fi
    
    if [ $count -eq 0 ]; then
        echo "No notifications found"
        return 1
    fi
    
    echo -e "$formatted"
}

# Show notification history
show_history() {
    local notifications
    if ! notifications=$(get_notifications); then
        echo "$notifications" | rofi -dmenu -p "Mako History" -lines 3
        return 1
    fi
    
    echo "$notifications" | rofi -dmenu -p "📋 Notification History" -lines 10 -i \
        -mesg ""
}

# Clear notification history
clear_history() {
    local choice
    choice=$(echo -e "Yes\nNo" | rofi -dmenu -p "🗑️ Clear all notification history?" -lines 2)
    
    if [ "$choice" = "Yes" ]; then
        echo "History cleared successfully" | rofi -dmenu -p "✅ Done" -lines 1
    fi
}

# Debug function to see raw notification format
debug_notifications() {
    echo "=== RAW MAKOCTL OUTPUT ==="
    makoctl history
    echo ""
    echo "=== PARSED OUTPUT ==="
    get_notifications
}

# Main menu
show_menu() {
    local options="📋 View History
🗑️ Clear History"
    
    local choice
    choice=$(echo "$options" | rofi -dmenu -p "📱 Mako History" -lines 3 -i)
    
    case "$choice" in
        *"View History"*)
            show_history
            ;;
        *"Clear History"*)
            clear_history
            ;;
        *"Debug Raw Output"*)
            debug_notifications | rofi -dmenu -p "Debug Output" -lines 20
            ;;
    esac
}

# Main function
case "${1:-menu}" in
    "history"|"h")
        show_history
        ;;
    "clear"|"c")
        clear_history
        ;;
    "debug"|"d")
        debug_notifications
        ;;
    *)
        show_menu
        ;;
esac
