#!/usr/bin/env bash
set -euo pipefail

CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
ROFI_THEME="$CONFIG_HOME/rofi/concorde.rasi"

if command -v dunstctl >/dev/null 2>&1 && command -v jq >/dev/null 2>&1 && command -v rofi >/dev/null 2>&1; then
  history_json="$(dunstctl history 2>/dev/null || true)"
  items=""
  if [[ -n "$history_json" ]]; then
    items="$(printf '%s' "$history_json" | jq -r '
      [ .data[0][]? |
        {id: ((.id.data // "0" | tostring) | tonumber? // 0),
         app: (.appname.data // .appname // "App" | tostring),
         summary: (.summary.data // .summary // "" | tostring),
         body: (.body.data // .body // "" | tostring)}
        | .app |= gsub("[\\r\\n\\t]+"; " ")
        | .summary |= gsub("[\\r\\n\\t]+"; " ")
        | .body |= gsub("[\\r\\n\\t]+"; " ")
        | select(.summary != "")
        | . + {line: (.app + " — " + .summary + (if .body == "" then "" else ": " + .body end))}
      ] | sort_by(.id) | reverse | .[:30][] | .line[0:150]
    ' 2>/dev/null || true)"
  fi
  if [[ -n "$items" ]]; then
    rofi_args=(-dmenu -i -no-custom -p "Notifications" -lines 8)
    [[ -f "$ROFI_THEME" ]] && rofi_args+=(-theme "$ROFI_THEME")
    printf '%s\n' "$items" | rofi "${rofi_args[@]}" \
      -theme-str 'window {width: 620px;} listview {fixed-height: true; lines: 8; spacing: 3px; scrollbar: false;} element {padding: 8px 10px;} entry {placeholder: "Recent notifications";}' \
      >/dev/null 2>&1 || true
    exit 0
  fi
  notify-send -a "notifications" "Notifications" "No recent notifications in Dunst history." >/dev/null 2>&1 || true
  exit 0
fi

if command -v swaync-client >/dev/null 2>&1; then
  exec swaync-client -t -sw
fi

if command -v dunstctl >/dev/null 2>&1; then
  dunstctl history-pop >/dev/null 2>&1 || true
  exit 0
fi

if command -v notify-send >/dev/null 2>&1; then
  notify-send -a "notifications" "No notification history tool" "Install dunst with jq, or swaync."
fi
