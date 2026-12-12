#!/usr/bin/env bash
set -euo pipefail

# Gruvbox Display, Orientation, Waybar & Pinned-Workspace Manager for Hyprland

MONITORS_CONF="$HOME/.config/hypr/monitors.conf"
WORKSPACES_CONF="$HOME/.config/hypr/workspaces.conf"
WAYBAR_CFG="$HOME/.config/waybar/configs/[TOP] Default"

rofi_menu() {
    rofi -dmenu -i -p "$1"
}

notify() {
    command -v notify-send >/dev/null 2>&1 && notify-send -u low "Display Manager" "$1" || true
}

reload_waybar() {
    pkill waybar 2>/dev/null || true
    sleep 0.2
    nohup waybar >/dev/null 2>&1 &
}

set_waybar_output() {
    local target="$1" # monitor name or "ALL"
    python3 - "$WAYBAR_CFG" "$target" <<'PY'
import re, sys
path, target = sys.argv[1], sys.argv[2]
text = open(path).read()
if target == "ALL":
    text = re.sub(r'^(\s*)"output"\s*:\s*"[^"]*"\s*,', r'\1// "output": "DP-1",', text, count=1, flags=re.M)
else:
    if re.search(r'^\s*(?://\s*)?"output"\s*:', text, flags=re.M):
        text = re.sub(
            r'^(\s*)(?://\s*)?"output"\s*:\s*"[^"]*"\s*,',
            rf'\1"output": "{target}",',
            text,
            count=1,
            flags=re.M,
        )
    else:
        text = re.sub(r'(\{\s*\n)', rf'\1        "output": "{target}",\n', text, count=1)
open(path, "w").write(text)
PY
    reload_waybar
}

list_all_monitors() {
    python3 - "$(hyprctl monitors all -j)" <<'PY'
import sys, json
for m in json.loads(sys.argv[1]):
    status = "OFF" if m.get("disabled") else "ON "
    if m.get("disabled"):
        res = "disabled"
    else:
        res = f"{m['width']}x{m['height']}@{m['refreshRate']:.0f}Hz"
    desc = m.get("description", "")
    print(f"[{status}] {m['name']}  ({res}) — {desc}")
PY
}

list_enabled_monitors() {
    python3 - "$(hyprctl monitors -j)" <<'PY'
import sys, json
for m in json.loads(sys.argv[1]):
    if not m.get("disabled"):
        print(f"{m['name']}  ({m['width']}x{m['height']}@{m['refreshRate']:.0f}Hz)")
PY
}

list_rotatable_monitors() {
    python3 - "$(hyprctl monitors -j)" <<'PY'
import sys, json
tmap = {0: "0° Landscape", 1: "90° Portrait", 2: "180° Inverted", 3: "270° Portrait"}
for m in json.loads(sys.argv[1]):
    if not m.get("disabled"):
        t = tmap.get(m.get("transform", 0), "0°")
        print(f"{m['name']}  ({t})")
PY
}

apply_main_and_pinned_workspaces() {
    local main_mon="$1"
    mapfile -t enabled_mons < <(
        python3 - "$(hyprctl monitors -j)" <<'PY'
import sys, json
for m in json.loads(sys.argv[1]):
    if not m.get("disabled"):
        print(m["name"])
PY
    )

    {
        echo "# Managed by DisplayManager.sh — Main: $main_mon"
        echo "workspace=1,monitor:$main_mon,default:true"
        for ws in 2 3 4 5 6 7 8; do
            echo "workspace=$ws,monitor:$main_mon"
        done

        local side_ws=9
        for m in "${enabled_mons[@]}"; do
            if [[ "$m" != "$main_mon" ]]; then
                echo "workspace=$side_ws,monitor:$m,default:true,persistent:true"
                side_ws=$((side_ws + 1))
            fi
        done
    } > "$WORKSPACES_CONF"

    set_waybar_output "$main_mon"
    hyprctl reload >/dev/null 2>&1 || true

    local side_count=$(( ${#enabled_mons[@]} - 1 ))
    if (( side_count > 0 )); then
        notify "Main: $main_mon (Waybar + WS 1-8) | $side_count side monitor(s) pinned (WS 9+)"
    else
        notify "Main: $main_mon (Waybar + WS 1-8)"
    fi
}

toggle_monitor_menu() {
    local choice
    choice=$(list_all_monitors | rofi_menu "Toggle Monitor") || return 0
    [[ -z "$choice" ]] && return 0

    local mon
    mon=$(awk '{print $2}' <<< "$choice")
    local is_off=false
    [[ "$choice" == "[OFF]"* ]] && is_off=true

    python3 - "$MONITORS_CONF" "$mon" "$is_off" <<'PY'
import os, re, sys
path, mon, is_off = sys.argv[1], sys.argv[2], sys.argv[3] == "true"
lines = open(path).read().splitlines() if os.path.exists(path) else []
new_line = f"monitor={mon},preferred,auto,1" if is_off else f"monitor={mon},disable"
found = False
out = []
for line in lines:
    if re.match(rf"^\s*monitor\s*=\s*{re.escape(mon)}\s*,", line):
        out.append(new_line)
        found = True
    else:
        out.append(line)
if not found:
    out.append(new_line)
open(path, "w").write("\n".join(out) + "\n")
PY

    hyprctl reload >/dev/null 2>&1 || true
    sleep 0.4
    if $is_off; then
        notify "Enabled $mon (use Visual Layout to fine-tune position/scale)"
    else
        notify "Disabled $mon"
    fi
}

rotate_monitor_menu() {
    local mon
    mon=$(list_rotatable_monitors | rofi_menu "Rotate Monitor") || return 0
    [[ -z "$mon" ]] && return 0
    mon=$(awk '{print $1}' <<< "$mon")

    local rot
    rot=$(printf "0  Landscape (Normal)\n1  Portrait (90°)\n2  Inverted (180°)\n3  Portrait Flipped (270°)\n" | rofi_menu "Orientation ($mon)") || return 0
    [[ -z "$rot" ]] && return 0
    local transform
    transform=$(awk '{print $1}' <<< "$rot")

    python3 - "$MONITORS_CONF" "$mon" "$transform" <<'PY'
import os, re, sys
path, mon, tr = sys.argv[1], sys.argv[2], sys.argv[3]
lines = open(path).read().splitlines() if os.path.exists(path) else []
found = False
out = []
for line in lines:
    if re.match(rf"^\s*monitor\s*=\s*{re.escape(mon)}\s*,", line) and "disable" not in line:
        line = re.sub(r",\s*transform\s*,\s*\d+", "", line)
        if tr != "0":
            line = f"{line},transform,{tr}"
        out.append(line)
        found = True
    else:
        out.append(line)
if not found:
    out.append(f"monitor={mon},preferred,auto,1" + (f",transform,{tr}" if tr != "0" else ""))
open(path, "w").write("\n".join(out) + "\n")
PY

    hyprctl reload >/dev/null 2>&1 || true
    notify "Rotated $mon (transform=$transform)"
}

main_monitor_menu() {
    local mon
    mon=$(list_enabled_monitors | rofi_menu "Main Monitor") || return 0
    [[ -z "$mon" ]] && return 0
    mon=$(awk '{print $1}' <<< "$mon")
    apply_main_and_pinned_workspaces "$mon"
}

waybar_monitor_menu() {
    local choice
    choice=$({ list_enabled_monitors; echo "ALL  (Show Waybar on all monitors)"; } | rofi_menu "Waybar Monitor") || return 0
    [[ -z "$choice" ]] && return 0
    local target
    target=$(awk '{print $1}' <<< "$choice")
    set_waybar_output "$target"
    notify "Waybar moved to: $target"
}

# Allow --test flag for non-interactive verification
if [[ "${1:-}" == "--test" ]]; then
    echo "--- ALL ---"; list_all_monitors
    echo "--- ENABLED ---"; list_enabled_monitors
    echo "--- ROTATABLE ---"; list_rotatable_monitors
    exit 0
fi

# Main menu
CHOICE=$(cat <<'EOF' | rofi_menu "Displays"
󰍹  Visual Layout & Scale (nwg-displays)
󰍺  Set Main Monitor (Waybar + Pin Side Monitors)
󰹑  Enable / Disable Monitor
󰑓  Rotate Monitor (0° / 90° / 180° / 270°)
󰌌  Move Waybar Only (Specific / All Monitors)
EOF
) || exit 0

case "$CHOICE" in
    *"nwg-displays"*)
        nwg-displays
        hyprctl reload >/dev/null 2>&1 || true
        ;;
    *"Set Main Monitor"*)
        main_monitor_menu
        ;;
    *"Enable / Disable"*)
        toggle_monitor_menu
        ;;
    *"Rotate Monitor"*)
        rotate_monitor_menu
        ;;
    *"Move Waybar"*)
        waybar_monitor_menu
        ;;
esac
