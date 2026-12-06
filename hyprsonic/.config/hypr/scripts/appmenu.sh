#!/usr/bin/env bash
# Menu-bar menus for the Waybar items: appmenu.sh file|edit|view|window|help
S="$HOME/.config/hypr/scripts"
POS='window {location: northwest; anchor: northwest; x-offset: 110px; y-offset: 30px; width: 280px;} listview {lines: 9;}'

run_menu() {   # stdin: "Label|command" lines
  local lines pick cmd
  lines=$(cat)
  pick=$(printf '%s\n' "$lines" | cut -d'|' -f1 | rofi -dmenu -i -p "" -theme-str "$POS") || exit 0
  [ -z "$pick" ] && exit 0
  cmd=$(printf '%s\n' "$lines" | awk -F'|' -v p="$pick" '$1==p {sub(/^[^|]*\|/,""); print; exit}')
  [ -n "$cmd" ] && setsid sh -c "$cmd" >/dev/null 2>&1 &
}

case "${1:-}" in
file) run_menu <<MENU
Hyprsonic Settings…|$S/hyprsonic-settings.py
New Terminal|kitty
New Browser Window|firefox --new-window
Open Files|thunar
Close Window|hyprctl dispatch 'hl.dsp.window.close()'
Lock Screen|loginctl lock-session
Quit Session…|$S/powermenu.sh
MENU
;;
edit) run_menu <<MENU
Clipboard History…|$S/clipboard.sh
Screenshot Area|$S/screenshot.sh area
Screenshot Full Screen|$S/screenshot.sh full
MENU
;;
view) run_menu <<MENU
Toggle Fullscreen|hyprctl dispatch 'hl.dsp.window.fullscreen()'
Toggle Floating|hyprctl dispatch 'hl.dsp.window.float({ action = "toggle" })'
Toggle Transparency|$S/transparency.sh
Switch Light / Dark|$S/theme.sh toggle
Control Centre & Notifications|swaync-client -t -sw
MENU
;;
window) run_menu <<MENU
Centre Window|hyprctl dispatch 'hl.dsp.window.center()'
Toggle Split|hyprctl dispatch 'hl.dsp.layout("togglesplit")'
Pin Window|hyprctl dispatch 'hl.dsp.window.pin()'
Move to Desktop 1|hyprctl dispatch 'hl.dsp.window.move({ workspace = 1 })'
Move to Desktop 2|hyprctl dispatch 'hl.dsp.window.move({ workspace = 2 })'
Move to Desktop 3|hyprctl dispatch 'hl.dsp.window.move({ workspace = 3 })'
Move to Desktop 4|hyprctl dispatch 'hl.dsp.window.move({ workspace = 4 })'
Move to Desktop 5|hyprctl dispatch 'hl.dsp.window.move({ workspace = 5 })'
Force Quit|hyprctl dispatch 'hl.dsp.window.kill()'
MENU
;;
help) run_menu <<MENU
Keyboard Shortcuts|$S/cheatsheet.sh
Reload Hyprland Config|hyprctl reload
Open Config Folder|thunar $HOME/.config/hypr
MENU
;;
esac
