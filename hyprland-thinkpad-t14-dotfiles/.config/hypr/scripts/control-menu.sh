#!/usr/bin/env bash
set -euo pipefail

CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
ROFI_THEME="$CONFIG_HOME/rofi/concorde.rasi"

menu_cmd() {
  local prompt="$1"
  shift
  if command -v rofi >/dev/null 2>&1; then
    local rofi_args=(-dmenu -i -no-custom -p "$prompt" -lines 12)
    [[ -f "$ROFI_THEME" ]] && rofi_args+=(-theme "$ROFI_THEME")
    printf '%s\n' "$@" | rofi "${rofi_args[@]}" \
      -theme-str 'window {width: 620px;} listview {fixed-height: true; lines: 12; spacing: 3px; scrollbar: false;} element {padding: 7px 10px;}' \
      2>/dev/null || true
  elif command -v wofi >/dev/null 2>&1; then
    printf '%s\n' "$@" | wofi --dmenu -i -p "$prompt" --width 620 --height 460 --lines 12 2>/dev/null || true
  fi
}

choice="$(menu_cmd "Control" \
  "Theme — cycle dark/light/auto" \
  "Theme — automatic" \
  "Screenshot — region" \
  "Screenshot — full screen" \
  "Volume — mute/unmute" \
  "Microphone — mute/unmute" \
  "Brightness — up" \
  "Brightness — down" \
  "Power menu")"

case "$choice" in
  "Theme — cycle dark/light/auto") exec bash "$CONFIG_HOME/hypr/scripts/theme-cycle.sh" keep ;;
  "Theme — automatic") exec bash "$CONFIG_HOME/hypr/scripts/theme-sync.sh" auto ;;
  "Screenshot — region") exec bash "$CONFIG_HOME/hypr/scripts/screenshot.sh" region ;;
  "Screenshot — full screen") exec bash "$CONFIG_HOME/hypr/scripts/screenshot.sh" full ;;
  "Volume — mute/unmute") exec bash "$CONFIG_HOME/hypr/scripts/volume.sh" mute ;;
  "Microphone — mute/unmute") exec bash "$CONFIG_HOME/hypr/scripts/volume.sh" mic-mute ;;
  "Brightness — up") exec bash "$CONFIG_HOME/hypr/scripts/brightness.sh" up ;;
  "Brightness — down") exec bash "$CONFIG_HOME/hypr/scripts/brightness.sh" down ;;
  "Power menu") exec bash "$CONFIG_HOME/hypr/scripts/power-menu.sh" ;;
  *) exit 0 ;;
esac
