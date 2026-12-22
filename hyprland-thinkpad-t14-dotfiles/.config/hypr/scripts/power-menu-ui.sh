#!/usr/bin/env bash
set -euo pipefail

CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
ROFI_THEME="$CONFIG_HOME/rofi/concorde.rasi"

ensure_hypr_env() {
  local uid runtime base sig
  uid="$(id -u)"
  runtime="${XDG_RUNTIME_DIR:-/run/user/$uid}"
  export XDG_RUNTIME_DIR="$runtime"
  base="$runtime/hypr"
  sig=""
  if [[ -d "$base" ]]; then
    sig="$(find "$base" -maxdepth 1 -mindepth 1 -type d -printf '%T@ %f\n' 2>/dev/null | sort -nr | awk 'NR==1 {print $2}')"
  fi
  [[ -n "$sig" ]] && export HYPRLAND_INSTANCE_SIGNATURE="$sig"
}

confirm() {
  local label="$1"
  local choice
  choice="$(printf '%s\n' "Cancel" "Yes — $label" | rofi -dmenu -i -no-custom -p "$label" -theme "$ROFI_THEME" -theme-str 'window {width: 380px; padding: 14px;} listview {fixed-height: true; lines: 2; spacing: 4px; scrollbar: false;} element {padding: 9px 12px;}' 2>/dev/null || true)"
  [[ "$choice" == Yes* ]]
}

ensure_hypr_env
# Replaced Nerd Font PUA glyphs (which rendered as hex tofu boxes) with
# standard Unicode symbols that render cleanly in any monospace font.
choice="$(printf '%s\n' \
  "⏻  Shut down" \
  "↻  Reboot" \
  "☾  Suspend" \
  "⎋  Lock screen" \
  "⇥  Log out" \
  "⟳  Reset / reload Hyprland" \
  "⊞  Restart Waybar" \
  "✕  Cancel" \
  | rofi -dmenu -i -no-custom -p "Power" -theme "$ROFI_THEME" -theme-str 'window {width: 470px; padding: 16px;} listview {fixed-height: true; lines: 8; spacing: 4px; scrollbar: false;} element {padding: 10px 12px;} element selected.normal {text-color: #F4F2F2;} entry {placeholder: "Power options";}' 2>/dev/null || true)"

case "$choice" in
  *"Lock screen") bash "$CONFIG_HOME/hypr/scripts/lock-screen.sh" >/dev/null 2>&1 & disown 2>/dev/null || true ;;
  *"Log out")
    if confirm "Log out?"; then hyprctl dispatch exit >/dev/null 2>&1 || true; fi
    ;;
  *"Reset / reload"*) hyprctl reload >/dev/null 2>&1 || true ;;
  *"Restart Waybar")
    pkill -x waybar >/dev/null 2>&1 || true
    sleep 0.2
    setsid bash "$CONFIG_HOME/waybar/launch.sh" >/dev/null 2>&1 </dev/null &
    disown 2>/dev/null || true
    ;;
  *"Suspend")
    if confirm "Suspend?"; then systemctl suspend >/dev/null 2>&1 || true; fi
    ;;
  *"Reboot")
    if confirm "Reboot?"; then systemctl reboot >/dev/null 2>&1 || true; fi
    ;;
  *"Shut down")
    if confirm "Shut down?"; then systemctl poweroff >/dev/null 2>&1 || true; fi
    ;;
  *) exit 0 ;;
esac
