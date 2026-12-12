#!/bin/bash
# /* ---- 💫 https://github.com/JaKooLit 💫 ---- */  ##
# Scripts for volume controls for audio and mic (Gruvbox Edition)

sDIR="$HOME/.config/hypr/scripts"

# Get Volume
get_volume() {
    if [[ "$(pamixer --get-mute)" == "true" ]]; then
        echo "Muted"
        return
    fi

    local volume
    volume=$(pamixer --get-volume)
    if [[ "$volume" -eq 0 ]]; then
        echo "Muted"
    else
        echo "$volume %"
    fi
}

# Notify Volume Changes
notify_user() {
    local muted="$(pamixer --get-mute)"
    local level="$(pamixer --get-volume)"

    if [[ "$muted" == "true" || "$level" -eq 0 ]]; then
        notify-send -e -h string:x-canonical-private-synchronous:volume_notif \
            -h boolean:SWAYNC_BYPASS_DND:true -u low \
            "󰝟 Volume:" " Muted"
    else
        # Select appropriate volume wave icon based on level
        local icon="󰖀"
        if [[ "$level" -le 30 ]]; then icon="󰕿"; elif [[ "$level" -gt 60 ]]; then icon="󰕾"; fi

        notify-send -e -h int:value:"$level" -h string:x-canonical-private-synchronous:volume_notif \
            -h boolean:SWAYNC_BYPASS_DND:true -u low \
            "$icon Volume Level:" " ${level}%" &&
            "$sDIR/Sounds.sh" --volume
    fi
}

# Increase Volume
inc_volume() {
    if [ "$(pamixer --get-mute)" == "true" ]; then
        toggle_mute
    else
        pamixer -i "$1" --allow-boost --set-limit 150 && notify_user
    fi
}

# Decrease Volume
dec_volume() {
    if [ "$(pamixer --get-mute)" == "true" ]; then
        toggle_mute
    else
        pamixer -d "$1" && notify_user
    fi
}

# Toggle Mute
toggle_mute() {
    if [ "$(pamixer --get-mute)" == "false" ]; then
        pamixer -m && notify-send -e -u low -h boolean:SWAYNC_BYPASS_DND:true "󰝟 Volume:" " Muted"
    elif [ "$(pamixer --get-mute)" == "true" ]; then
        pamixer -u && notify-send -e -u low -h boolean:SWAYNC_BYPASS_DND:true "󰕾 Volume:" " Switched ON"
    fi
}

# Toggle Mic
toggle_mic() {
    if [ "$(pamixer --default-source --get-mute)" == "false" ]; then
        pamixer --default-source -m && notify-send -e -u low -h boolean:SWAYNC_BYPASS_DND:true "󰍭 Microphone:" " Switched OFF"
    elif [ "$(pamixer --default-source --get-mute)" == "true" ]; then
        pamixer --default-source -u && notify-send -e -u low -h boolean:SWAYNC_BYPASS_DND:true "󰍬 Microphone:" " Switched ON"
    fi
}

# Notify for Microphone
notify_mic_user() {
    local muted="$(pamixer --default-source --get-mute)"
    local level="$(pamixer --default-source --get-volume)"

    if [[ "$muted" == "true" || "$level" -eq 0 ]]; then
        notify-send -e -h "string:x-canonical-private-synchronous:volume_notif" \
            -h boolean:SWAYNC_BYPASS_DND:true -u low \
            "󰍭 Mic Level:" " Muted"
    else
        notify-send -e -h int:value:"$level" -h "string:x-canonical-private-synchronous:volume_notif" \
            -h boolean:SWAYNC_BYPASS_DND:true -u low \
            "󰍬 Mic Level:" " ${level}%"
    fi
}

# Increase MIC Volume
inc_mic_volume() {
    if [ "$(pamixer --default-source --get-mute)" == "true" ]; then
        toggle_mic
    else
        pamixer --default-source -i 5 && notify_mic_user
    fi
}

# Decrease MIC Volume
dec_mic_volume() {
    if [ "$(pamixer --default-source --get-mute)" == "true" ]; then
        toggle_mic
    else
        pamixer --default-source -d 5 && notify_mic_user
    fi
}

# Execute accordingly
case "$1" in
"--get") get_volume ;;
"--inc") inc_volume 5 ;;
"--inc-precise") inc_volume 1 ;;
"--dec") dec_volume 5 ;;
"--dec-precise") dec_volume 1 ;;
"--toggle") toggle_mute ;;
"--toggle-mic") toggle_mic ;;
"--mic-inc") inc_mic_volume ;;
"--mic-dec") dec_mic_volume ;;
*) get_volume ;;
esac