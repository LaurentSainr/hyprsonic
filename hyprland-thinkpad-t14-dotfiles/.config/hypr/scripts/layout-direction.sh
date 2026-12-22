#!/usr/bin/env bash
set -euo pipefail

# "Split/direction" helper bound to ALT+L.
# Dwindle doesn't have a single "direction mode" like manual tilers, but togglesplit
# is the closest useful action. We also notify the user.

if command -v hyprctl >/dev/null 2>&1; then
  hyprctl dispatch layoutmsg togglesplit >/dev/null 2>&1 || true
fi

if command -v notify-send >/dev/null 2>&1; then
  notify-send -a "hyprland" "Layout" "Toggled split direction (dwindle)" >/dev/null 2>&1 || true
fi
