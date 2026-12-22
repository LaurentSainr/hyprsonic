#!/usr/bin/env bash
set -euo pipefail

# Wayland screenshot helper (grim + slurp + wl-copy)
# Usage: screenshot.sh [region|full|window]

mode="${1:-region}"
save_dir="${XDG_PICTURES_DIR:-$HOME/Pictures}/Screenshots"
mkdir -p "$save_dir"
file="$save_dir/screenshot-$(date +%Y%m%d-%H%M%S).png"

have() { command -v "$1" >/dev/null 2>&1; }

if ! have grim; then
  if have notify-send; then notify-send -a "screenshot" "grim not found" "Install grim, slurp, wl-clipboard."; fi
  exit 1
fi

case "$mode" in
  region)
    if ! have slurp; then
      if have notify-send; then notify-send -a "screenshot" "slurp not found" "Install slurp for region capture."; fi
      exit 1
    fi
    geom="$(slurp 2>/dev/null || true)"
    [[ -n "$geom" ]] || exit 0
    grim -g "$geom" "$file"
    ;;
  full)
    grim "$file"
    ;;
  window)
    # Best-effort: capture focused monitor region via hyprctl; fallback to full
    if have hyprctl && have jq && have slurp; then
      # No direct window-geom capture without extra tooling; use region as fallback
      geom="$(slurp 2>/dev/null || true)"
      [[ -n "$geom" ]] || exit 0
      grim -g "$geom" "$file"
    else
      grim "$file"
    fi
    ;;
  *)
    echo "Usage: $(basename "$0") [region|full|window]" >&2
    exit 2
    ;;
esac

if have wl-copy; then
  wl-copy <"$file" || true
fi

if have notify-send; then
  notify-send -a "screenshot" "Screenshot saved" "$file"
fi

printf '%s\n' "$file"
