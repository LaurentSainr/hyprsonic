#!/usr/bin/env bash
set -euo pipefail

if command -v firefox >/dev/null 2>&1; then
  exec firefox
elif command -v brave-browser >/dev/null 2>&1; then
  exec brave-browser
elif command -v brave >/dev/null 2>&1; then
  exec brave
elif command -v chromium >/dev/null 2>&1; then
  exec chromium
elif command -v xdg-open >/dev/null 2>&1; then
  exec xdg-open https://www.google.com
else
  if command -v notify-send >/dev/null 2>&1; then
    notify-send -a "browser" "No browser found" "Install Firefox, Brave, or Chromium."
  fi
  exit 1
fi
