#!/usr/bin/env bash
set -euo pipefail

# Fast launcher: rofi-wayland first, wofi fallback.

CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
ROFI_THEME="$CONFIG_HOME/rofi/concorde.rasi"

if command -v rofi >/dev/null 2>&1; then
  args=(-show drun -drun-display-format '{name}' -matching fuzzy -i)
  if [[ -f "$ROFI_THEME" ]]; then
    args+=( -theme "$ROFI_THEME" )
  fi
  exec rofi "${args[@]}"
fi

if command -v wofi >/dev/null 2>&1; then
  exec wofi --show drun --prompt "Launch..." --insensitive
fi

if command -v notify-send >/dev/null 2>&1; then
  notify-send -a "launcher" "Launcher not found" "Install rofi-wayland or wofi."
fi
exit 1
