#!/usr/bin/env bash
set -euo pipefail

# Power/session menu for Hyprland (Wayland only).
# Actions: lock, log out, reset/reload, restart Waybar, suspend, reboot, shutdown.

CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
ROFI_THEME="$CONFIG_HOME/rofi/concorde.rasi"

ensure_hypr_env() {
  local uid runtime base sock sig newest_sock candidate display
  uid="$(id -u)"
  runtime="${XDG_RUNTIME_DIR:-/run/user/$uid}"
  [[ -d "$runtime" ]] || return 0
  export XDG_RUNTIME_DIR="$runtime"

  base="$runtime/hypr"
  if [[ -z "${HYPRLAND_INSTANCE_SIGNATURE:-}" && -d "$base" ]]; then
    newest_sock=""
    sig=""
    for sock in "$base"/*/.socket.sock; do
      [[ -S "$sock" ]] || continue
      if [[ -z "$newest_sock" || "$sock" -nt "$newest_sock" ]]; then
        newest_sock="$sock"
        sig="$(basename "$(dirname "$sock")")"
      fi
    done
    [[ -z "$sig" ]] || export HYPRLAND_INSTANCE_SIGNATURE="$sig"
  fi

  if [[ -z "${WAYLAND_DISPLAY:-}" || ! -S "$runtime/${WAYLAND_DISPLAY:-}" ]]; then
    display=""
    for sock in "$runtime"/wayland-*; do
      [[ -S "$sock" ]] || continue
      candidate="$(basename "$sock")"
      if [[ -z "$display" || "$candidate" > "$display" ]]; then
        display="$candidate"
      fi
    done
    [[ -z "$display" ]] || export WAYLAND_DISPLAY="$display"
  fi
}

notify() {
  local msg="$1"
  if command -v notify-send >/dev/null 2>&1; then
    notify-send -a "power-menu" "Power" "$msg" >/dev/null 2>&1 || true
  fi
}

menu() {
  local prompt="$1"
  shift

  if command -v rofi >/dev/null 2>&1; then
    local rofi_args=(-dmenu -i -no-custom -p "$prompt")
    [[ -f "$ROFI_THEME" ]] && rofi_args+=(-theme "$ROFI_THEME")
    printf '%s\n' "$@" | rofi "${rofi_args[@]}" \
      -theme-str 'window {width: 560px; padding: 12px;} listview {lines: 10; fixed-height: false; scrollbar: false; spacing: 3px;} element {padding: 9px 12px;} entry {placeholder: "Choose an action...";}' \
      2>/dev/null || true
    return 0
  fi

  if command -v wofi >/dev/null 2>&1; then
    printf '%s\n' "$@" | wofi --dmenu -i -p "$prompt" --width 560 --height 460 --lines 10 2>/dev/null || true
    return 0
  fi

  return 1
}

confirm() {
  local prompt="$1"
  local choice
  choice="$(menu "$prompt" "No - cancel" "Yes - continue")"
  [[ "$choice" == Yes* ]]
}

detach() {
  if command -v setsid >/dev/null 2>&1; then
    setsid "$@" >/dev/null 2>&1 </dev/null &
  else
    "$@" >/dev/null 2>&1 </dev/null &
  fi
  disown 2>/dev/null || true
}

ensure_hypr_env

choice="$(menu "Power" \
  "Lock screen" \
  "Log out (to login/lock screen)" \
  "Reset (reload Hyprland config)" \
  "Restart Waybar" \
  "Suspend" \
  "Reboot" \
  "Shut down" \
  "Cancel")"

[[ -n "$choice" && "$choice" != "Cancel" ]] || exit 0

case "$choice" in
  "Lock screen")
    if [[ -x "$CONFIG_HOME/hypr/scripts/lock-screen.sh" ]]; then
      detach bash "$CONFIG_HOME/hypr/scripts/lock-screen.sh"
    else
      notify "hyprlock is not installed or lock helper is missing."
    fi
    ;;
  "Log out (to login/lock screen)")
    if confirm "Log out of this Hyprland session?"; then
      hyprctl dispatch exit >/dev/null 2>&1 || notify "Could not log out via hyprctl."
    fi
    ;;
  "Reset (reload Hyprland config)")
    hyprctl reload >/dev/null 2>&1 || notify "Could not reload Hyprland config."
    ;;
  "Restart Waybar")
    pkill -x waybar >/dev/null 2>&1 || true
    sleep 0.2
    if [[ -x "$CONFIG_HOME/waybar/launch.sh" ]]; then
      detach bash "$CONFIG_HOME/waybar/launch.sh"
    elif command -v waybar >/dev/null 2>&1; then
      detach waybar
    fi
    ;;
  "Suspend")
    if confirm "Suspend the system?"; then
      systemctl suspend >/dev/null 2>&1 || notify "Could not suspend. Check logind permissions."
    fi
    ;;
  "Reboot")
    if confirm "Reboot the system?"; then
      systemctl reboot >/dev/null 2>&1 || notify "Could not reboot. Check logind permissions."
    fi
    ;;
  "Shut down")
    if confirm "Shut down the system?"; then
      systemctl poweroff >/dev/null 2>&1 || notify "Could not shut down. Check logind permissions."
    fi
    ;;
  *)
    notify "Unknown power action: $choice"
    ;;
esac
