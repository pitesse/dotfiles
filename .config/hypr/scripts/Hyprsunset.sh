#!/bin/bash

# ps -C strictly looks for the executable name, ignoring our bash script
CURRENT_TEMP=$(ps -C hyprsunset -o args= | awk '{print $NF}' | head -n 1)

case "$1" in
    cycle)
        # Kill the old process first and wait a split second for it to clear
        killall hyprsunset 2>/dev/null
        sleep 0.1
        
        # Read the current temperature and step to the next one
        if [ -z "$CURRENT_TEMP" ] || [ "$CURRENT_TEMP" = "hyprsunset" ]; then
            hyprsunset -t 4500 &
        elif [ "$CURRENT_TEMP" = "4500" ]; then
            hyprsunset -t 4000 &
        elif [ "$CURRENT_TEMP" = "4000" ]; then
            hyprsunset -t 3000 &
        elif [ "$CURRENT_TEMP" = "3000" ]; then
            # Do nothing, leave it killed (OFF)
            :
        else
            # If it got stuck on a weird custom temperature, reset to Light
            hyprsunset -t 4500 &
        fi
        ;;
        
    status)
        # Report the exact icon to Waybar based on reality
        if [ -z "$CURRENT_TEMP" ] || [ "$CURRENT_TEMP" = "hyprsunset" ]; then
            echo '{"text":" ", "tooltip":"Night Mode: OFF"}'
        elif [ "$CURRENT_TEMP" = "4500" ]; then
            echo '{"text":"󰖔 ", "tooltip":"Night Mode: Light (4500K)"}'
        elif [ "$CURRENT_TEMP" = "4000" ]; then
            echo '{"text":" ", "tooltip":"Night Mode: Medium (4000K)"}'
        elif [ "$CURRENT_TEMP" = "3000" ]; then
            echo '{"text":"󰽥 ", "tooltip":"Night Mode: Strong (3000K)"}'
        else
            echo '{"text":" ", "tooltip":"Night Mode: Custom ('"$CURRENT_TEMP"'K)"}'
        fi
        ;;
esac