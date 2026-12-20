#!/usr/bin/env bash
# Started once by hyprland.lua. Picks the theme for the current sun position, launches the
# desktop components, then keeps running to flip light/dark at sunrise and sunset.
S="$HOME/.config/hypr/scripts"
# location + theme mode can be changed in Hyprsonic Settings, so re-read them each time
sun() { . "$HOME/.config/hypr/location.conf"; python3 "$S/sun.py" "$LAT" "$LON" 2>/dev/null || echo dark; }
target() {
  case "$(cat "$HOME/.config/hypr/theme-mode" 2>/dev/null)" in
    light) echo light ;;
    dark)  echo dark ;;
    *)     sun ;;
  esac
}

mode=$(target)
"$S/theme.sh" "$mode" --boot

dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP 2>/dev/null
systemctl --user start hyprpolkitagent 2>/dev/null &
pgrep -x swaync   >/dev/null || swaync &
pgrep -x waybar   >/dev/null || waybar &
pgrep -x hypridle >/dev/null || hypridle &
pgrep -x nm-applet >/dev/null || nm-applet --indicator &
wl-paste --type text  --watch cliphist store &
wl-paste --type image --watch cliphist store &

last=$mode
while sleep 60; do
  now=$(target)
  if [ "$now" != "$last" ]; then "$S/theme.sh" "$now"; last=$now; fi
done
