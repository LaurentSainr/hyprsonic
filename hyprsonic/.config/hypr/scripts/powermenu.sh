#!/usr/bin/env bash
c=$(printf '%s\n' "Lock" "Suspend" "Log out" "Restart" "Shut down" |
    rofi -dmenu -i -p "Power" -theme-str 'window {width: 300px;} listview {lines: 5;}') || exit 0
case "$c" in
  Lock) loginctl lock-session ;;
  Suspend) systemctl suspend ;;
  "Log out") hyprctl dispatch 'hl.dsp.exit()' ;;
  Restart) systemctl reboot ;;
  "Shut down") systemctl poweroff ;;
esac
