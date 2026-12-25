#!/usr/bin/env bash

# Dropdown power menu for Polybar
# Rofi popup anchored below the bar at the top-right corner.

choice=$(printf '%s\n' "Poweroff" "Reboot" "Logout" | rofi -dmenu -i -p "Power" \
    -me-select-entry '' \
    -me-accept-entry 'MousePrimary' \
    -hover-select \
    -theme-str '
        window {
            location: northeast;
            anchor: northeast;
            y-offset: 44px;
            width: 180px;
        }
        inputbar {
            enabled: false;
        }
        listview {
            lines: 3;
            scrollbar: false;
        }
    ')

# Handle selection
case "$choice" in
    Poweroff)
        systemctl poweroff
        ;;
    Reboot)
        systemctl reboot
        ;;
    Logout)
        i3-msg exit
        ;;
    *)
        exit 0
        ;;
esac
