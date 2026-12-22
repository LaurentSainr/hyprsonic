#!/usr/bin/env bash
set -euo pipefail

CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
ROFI_THEME="$CONFIG_HOME/rofi/concorde.rasi"

# Read configured layouts from Hyprland's active kb_layout option (comma-separated)
raw="$(hyprctl getoption input:kb_layout -j 2>/dev/null | sed -n 's/.*"str"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p')"
[[ -n "$raw" ]] || raw="us"

IFS=',' read -r -a layouts <<< "$raw"

choice="$(printf '%s\n' "${layouts[@]}" | rofi -dmenu -i -no-custom -p "KB Layout" -theme "$ROFI_THEME" -theme-str 'window {width: 300px; padding: 12px;} listview {fixed-height: false; lines: 6; spacing: 3px; scrollbar: false;} element {padding: 8px 10px;}' 2>/dev/null || true)"
[[ -n "$choice" ]] || exit 0

for i in "${!layouts[@]}"; do
  if [[ "${layouts[$i]}" == "$choice" ]]; then
    hyprctl switchxkblayout all "$i" >/dev/null 2>&1 || true
    exit 0
  fi
done
