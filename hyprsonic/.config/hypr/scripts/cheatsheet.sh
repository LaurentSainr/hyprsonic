#!/usr/bin/env bash
# Shortcut cheat sheet (Super + /). Keep in sync with hyprland.lua.
cat <<'KEYS' | rofi -dmenu -i -p "Shortcuts" -theme-str 'window {width: 720px;} listview {lines: 20;}' >/dev/null
Super + Space          App launcher
Super + T              Terminal
Super + E / B          Files / Browser
Super + Q or W         Close window
Super + Shift + Q      Force quit window
Super + Right Shift    Fullscreen (Super + F also works)
Super + Shift + F      Maximise
Super + V              Toggle floating
Super + J              Toggle split direction
Super + C              Centre floating window
Super + Arrows         Focus window
Super + Shift + Arrows Move window
Super + Alt + Arrows   Resize window
Super + Tab / Alt+Tab  Switch windows
Super + 1-9            Go to desktop
Super + Shift + 1-9    Send window to desktop
Super + Ctrl + Left/Right  Previous / next desktop
Super + S              Scratchpad (Shift = send window)
Super + L              Lock screen
Super + Shift + E      Power menu
Super + Enter          Transparency on/off
Super + Shift + T      Light/dark now
Super + M              Notifications + Control Centre
Super + Alt + M        Do not disturb
Super + Shift + V      Clipboard history
Print                  Screenshot area (Shift + Print = full screen)
Super + Shift + R      Reload Hyprland config
Super + LMB / RMB drag Move / resize window
3-finger swipe         Switch desktop
Alt + Shift            Switch keyboard layout
KEYS
