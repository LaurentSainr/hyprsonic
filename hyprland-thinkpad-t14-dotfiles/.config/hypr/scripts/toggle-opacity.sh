#!/usr/bin/env bash
set -euo pipefail

# Toggle Hyprland opacity and keep the active-workspace Waybar highlight in sync.
CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"
state_file="$CACHE_HOME/hypr/opacity-state"
mkdir -p "$(dirname "$state_file")" "$CONFIG_HOME/waybar"

state="off"
if [[ -f "$state_file" ]]; then
  state="$(cat "$state_file" 2>/dev/null || echo off)"
fi

if ! command -v hyprctl >/dev/null 2>&1; then
  exit 0
fi

if [[ "$state" == "on" ]]; then
  hyprctl keyword decoration:active_opacity 1.0 >/dev/null 2>&1 || true
  hyprctl keyword decoration:inactive_opacity 1.0 >/dev/null 2>&1 || true
  hyprctl keyword decoration:blur:enabled false >/dev/null 2>&1 || true
  printf 'off\n' >"$state_file"
  cat >"$CONFIG_HOME/waybar/opacity.css" <<'CSS'
/* Generated: solid mode. */
#workspaces button.active {
  background: @accent;
  border-color: @accent;
  color: #F4F2F2;
}
CSS
  msg="Opacity/blur: off (solid)"
else
  hyprctl keyword decoration:active_opacity 0.96 >/dev/null 2>&1 || true
  hyprctl keyword decoration:inactive_opacity 0.92 >/dev/null 2>&1 || true
  hyprctl keyword decoration:blur:enabled true >/dev/null 2>&1 || true
  printf 'on\n' >"$state_file"
  cat >"$CONFIG_HOME/waybar/opacity.css" <<'CSS'
/* Generated: opacity/transparency is enabled. */
#workspaces button.active {
  background: transparent;
  border-color: @accent;
  color: @fg;
}
CSS
  msg="Opacity/blur: on"
fi

pkill -USR2 -x waybar >/dev/null 2>&1 || true
if command -v notify-send >/dev/null 2>&1; then
  notify-send -a "hyprland" "Display" "$msg" >/dev/null 2>&1 || true
fi
