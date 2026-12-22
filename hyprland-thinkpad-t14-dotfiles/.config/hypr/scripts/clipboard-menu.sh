#!/usr/bin/env bash set -euo pipefail

CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}" ROFI_THEME="$CONFIG_HOME/rofi/concorde.rasi"

command -v cliphist >/dev/null 2>&1 || exit 0 choice="$(cliphist list 2>/dev/null | rofi -dmenu -i -p "Clipboard" -theme "$ROFI_THEME" 2>/dev/null || true)" [[ -n "$choice" ]] || exit 0 printf '%s\n' "$choice" | cliphist decode | wl-copy