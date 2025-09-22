#!/usr/bin/env bash

## Get data
STATUS="$(playerctl --player=spotify status 2>/dev/null)"
COVER=$(playerctl --player=spotify metadata mpris:artUrl 2>/dev/null)
MUSIC_DIR="$HOME/Music"
CACHE_DIR="$HOME/.cache/music.thmb"

# Create cache directory if not exists
mkdir -p "$CACHE_DIR"

## Get status
get_status() {
	if [[ $STATUS == "Playing" ]]; then
		echo "󰎆"
	else
		echo "󱑽"
	fi
}

## Get song
get_song() {
	song=$(playerctl --player=spotify metadata --format "{{ title }}" 2>/dev/null)
	if [[ -z "$song" ]]; then
		echo "Nothing Playing"
	else
		# Format: limit to 15 chars now
		ten="          " 
		thirty="$ten$ten$ten"
		len=${#song}
		end="   "
		if ((len>20)); then
			len=20
			end="..."
		fi
		song="${song:0:20}${thirty:0:$((20 - len))}"
		echo "${song}${end}"
	fi	
}

## Get artist
get_artist() {
	artist=$(playerctl --player=spotify metadata --format "{{ artist }}" 2>/dev/null)
	if [[ -z "$artist" ]]; then
		echo ""
	else
		# Format: limit to 10 chars
		ten="          " 
		thirty="$ten$ten$ten"
		len=${#artist}
		end="   "
		if ((len>15)); then
			len=15
			end="..."
		fi
		artist="${artist:0:15}${thirty:0:$((15 - len))}"
		echo "${artist}${end}"
	fi	
}

## Get time
get_time() {
	time=$(echo $(( 100 * $(playerctl --player=spotify position 2>/dev/null | cut -d. -f1) / ($(playerctl --player=spotify metadata mpris:length 2>/dev/null) / 1000000) )) 2>/dev/null)
	if [[ -z "$time" ]]; then
		echo "0"
	else
		echo "$time"
	fi	
}

get_ctime() {
	ctime=$(playerctl --player=spotify metadata --format "{{ duration(position) }}" 2>/dev/null)
	if [[ -z "$ctime" ]]; then
		echo "0:00"
	else
		echo "$ctime"
	fi	
}

get_ttime() {
	ttime=$(playerctl --player=spotify metadata --format "{{ duration(mpris:length) }}" 2>/dev/null)
	if [[ -z "$ttime" ]]; then
		echo "0:00"
	else
		echo "$ttime"
	fi	
}

## Get cover and store in cache
get_cover() {
	local cover_url="$COVER"
	if [[ -z "$cover_url" ]]; then
		echo "images/music.png"
		return
	fi

	# Extract filename from URL
	local filename=""
	if [[ "$cover_url" == *"spotify"* ]]; then
		# For Spotify URLs, extract the ID part
		filename=$(echo "$cover_url" | awk -F'/' '{print $NF}')
	else
		filename=$(basename "$cover_url")
	fi

	# If URL is remote (https), download to cache
	if [[ "$cover_url" == https://* ]]; then
		local filepath="$CACHE_DIR/$filename"
		if [[ ! -f "$filepath" ]]; then
			# Clean up old cache files (optional)
			find "$CACHE_DIR" -type f -mtime +7 -delete 2>/dev/null
			# Download new cover
			wget -q "$cover_url" -O "$filepath" 2>/dev/null
		fi
		echo "$filepath"
	elif [[ "$cover_url" == file://* ]]; then
		# Remove file:// prefix and return local path
		echo "${cover_url#file://}"
	else
		echo "$cover_url"
	fi
}

## Execute accordingly
if [[ "$1" == "--song" ]]; then
	get_song
elif [[ "$1" == "--artist" ]]; then
	get_artist
elif [[ "$1" == "--status" ]]; then
	get_status
elif [[ "$1" == "--time" ]]; then
	get_time
elif [[ "$1" == "--ctime" ]]; then
	get_ctime
elif [[ "$1" == "--ttime" ]]; then
	get_ttime
elif [[ "$1" == "--cover" ]]; then
	get_cover
elif [[ "$1" == "--toggle" ]]; then
	playerctl --player=spotify play-pause
elif [[ "$1" == "--next" ]]; then
	playerctl --player=spotify next
elif [[ "$1" == "--prev" ]]; then
	playerctl --player=spotify previous
fi

