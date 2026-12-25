#!/usr/bin/env bash
# Dropdown power menu (invoked by clicking the powermenu module in polybar).
# Shows a small rofi popup anchored below the bar at the top-right corner.

choice=$(printf '%s\n' "Poweroff" "Reboot" "Logout" | rofi -dmenu -i -p "Power" -font "monospace 11" -theme-str '
window {
    location: northeast;
    anchor: northeast;
    y-offset: 44px;
    width: 180px;
    background-color: #282A2E;
    border-radius: 10px;
}
mainbox {
    background-color: transparent;
    padding: 6px;
}
inputbar {
    enabled: false;
}
prompt {
    background-color: transparent;
    text-color: #F0C674;
}
entry {
    background-color: transparent;
    text-color: #C5C8C6;
}
listview {
    background-color: transparent;
    lines: 3;
    scrollbar: false;
}
element {
    text-color: #C5C8C6;
    padding: 6px 10px;
    border-radius: 6px;
}
element selected {
    background-color: #F0C674;
    text-color: #282A2E;
}
')

case "$choice" in
    Poweroff) systemctl poweroff ;;
    Reboot) systemctl reboot ;;
    Logout) i3-msg exit ;;
esac
