#!/usr/bin/env bash
set -euo pipefail

CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
ROFI_THEME="$CONFIG_HOME/rofi/concorde.rasi"

wifi_status() {
  if ! command -v nmcli >/dev/null 2>&1; then
    printf 'Unavailable'
    return
  fi
  local radio connection
  radio="$(nmcli -t -f WIFI radio 2>/dev/null || printf 'unknown')"
  if [[ "$radio" != "enabled" ]]; then
    printf 'Off'
    return
  fi
  connection="$(nmcli -t -f DEVICE,TYPE,STATE,CONNECTION device status 2>/dev/null | awk -F: '$2 == "wifi" && $3 == "connected" {print $4; exit}')"
  if [[ -n "$connection" ]]; then
    printf 'Connected: %s' "${connection:0:24}"
  else
    printf 'On · not connected'
  fi
}

bluetooth_status() {
  if ! command -v bluetoothctl >/dev/null 2>&1; then
    printf 'Unavailable'
    return
  fi
  local state
  state="$(bluetoothctl show 2>/dev/null | awk '/Powered:/ {print $2; exit}')"
  case "$state" in
    yes) printf 'On' ;;
    no) printf 'Off' ;;
    *) printf 'Unavailable' ;;
  esac
}

recent_notifications() {
  command -v dunstctl >/dev/null 2>&1 || return 0
  command -v jq >/dev/null 2>&1 || return 0
  local json
  json="$(dunstctl history 2>/dev/null || true)"
  [[ -n "$json" ]] || return 0
  printf '%s' "$json" | jq -r '
    [ .data[0][]? |
      {id: ((.id.data // "0" | tostring) | tonumber? // 0),
       app: (.appname.data // .appname // "App" | tostring),
       summary: (.summary.data // .summary // "" | tostring),
       body: (.body.data // .body // "" | tostring)}
      | .app |= gsub("[\\r\\n\\t]+"; " ")
      | .summary |= gsub("[\\r\\n\\t]+"; " ")
      | .body |= gsub("[\\r\\n\\t]+"; " ")
      | select(.summary != "")
      | . + {line: ("• " + .app + ": " + .summary + (if .body == "" then "" else " — " + .body end))}
    ] | sort_by(.id) | reverse | .[:3][] | .line[0:105]
  ' 2>/dev/null || true
}

menu() {
  local prompt="$1"
  shift
  if command -v rofi >/dev/null 2>&1; then
    local rofi_args=(-dmenu -i -no-custom -p "$prompt" -location 2 -xoffset 8 -yoffset 36 -lines 12)
    [[ -f "$ROFI_THEME" ]] && rofi_args+=(-theme "$ROFI_THEME")
    printf '%s\n' "$@" | rofi "${rofi_args[@]}" \
      -theme-str 'window {width: 390px; padding: 10px;} listview {fixed-height: true; lines: 12; spacing: 2px; scrollbar: false;} element {padding: 7px 9px;} entry {placeholder: "Control Center";}' \
      2>/dev/null || true
  elif command -v wofi >/dev/null 2>&1; then
    printf '%s\n' "$@" | wofi --dmenu -i -p "$prompt" --location top_right --xoffset 8 --yoffset 36 --width 390 --height 480 --lines 12 2>/dev/null || true
  fi
}

wifi="$(wifi_status)"
bt="$(bluetooth_status)"
notifications_text="$(recent_notifications)"
items=("Wi-Fi  ·  $wifi" "Toggle Wi-Fi" "Bluetooth  ·  $bt" "Toggle Bluetooth" "──────── Recent notifications ────────")
if [[ -n "$notifications_text" ]]; then
  while IFS= read -r notification; do
    [[ -z "$notification" ]] || items+=("$notification")
  done <<<"$notifications_text"
else
  items+=("No recent notifications")
fi
items+=("──────── Quick controls ────────" "Toggle theme" "Mute / unmute audio" "Toggle opacity")

choice="$(menu "Control Center" "${items[@]}")"
case "$choice" in
  "Toggle Wi-Fi")
    if command -v nmcli >/dev/null 2>&1; then
      state="$(nmcli -t -f WIFI radio 2>/dev/null || true)"
      if [[ "$state" == "enabled" ]]; then nmcli radio wifi off; else nmcli radio wifi on; fi
    fi
    ;;
  "Toggle Bluetooth")
    if command -v bluetoothctl >/dev/null 2>&1; then
      if [[ "$(bluetooth_status)" == "On" ]]; then bluetoothctl power off; else bluetoothctl power on; fi
    fi
    ;;
  "Toggle theme")
    exec bash "$CONFIG_HOME/hypr/scripts/theme-cycle.sh" restart
    ;;
  "Mute / unmute audio")
    exec bash "$CONFIG_HOME/hypr/scripts/volume.sh" mute
    ;;
  "Toggle opacity")
    exec bash "$CONFIG_HOME/hypr/scripts/toggle-opacity.sh"
    ;;
  *)
    exit 0
    ;;
esac
