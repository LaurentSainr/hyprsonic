#!/usr/bin/env bash
set -euo pipefail

CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
GRID_THEME="$CONFIG_HOME/hypr/scripts/control-center-grid.rasi"
LOG_FILE="/tmp/control-center.log"
wifi_status() {
  if command -v nmcli >/dev/null 2>&1; then
    radio="$(timeout 0.6 nmcli -t -f WIFI radio 2>/dev/null || true)"
    [[ "$radio" == enabled ]] || { printf 'Off'; return; }
    ssid="$(timeout 0.6 nmcli -t -f DEVICE,TYPE,STATE,CONNECTION device status 2>/dev/null | awk -F: '$2=="wifi" && $3=="connected" {print $4; exit}')"
    [[ -n "$ssid" ]] && printf 'On · %s' "$ssid" || printf 'On'
  else
    printf 'Unavailable'
  fi
}

bluetooth_status() {
  if command -v bluetoothctl >/dev/null 2>&1; then
    state="$(timeout 0.6 bluetoothctl show 2>/dev/null | awk '/Powered:/ {print $2; exit}')"
    [[ "$state" == yes ]] && printf 'On' || printf 'Off'
  else
    printf 'Unavailable'
  fi
}

brightness_value() {
  if command -v brightnessctl >/dev/null 2>&1; then
    brightnessctl -m 2>/dev/null | awk -F, 'NR==1 {gsub("%", "", $4); print $4}'
  else
    printf '50'
  fi
}

volume_value() {
  if command -v wpctl >/dev/null 2>&1; then
    wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null | awk '/Volume:/ {gsub("\\.", "", $2); print int($2*100)}'
  elif command -v pactl >/dev/null 2>&1; then
    pactl get-sink-volume @DEFAULT_SINK@ 2>/dev/null | awk 'match($0,/([0-9]+)%/,a){print a[1]; exit}'
  else
    printf '50'
  fi
}

slider() {
  local kind="$1" title="$2" current="$3"
  local choice
  choice="$(printf '%s\n' 0% 10% 20% 30% 40% 50% 60% 70% 80% 90% 100% | rofi -dmenu -i -no-custom -p "$title · $current%" -theme "$GRID_THEME" 2>/dev/null || true)"
  [[ -n "$choice" ]] || return 0
  value="${choice%%%}"
  if [[ "$kind" == volume ]]; then
    if command -v wpctl >/dev/null 2>&1; then
      wpctl set-volume @DEFAULT_AUDIO_SINK@ "$value%" >/dev/null 2>&1 || true
    elif command -v pactl >/dev/null 2>&1; then
      pactl set-sink-volume @DEFAULT_SINK@ "$value%" >/dev/null 2>&1 || true
    fi
  else
    command -v brightnessctl >/dev/null 2>&1 && brightnessctl set "$value%" >/dev/null 2>&1 || true
  fi
}

wifi="$(wifi_status)"
bluetooth="$(bluetooth_status)"
brightness="$(brightness_value)"
volume="$(volume_value)"

choice="$(printf '%s\n' \
  "󰖩  Wi-Fi · $wifi" \
  "󰂯  Bluetooth · $bluetooth" \
  "󰀝  Airplane Mode · Off" \
  "󰒲  Do Not Disturb · Off" \
  "󰃞  Keyboard Brightness" \
  "󰍺  Wireless Display" \
  "󰍹  Display · $brightness%" \
  "󰓃  Sound · $volume%" \
  "󰐥  Power Menu" \
  | rofi -dmenu -i -no-custom -p "" -theme "$GRID_THEME" 2>>"$LOG_FILE" || true)"

case "$choice" in
  *"Wi-Fi"*)
    if [[ -x "$CONFIG_HOME/hypr/scripts/network-menu.sh" ]]; then
      exec bash "$CONFIG_HOME/hypr/scripts/network-menu.sh"
    elif command -v nmcli >/dev/null 2>&1; then
      radio="$(timeout 0.6 nmcli -t -f WIFI radio 2>>"$LOG_FILE" || true)"
      [[ "$radio" == enabled ]] && nmcli radio wifi off >/dev/null 2>&1 || nmcli radio wifi on >/dev/null 2>&1 || true
    fi
    ;;
  *"Bluetooth"*)
    if command -v bluetoothctl >/dev/null 2>&1; then
      state="$(bluetooth_status)"
      [[ "$state" == On ]] && bluetoothctl power off >/dev/null 2>&1 || bluetoothctl power on >/dev/null 2>&1 || true
    fi
    ;;
  *"Airplane Mode"*)
    if command -v nmcli >/dev/null 2>&1; then nmcli networking off >/dev/null 2>&1 || true; fi
    ;;
  *"Do Not Disturb"*)
    command -v dunstctl >/dev/null 2>&1 && dunstctl set-paused toggle >/dev/null 2>&1 || true
    ;;
  *"Keyboard Brightness"*) slider brightness "Keyboard Brightness" "$brightness" ;;
  *"Wireless Display"*) exec bash "$CONFIG_HOME/hypr/scripts/toggle-opacity.sh" ;;
  *"Display"*) slider brightness "Display" "$brightness" ;;
  *"Sound"*) slider volume "Sound" "$volume" ;;
  *"Power Menu") exec bash "$CONFIG_HOME/hypr/scripts/power-menu-ui.sh" ;;
  *) exit 0 ;;
esac
