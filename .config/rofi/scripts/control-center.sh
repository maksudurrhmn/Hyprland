#!/usr/bin/env bash

ROFI="$HOME/.config/rofi"
WALLPAPER="$ROFI/scripts/wallpaper.sh"
MODE_SCRIPT="$HOME/.config/matugen/scripts/set-mode"
CURRENT_MODE=$(cat "$HOME/.config/matugen/mode" 2>/dev/null)

show_menu() {
    local options
    options=$'󰀻  Applications\n󰸉  Wallpapers\n󰏘  Appearance\n󰐥  Power'

    local selected
    selected=$(printf '%s\n' "$options" | rofi \
        -dmenu \
        -i \
        -p "Control Center" \
        -theme "$ROFI/control-center.rasi")

    case "$selected" in
        *Applications)
            rofi -show drun
            ;;
        *Wallpapers)
            "$WALLPAPER"
            ;;
        *Appearance)
            appearance_menu
            ;;
        *Power)
            power_menu
            ;;
    esac
}

appearance_menu() {
    local selected
    selected=$(printf '%s\n' \
        "󰔎  Dark Mode" \
        "󰖨  Light Mode" \
        "Back" | rofi \
        -dmenu -i -p "Appearance" \
        -theme "$ROFI/control-center.rasi")

    case "$selected" in
        *"Dark Mode")
            "$MODE_SCRIPT" dark
            ;;
        *"Light Mode")
            "$MODE_SCRIPT" light
            ;;
        *Back)
            show_menu
            ;;
    esac
}

confirm_action() {
    local action="$1"
    local confirmation

    confirmation=$(printf 'No\nYes' | rofi \
        -dmenu \
        -i \
        -p "Confirm $action?" \
        -theme "$ROFI/control-center.rasi")

    [[ "$confirmation" == "Yes" ]]
}

power_menu() {
    local selected
    selected=$(printf '%s\n' \
        "󰌾  Lock" \
        "󰍃  Logout" \
        "󰤄  Suspend" \
        "󰜉  Reboot" \
        "󰐥  Shutdown" \
        "Back" | rofi \
        -dmenu -i -p "Power" \
        -theme "$ROFI/control-center.rasi")

        case "$selected" in
        *Lock)
            hyprlock
            ;;
        *Logout)
            confirm_action "Logout" && hyprctl dispatch exit
            ;;
        *Suspend)
            confirm_action "Suspend" && systemctl suspend
            ;;
        *Reboot)
            confirm_action "Reboot" && systemctl reboot
            ;;
        *Shutdown)
            confirm_action "Shutdown" && systemctl poweroff
            ;;
        *Back)
            show_menu
            ;;
    esac
}

show_menu