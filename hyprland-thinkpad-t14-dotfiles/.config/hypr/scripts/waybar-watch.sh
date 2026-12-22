#!/usr/bin/env bash
set -euo pipefail

# Optional helper: keep waybar alive (not enabled by default).
# Logs to ~/.cache/hypr/waybar.log

CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/hypr"
mkdir -p "$CACHE_DIR"
LOG="$CACHE_DIR/waybar.log"

while true; do
  if ! pgrep -x waybar >/dev/null 2>&1; then
    echo "[waybar-watch] restarting $(date '+%F %T')" >>"$LOG"
    waybar >>"$LOG" 2>&1 &
  fi
  sleep 5
done
