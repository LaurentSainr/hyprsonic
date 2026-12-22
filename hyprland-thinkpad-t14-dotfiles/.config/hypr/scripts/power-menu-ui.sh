#!/usr/bin/env bash
set -euo pipefail

CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
ROFI_THEME="${CONFIG_HOME}/rofi/concorde.rasi"
LOG_FILE="/tmp/power-menu.log"

ICON_SHUTDOWN=$'\u23fb'
ICON_REBOOT=$'\u21bb'
ICON_SUSPEND=$'\u23fe'
ICON_LOCK=$'\U0001f512'
ICON_LOGOUT=$'\u21b6'
ICON_RELOAD=$'\u27f3'
ICON_WAYBAR=$'\u2699'
ICON_CANCEL=$'\u2715'

OPT_SHUTDOWN="${ICON_SHUTDOWN}  Shut down"
OPT_REBOOT="${ICON_REBOOT}  Reboot"
OPT_SUSPEND="${ICON_SUSPEND}  Suspend"
OPT_LOCK="${ICON_LOCK}  Lock screen"
OPT_LOGOUT="${ICON_LOGOUT}  Log out"
OPT_RELOAD="${ICON_RELOAD}  Reset / reload Hyprland"
OPT_WAYBAR="${ICON_WAYBAR}  Restart Waybar"
OPT_CANCEL="${ICON_CANCEL}  Cancel"

ensure_hypr_env() {
  local uid
  local runtime
  local base
  local sig
  uid="$(id -u)"
  runtime="${XDG_RUNTIME_DIR:-/run/user/${uid}}"
  export XDG_RUNTIME_DIR="$runtime"
  base="${runtime}/hypr"
  if [[ -d "$base" ]]; then
    sig="$(find "$base" -maxdepth 1 -type d -printf '%T@ %f\n' 2>>"$LOG_FILE" | sort -nr | awk 'NR==1{print $2}')"
    if [[ -n "$sig" ]]; then
      export HYPRLAND_INSTANCE_SIGNATURE="$sig"
    fi
  fi
}

confirm() {
  local label="$1"
  local choice
  choice="$(printf '%s\n' "${ICON_CANCEL}  Cancel" "${ICON_RELOAD}  Yes - ${label}" | rofi -dmenu -i -no-custom -p "$label" -theme "$ROFI_THEME" -theme-str 'window {width: 380px; padding: 14px;} listview {fixed-height: true; lines: 2; spacing: 4px; scrollbar: false;} element {padding: 10px 12px;}' 2>>"$LOG_FILE" || true)"
  [[ "$choice" == "${ICON_RELOAD}  Yes - ${label}" ]]
}

ensure_hypr_env
choice="$(printf '%s\n' \
  "$OPT_SHUTDOWN" \
  "$OPT_REBOOT" \
  "$OPT_SUSPEND" \
  "$OPT_LOCK" \
  "$OPT_LOGOUT" \
  "$OPT_RELOAD" \
  "$OPT_WAYBAR" \
  "$OPT_CANCEL" \
  | rofi -dmenu -i -no-custom -p "Power" -theme "$ROFI_THEME" -theme-str 'window {width: 470px; padding: 16px;} listview {fixed-height: true; lines: 8; spacing: 4px; scrollbar: false;} element {padding: 10px 12px;} element selected.normal {text-color: #650A0B;} entry {placeholder: "Power options";}' 2>>"$LOG_FILE" || true)"

case "$choice" in
  "$OPT_LOCK")
    bash "${CONFIG_HOME}/hypr/scripts/lock-screen.sh" >>"$LOG_FILE" 2>&1 &
    disown 2>>"$LOG_FILE" || true
    ;;
  "$OPT_LOGOUT")
    if confirm "Log out"; then
      hyprctl dispatch exit >>"$LOG_FILE" 2>&1 || true
    fi
    ;;
  "$OPT_RELOAD")
    hyprctl reload >>"$LOG_FILE" 2>&1 || true
    ;;
  "$OPT_WAYBAR")
    pkill -x waybar >>"$LOG_FILE" 2>&1 || true
    sleep 0.2
    setsid bash "${CONFIG_HOME}/waybar/launch.sh" >>"$LOG_FILE" 2>&1 < /dev/null &
    ;;
  "$OPT_SUSPEND")
    if confirm "Suspend"; then
      systemctl suspend >>"$LOG_FILE" 2>&1 || true
    fi
    ;;
  "$OPT_REBOOT")
    if confirm "Reboot"; then
      systemctl reboot >>"$LOG_FILE" 2>&1 || true
    fi
    ;;
  "$OPT_SHUTDOWN")
    if confirm "Shut down"; then
      systemctl poweroff >>"$LOG_FILE" 2>&1 || true
    fi
    ;;
  *)
    exit 0
    ;;
esac
