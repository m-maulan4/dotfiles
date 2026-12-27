#!/usr/bin/env bash

CONFIG="$HOME/.config/polybar/colors.ini"
PRIMARY=$(awk -F' *= *' '/^primary/{print $2}' "$CONFIG")
ALERT=$(awk -F' *= *' '/^alert/{print $2}' "$CONFIG")

BAT="${BAT_PATH:-/sys/class/power_supply/BAT0}"
CAP=$(cat "$BAT/capacity" 2>/dev/null)
STATUS=$(cat "$BAT/status" 2>/dev/null)
SCREENSHOT="$HOME/.cache/i3-screenshot-success"
NOW=$(date +%s%N)
SCREENSHOT_TIME=$(cat "$SCREENSHOT" 2>/dev/null)

if [[ $CAP =~ ^[0-9]+$ ]] && (( CAP < 20 )) && [[ $STATUS != Charging && $STATUS != Full ]]; then
    BLINK=$ALERT
    (( $(date +%s) % 2 == 0 )) && BLINK=$PRIMARY
    echo "%{F${BLINK}} Baterai low ${CAP}%%{F-}"
elif [[ $SCREENSHOT_TIME =~ ^[0-9]+$ ]] && (( NOW - SCREENSHOT_TIME < 3000000000 )); then
    echo "%{F${PRIMARY}}Screenshot saved%{F-}"
else
    echo "%{F${PRIMARY}}$(date '+%a %d %b %H:%M')%{F-}"
fi
