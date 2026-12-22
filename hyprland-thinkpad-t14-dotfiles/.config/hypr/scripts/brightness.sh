#!/usr/bin/env bash
set -euo pipefail

action="${1:-up}"
step="${2:-5%}"

if ! command -v brightnessctl >/dev/null 2>&1; then
  if command -v notify-send >/dev/null 2>&1; then
    notify-send -a "brightness" "brightnessctl not found" "Install brightnessctl."
  fi
  exit 1
fi

case "$action" in
  up)
    brightnessctl set "+${step}" >/dev/null
    ;;
  down)
    brightnessctl set "${step}-" >/dev/null
    ;;
  set)
    brightnessctl set "${step}" >/dev/null
    ;;
  *)
    echo "Usage: $(basename "$0") {up|down|set} [value]" >&2
    exit 2
    ;;
esac

current="$(brightnessctl -m 2>/dev/null | awk -F, '{print $4}' | tr -d '%' || true)"
if [[ -n "$current" ]] && command -v notify-send >/dev/null 2>&1; then
  notify-send -a "brightness" -h "int:value:${current}" -h "string:x-dunst-stack-tag:brightness" "Brightness" "${current}%"
fi
