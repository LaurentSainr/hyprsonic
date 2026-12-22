#!/usr/bin/env bash
set -euo pipefail

CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
LOCK_CONFIG="$CONFIG_HOME/hypr/hyprlock.conf"

if command -v hyprctl >/dev/null 2>&1; then
  ensure_sig="$(pgrep -x Hyprland 2>/dev/null | head -n 1 || true)"
fi

if command -v hyprlock >/dev/null 2>&1; then
  if [[ -f "$LOCK_CONFIG" ]]; then
    exec hyprlock --config "$LOCK_CONFIG"
  else
    exec hyprlock
  fi
fi

if command -v notify-send >/dev/null 2>&1; then
  notify-send -a "lockscreen" "Hyprlock unavailable" "Install hyprlock."
fi
exit 1
