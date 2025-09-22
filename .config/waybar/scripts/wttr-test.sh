#!/usr/bin/env bash

# Function to wrap joke into lines with max 5 words per line

#!/usr/bin/env bash

# City coordinates
LAT=""
LON=""
CITY=""

# Query API.met.no
DATA=$(curl -s -H "User-Agent: kshiyo@weather" \
  "https://api.met.no/weatherapi/locationforecast/2.0/compact?lat=$LAT&lon=$LON")

# Parse temp using jq
TEMP=$(echo "$DATA" | jq '.properties.timeseries[0].data.instant.details.air_temperature')

CONDITION=$(echo "$DATA" | jq -r '.properties.timeseries[0].data.next_1_hours.summary.symbol_code')



# Match cleaned condition to Nerd Font icon
case "$CONDITION" in
    "clearsky_day") ICON="" ;;         # ☀️ Sunny
    "clearsky_night") ICON="" ;;       # 🌙 Clear night

    "fair_day") ICON="" ;;             # 🌤 Fair
    "fair_night") ICON="" ;;           # 🌤 Fair night

    "partlycloudy_day") ICON="󰖕" ;;     # ⛅ Partly cloudy
    "partlycloudy_night") ICON="" ;;   # ⛅ Partly cloudy night

    "cloudy") ICON="" ;;               # ☁ Cloudy

    "rainshowers_day") ICON="" ;;      # 🌦 Rain showers (day)
	"heavyrainshowers_night") ICON="" ;;
	"heavyrainshowers_day") ICON="" ;;
	"lightrainshowers_night") ICON="" ;;
	"lightrainshowers_day") ICON="" ;;
    "rainshowers_night") ICON="" ;;    # 🌦 Rain showers (night)
    "rainshowersandthunder_day") ICON="" ;;   # ⛈ Thunder + showers
    "rainshowersandthunder_night") ICON="" ;; # ⛈ Thunder + showers (night)

    "heavyrain") ICON="" ;;            # 🌧 Heavy rain
    "heavyrainandthunder") ICON="" ;;  # ⛈ Heavy rain + thunder
    "rain") ICON="" ;;                 # 🌧 Rain
    "lightrain") ICON="" ;;            # 🌧 Light rain
    "lightrainandthunder") ICON="" ;;  # ⛈ Light rain + thunder
    "rainandthunder") ICON="" ;;       # ⛈ Rain + thunder

    "sleet") ICON="" ;;                # 🌧 Sleet
    "heavysleet") ICON="" ;;           # 🌧 Heavy sleet
    "lightsleet") ICON="" ;;           # 🌧 Light sleet
    "sleetandthunder") ICON="" ;;      # ⛈ Sleet + thunder

    "snow") ICON="" ;;                 # ❄ Snow
    "heavysnow") ICON="" ;;            # 🌨 Heavy snow
    "lightsnow") ICON="" ;;            # 🌨 Light snow
    "snowandthunder") ICON="" ;;       # ⛈ Snow + thunder
    "snowshowers_day") ICON="" ;;      # 🌨 Snow showers (day)
    "snowshowers_night") ICON="" ;;    # 🌨 Snow showers (night)

    "fog") ICON="" ;;                  # 🌫 Fog

    *) ICON="" ;;                       # ❓ Unknown
esac




# Human-readable condition
case "$CONDITION" in
    "clearsky_day"|"clearsky_night")
       DESC="Clear sky"
        LINE="Sky’s showing off again. Bet it won’t last." ;;
   "fair_day"|"fair_night")
        DESC="Fair"
        LINE="Weather’s fine. Too fine. I don’t trust it." ;;
    "partlycloudy_day"|"partlycloudy_night")
        DESC="Partly cloudy"
        LINE="Half sunny, half shady—just like your cousin." ;;
    "cloudy")
        DESC="Cloudy"
        LINE="Sun’s taking a sick day. Can’t blame it." ;;
    "rainshowers_day"|"rainshowers_night"|"heavyrainshowers_day"|"heavyrainshowers_night"|"lightrainshowers_day"|"lightrainshowers_night")
       DESC="Rain showers"
        LINE="Just a little crying. Sky’s fine. Really." ;;
    "rain"|"lightrain"|"heavyrain")
        DESC="Rain"
        LINE="Great day to remember you left the clothes out." ;;
    "rainandthunder"|"lightrainandthunder"|"heavyrainandthunder"|"rainshowersandthunder_day"|"rainshowersandthunder_night")
        DESC="Rain with thunder"
        LINE="It’s yelling and wet outside. Sounds like family dinner." ;;
    "sleet"|"lightsleet"|"heavysleet")
        DESC="Sleet"
        LINE="Pick a side, sky. Snow or rain. Don’t be weird." ;;
    "sleetandthunder")
        DESC="Sleet with thunder"
        LINE="Sky’s glitching again. Reboot recommended." ;;
    "snow"|"lightsnow"|"heavysnow"|"snowshowers_day"|"snowshowers_night")
        DESC="Snow"
        LINE="Everything’s a winter wonderland... until you have to walk." ;;
    "snowandthunder")
        DESC="Snow with thunder"
        LINE="The rare combo meal. Comes with confusion." ;;
    "fog")
        DESC="Fog"
        LINE="Can't see a thing. Might be a good day to ghost your problems." ;;
    *)
        DESC="$CONDITION"
        LINE="Weather says 'mind your business' today." ;;
esac

#get_joke_for_weather() {
#    local prompt="Give a witty, sarcastic one-liner weather dad joke for: $1"
#    local api_key=
#    local model="gpt-3"

  #  local response=$(curl -s https://api.openai.com/v1/chat/completions \
 #       -H "Content-Type: application/json" \
 #       -H "Authorization: Bearer $api_key" \
  #      -d '{
 #           "model": "'"$model"'",
 #           "messages": [{"role": "user", "content": "'"$prompt"'"}],
  #          "max_tokens": 30,
  #          "temperature": 0.9
   #     }')

    #echo "$response" | jq -r '.choices[0].message.content' 2>/dev/null || echo "Sky’s got secrets #today."
#}

#LINE=$(get_joke_for_weather "$DESC")


wrap_joke() {
    local input="$1"
    local output=""
    local word count=0
    for word in $input; do
        output+="$word "
        ((count++))
        if (( count == 3 )); then
            output+="\\n   "
            count=0
        fi
    done
    echo -n "$output"
}

JOKE_WRAPPED=$(wrap_joke "$LINE")

# Clean final JSON output
printf '{"text": "%s %s°C", "tooltip": "%s -\\n   %s"}\n' "$ICON" "$TEMP" "$DESC" "$JOKE_WRAPPED"

