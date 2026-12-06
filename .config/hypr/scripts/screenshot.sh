#!/usr/bin/env bash
# screenshot.sh area|full  -> saves to ~/Pictures/Screenshots and copies to the clipboard
dir="$HOME/Pictures/Screenshots"; mkdir -p "$dir"
f="$dir/$(date +%F_%H-%M-%S).png"
if [ "${1:-area}" = area ]; then
  g=$(slurp -b 00000055 -c 0a84ffff -w 1) || exit 0
  grim -g "$g" "$f"
else
  grim "$f"
fi
wl-copy < "$f"
notify-send -a Screenshot -i "$f" "Screenshot saved" "$f"
