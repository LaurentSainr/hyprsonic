#!/usr/bin/env bash
set -euo pipefail

# Guarded optical eject. No-op when no /dev/sr* exists.

shopt -s nullglob
devices=(/dev/sr*)
shopt -u nullglob

if (( ${#devices[@]} == 0 )); then
  if command -v notify-send >/dev/null 2>&1; then
    notify-send -a "eject" "No optical drive" "No /dev/sr* device found."
  fi
  exit 0
fi

dev="${devices[0]}"
if command -v eject >/dev/null 2>&1; then
  if eject "$dev"; then
    if command -v notify-send >/dev/null 2>&1; then
      notify-send -a "eject" "Ejected" "$dev"
    fi
  else
    if command -v notify-send >/dev/null 2>&1; then
      notify-send -a "eject" "Eject failed" "$dev"
    fi
    exit 1
  fi
else
  if command -v notify-send >/dev/null 2>&1; then
    notify-send -a "eject" "eject not installed" "Install 'eject' (util-linux)."
  fi
  exit 1
fi
