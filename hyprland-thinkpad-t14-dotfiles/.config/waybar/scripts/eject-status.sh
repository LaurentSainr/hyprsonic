#!/usr/bin/env bash
set -euo pipefail

# Icon-only optical eject indicator. Hidden when no /dev/sr* exists.

shopt -s nullglob
devices=(/dev/sr*)
shopt -u nullglob

if (( ${#devices[@]} == 0 )); then
  printf '{"text":"","tooltip":"No optical drive","class":"empty"}\n'
  exit 0
fi

dev="${devices[0]}"
name="$(basename "$dev")"
printf '{"text":"⏏","tooltip":"Eject %s","class":"present"}\n' "$name"
