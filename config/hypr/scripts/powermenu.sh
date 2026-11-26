#!/usr/bin/env bash

# Options for the power menu
SHUTDOWN="⏻  Shutdown"
REBOOT="󰑓  Reboot"
SUSPEND="󰤄  Suspend"
LOCK="󰌾  Lock"
LOGOUT="󰍃  Logout"

OPTIONS="$SHUTDOWN\n$REBOOT\n$SUSPEND\n$LOCK\n$LOGOUT"

# Open fuzzel in dmenu mode
CHOICE=$(echo -e "$OPTIONS" | fuzzel --dmenu --lines=5 --width=18 --prompt="Power ❯ ")

case "$CHOICE" in
    *"Shutdown")
        systemctl poweroff
        ;;
    *"Reboot")
        systemctl reboot
        ;;
    *"Suspend")
        systemctl suspend
        ;;
    *"Lock")
        if command -v hyprlock >/dev/null 2>&1; then
            hyprlock --config "$HOME/.config/hypr/utilities/hyprlock.conf"
        fi
        ;;
    *"Logout")
        if command -v hyprshutdown >/dev/null 2>&1; then
            hyprshutdown
        else
            hyprctl dispatch 'hl.dsp.exit()'
        fi
        ;;
esac
