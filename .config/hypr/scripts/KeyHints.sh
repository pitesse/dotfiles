#!/usr/bin/env bash
set -euo pipefail

# Live-searchable Gruvbox Quick Cheat Sheet (Super + H)

if pidof rofi > /dev/null; then
  pkill rofi
  exit 0
fi

if pidof yad > /dev/null; then
  pkill yad
fi

ROFI_THEME="$HOME/.config/rofi/config-keybinds.rasi"
MSG="Type to filter shortcuts  •  ESC to close  •   = SUPER"

cat <<'EOF' | rofi -dmenu -i -matching fuzzy -config "$ROFI_THEME" -mesg "$MSG" >/dev/null || true
 + Enter                  │ Terminal                               │ kitty
 + Shift + Enter          │ DropDown Terminal                      │ Super+Q to close
 + D                      │ Application Launcher                   │ rofi drun
 + B                      │ Launch Browser                         │ Firefox
 + E                      │ File Manager                           │ Thunar
 + Q                      │ Close Active Window                    │ graceful close
 + Shift + Q              │ Kill Active Window                     │ force kill
 + Space                  │ Toggle Floating                        │ single window
 + Alt + Space            │ Toggle All Floating                    │ all windows
 + Shift + F              │ Fullscreen                             │ true fullscreen
 + Ctrl + F               │ Maximize Window                        │ fake fullscreen
 + Alt + M                │ Display & Waybar Manager               │ monitors, rotate, pin side WS
 + Left / Right           │ Prev / Next Workspace                  │ current monitor only (m-1/m+1)
 + Down                   │ New Empty Workspace                    │ current monitor (empty -m)
 + Tab / Shift + Tab      │ Cycle Workspaces                       │ current monitor
 + 1..8                   │ Jump to Main Workspaces                │ main monitor
 + 9 / 0                  │ Jump to Pinned Side Monitor            │ side monitor workspace
 + Shift + 1..0           │ Move Window to Workspace               │ follows window
 + Ctrl + 1..0            │ Move Window Silently                   │ stays on current WS
 + Ctrl + , / .           │ Move Workspace to Left / Right Monitor │ dual-monitor throw
 + U                      │ Toggle Scratchpad (Special WS)         │ show/hide special workspace
 + Shift + U              │ Send Window to Scratchpad              │ move to special workspace
 + Shift + S              │ Screenshot Region to Clipboard         │ grim + slurp → wl-copy
 + Alt + S                │ Screenshot Region to Disk              │ ~/Pictures/Screenshots
 + Shift + C              │ Screenshot + Annotate                  │ swappy
 + Alt + V                │ Clipboard Manager                      │ cliphist (rofi)
 + S                      │ Web Search                             │ rofi search
 + Alt + E                │ Emoji Picker                           │ rofi emoticons
 + A                      │ Desktop Overview                       │ quickshell overview
 + Shift + N              │ Notification Panel                     │ swaync center
 + W                      │ Choose Wallpaper                       │ wallpaper menu
 + Shift + W              │ Wallpaper Effects                      │ imagemagick + awww
Ctrl + Alt + W             │ Random Wallpaper                       │ awww
 + Ctrl + Alt + B         │ Hide / Show Waybar                     │ toggle waybar
 + Ctrl + B               │ Waybar Styles Menu                     │ rofi
 + Alt + B                │ Waybar Layout Menu                     │ rofi
 + Alt + R                │ Reload Waybar, SwayNC & Rofi           │ refresh UI
 + Alt + O                │ Toggle Blur                            │ normal / less blur
 + Ctrl + O               │ Toggle Opaque                          │ active window
 + Shift + G              │ Gamemode (Animations ON/OFF)           │ toggle
 + Shift + A              │ Animations Menu                        │ rofi
 + Alt + L                │ Toggle Dwindle / Master Layout         │ Hyprland layout
 + Alt + Scroll           │ Desktop Zoom                           │ magnifier
 + Shift + E              │ Hyprland Settings Menu                 │ quick settings
 + Shift + K              │ All Keybinds Parser                    │ rofi
Ctrl + Alt + L             │ Lock Screen                            │ hyprlock
Ctrl + Alt + P             │ Power Menu                             │ wlogout
Ctrl + Alt + Del           │ Exit Hyprland                          │ immediate exit
 + H                      │ This Searchable Cheat Sheet            │ rofi fuzzy search
EOF
