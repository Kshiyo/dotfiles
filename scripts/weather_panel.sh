#!/usr/bin/env bash

# City coordinates
LAT="26.799682"
LON="81.016385"
CITY="Lucknow"

# Check if coordinates are set
if [[ -z "$LAT" || -z "$LON" ]]; then
    echo '{"text": "❓ Error", "tooltip": "Coordinates not set"}' 
    exit 1
fi

# Query API.met.no
DATA=$(curl -s -H "User-Agent: kshiyo@weather" \
  "https://api.met.no/weatherapi/locationforecast/2.0/compact?lat=$LAT&lon=$LON")

# Check if we got valid JSON
if ! echo "$DATA" | jq empty 2>/dev/null; then
    echo '{"text": "❓ API Error", "tooltip": "Failed to get weather data"}'
    exit 1
fi

# Parse temp using jq
TEMP=$(echo "$DATA" | jq '.properties.timeseries[0].data.instant.details.air_temperature')
CONDITION=$(echo "$DATA" | jq -r '.properties.timeseries[0].data.next_1_hours.summary.symbol_code')

# Match condition to emoji icons with day/night variants
case "$CONDITION" in
    "clearsky_day") ICON="☀️" ;;         # ☀️ Sunny day
    "clearsky_night") ICON="🌙" ;;       # 🌙 Clear night

    "fair_day") ICON="🌤️" ;;             # 🌤️ Fair day
    "fair_night") ICON="🌃" ;;           # 🌃 Fair night

    "partlycloudy_day") ICON="⛅" ;;     # ⛅ Partly cloudy day
    "partlycloudy_night") ICON="☁️" ;;   # ☁️ Partly cloudy night

    "cloudy") ICON="☁️" ;;               # ☁️ Cloudy

    "rainshowers_day") ICON="🌦️" ;;      # 🌦️ Rain showers day
    "rainshowers_night") ICON="🌧️" ;;    # 🌧️ Rain showers night
    "heavyrainshowers_day") ICON="🌦️" ;;
    "heavyrainshowers_night") ICON="🌧️" ;;
    "lightrainshowers_day") ICON="🌦️" ;;
    "lightrainshowers_night") ICON="🌧️" ;;
    
    "rainshowersandthunder_day") ICON="⛈️" ;;   # ⛈️ Thunder + showers day
    "rainshowersandthunder_night") ICON="🌩️" ;; # 🌩️ Thunder + showers night

    "heavyrain") ICON="🌧️" ;;            # 🌧️ Heavy rain
    "heavyrainandthunder") ICON="⛈️" ;;  # ⛈️ Heavy rain + thunder
    "rain") ICON="🌧️" ;;                 # 🌧️ Rain
    "lightrain") ICON="🌧️" ;;            # 🌧️ Light rain
    "lightrainandthunder") ICON="⛈️" ;;  # ⛈️ Light rain + thunder
    "rainandthunder") ICON="⛈️" ;;       # ⛈️ Rain + thunder

    "sleet") ICON="🌨️" ;;                # 🌨️ Sleet
    "heavysleet") ICON="🌨️" ;;           # 🌨️ Heavy sleet
    "lightsleet") ICON="🌨️" ;;           # 🌨️ Light sleet
    "sleetandthunder") ICON="⛈️" ;;      # ⛈️ Sleet + thunder

    "snow") ICON="❄️" ;;                 # ❄️ Snow
    "heavysnow") ICON="🌨️" ;;            # 🌨️ Heavy snow
    "lightsnow") ICON="🌨️" ;;            # 🌨️ Light snow
    "snowandthunder") ICON="⛈️" ;;       # ⛈️ Snow + thunder
    "snowshowers_day") ICON="🌨️" ;;      # 🌨️ Snow showers day
    "snowshowers_night") ICON="❄️" ;;    # ❄️ Snow showers night

    "fog") ICON="🌫️" ;;                  # 🌫️ Fog

    *) ICON="❓" ;;                       # ❓ Unknown
esac

# Human-readable condition with day/night specific jokes
case "$CONDITION" in
    "clearsky_day")
       DESC="Clear sky"
        LINE="Perfect weather to regret not going outside earlier." ;;
    "clearsky_night")
       DESC="Clear night"
        LINE="Stars are out. Time to contemplate life choices." ;;
        
   "fair_day")
        DESC="Fair weather"
        LINE="Weather's cooperating. Suspiciously cooperative." ;;
   "fair_night")
        DESC="Fair night"
        LINE="Even the night is being reasonable. Weird." ;;
        
    "partlycloudy_day")
        DESC="Partly cloudy"
        LINE="Sun's playing peek-a-boo with commitment issues." ;;
    "partlycloudy_night")
        DESC="Partly cloudy night"
        LINE="Moon's got some cloud coverage. Privacy matters." ;;
        
    "cloudy")
        DESC="Cloudy"
        LINE="Sun called in sick. Again." ;;
        
    "rainshowers_day"|"heavyrainshowers_day"|"lightrainshowers_day")
       DESC="Rain showers"
        LINE="Quick showers. Nature's express wash cycle." ;;
    "rainshowers_night"|"heavyrainshowers_night"|"lightrainshowers_night")
       DESC="Night showers"
        LINE="Rain's working the night shift. Dedicated." ;;
        
    "rain"|"lightrain"|"heavyrain")
        DESC="Rain"
        LINE="Great day to remember you left the clothes out." ;;
        
    "rainandthunder"|"lightrainandthunder"|"heavyrainandthunder"|"rainshowersandthunder_day")
        DESC="Rain with thunder"
        LINE="Sky's having a tantrum with sound effects." ;;
    "rainshowersandthunder_night")
        DESC="Thundery night showers"
        LINE="Even storms need their beauty sleep schedule." ;;
        
    "sleet"|"lightsleet"|"heavysleet")
        DESC="Sleet"
        LINE="Weather can't decide. Classic indecisive behavior." ;;
    "sleetandthunder")
        DESC="Sleet with thunder"
        LINE="Confused weather with anger management issues." ;;
        
    "snow"|"lightsnow"|"heavysnow"|"snowshowers_day")
        DESC="Snow"
        LINE="Winter wonderland until you have to shovel it." ;;
    "snowshowers_night")
        DESC="Night snow"
        LINE="Silent snow at night. Even winter has manners." ;;
        
    "snowandthunder")
        DESC="Snow with thunder"
        LINE="Rare weather combo. Like finding a unicorn." ;;
        
    "fog")
        DESC="Fog"
        LINE="Visibility is a social construct today." ;;
        
    *)
        DESC="$CONDITION"
        LINE="Weather's keeping secrets again." ;;
esac

# Output simple JSON
printf '{"text": "%s %s°C", "tooltip": "%s - %s"}\n' "$ICON" "$TEMP" "$DESC" "$LINE"

