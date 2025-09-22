#!/usr/bin/env bash
# Save as ~/.local/bin/rofi-smart
# Enhanced version using rofi's built-in recursive file browser

# Create a temporary script for rofi's run-command
temp_script=$(mktemp)
cat > "$temp_script" << 'EOF'
#!/usr/bin/env bash
# Get the full command (all arguments)
full_command="$*"

# If it's a desktop entry, launch it normally
if [[ "$1" == *.desktop ]]; then
    gtk-launch "$(basename "$1" .desktop)"
else
    # Check if it's a command (only check first word)
    if command -v "$1" &> /dev/null; then
        exec $full_command
    else
        # Not a command, search on web
        xdg-open "https://www.google.com/search?q=$(echo "$full_command" | sed 's/ /+/g')"
    fi
fi
EOF

chmod +x "$temp_script"

# Run rofi with multiple modes:
# 1. drun - desktop applications
# 2. recursivebrowser - built-in recursive file browser
# 3. run - for commands
rofi -config /home/kshiyo/.config/rofi/Mocha/config.rasi -show combi \
     -combi-modes "drun,recursivebrowser,run" \
     -modes "combi,drun,recursivebrowser,run" \
     -run-command "$temp_script {cmd}" \
     -show-icons
	

# Clean up
rm "$temp_script"
