#!/usr/bin/env bash set -euo pipefail

CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}" ROFI_THEME="$CONFIG_HOME/rofi/concorde.rasi"

choice="$(hyprctl clients -j 2>/dev/null | python3 -c ' import json, sys for c in json.load(sys.stdin): addr = c.get("address", "") title = c.get("title", "").replace("\t", " ") ws = c.get("workspace", {}).get("id", "?") print(f"[{ws}] {title}\t{addr}") ' | rofi -dmenu -i -p "Windows" -theme "$ROFI_THEME" 2>/dev/null || true)"

[[ -n "$choice" ]] || exit 0 addr="${choice##*$'\t'}" [[ -n "$addr" ]] && hyprctl dispatch focuswindow "address:$addr" >/dev/null 2>&1 || true