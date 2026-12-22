#!/usr/bin/env bash
set -euo pipefail

CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
ROFI_THEME="$CONFIG_HOME/rofi/concorde.rasi"

binds=$(cat <<'BINDS'
ALT + 1..9 — Switch workspace
ALT + SHIFT + 1..9 — Move window to workspace
ALT + T — Open Kitty terminal
ALT + SPACE — Application launcher
ALT + Q — Close active window
ALT + ARROWS — Focus window
ALT + SHIFT + ARROWS — Move window
ALT + K — Toggle split
ALT + L — Change split direction
ALT + CTRL + I/J/K/L — Resize window
ALT + SHIFT + RETURN — Fullscreen
ALT + SHIFT + F — Toggle floating
ALT + SHIFT + O — Toggle opacity/transparency
ALT + SHIFT + D — Cycle dark/light/auto theme
ALT + SHIFT + A — Automatic theme
ALT + M — Control menu
ALT + N — Notification history
LEFT ALT / OPTION + SHIFT + L — Lock screen
LEFT ALT / OPTION + E — File manager (Dolphin)
LEFT ALT / OPTION + B — Browser
ALT + P — Toggle pseudo-tiling
PRINT — Region screenshot
XF86 AUDIO/BRIGHTNESS — Media and brightness controls
BINDS
)

if command -v rofi >/dev/null 2>&1; then
  rofi_args=(-dmenu -i -no-custom -p "Keybinds" -lines 18)
  [[ -f "$ROFI_THEME" ]] && rofi_args+=(-theme "$ROFI_THEME")
  printf '%s\n' "$binds" | rofi "${rofi_args[@]}" \
    -theme-str 'window {width: 760px;} listview {fixed-height: true; lines: 18; spacing: 2px; scrollbar: false;} element {padding: 6px 10px;} entry {placeholder: "Search keybinds...";}' \
    >/dev/null 2>&1 || true
  exit 0
fi

if command -v wofi >/dev/null 2>&1; then
  printf '%s\n' "$binds" | wofi --dmenu -i -p "Keybinds" --width 760 --height 620 --lines 18 >/dev/null 2>&1 || true
  exit 0
fi

if command -v notify-send >/dev/null 2>&1; then
  notify-send -a "keybinds" "Keybinds" "ALT+SPACE launcher · ALT+T terminal · SUPER+E files · SUPER+B browser"
fi
