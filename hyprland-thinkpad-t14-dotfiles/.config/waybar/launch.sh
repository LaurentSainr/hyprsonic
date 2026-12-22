#!/usr/bin/env bash
set -euo pipefail

CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/hypr"
LOG_FILE="$CACHE_DIR/waybar.log"

mkdir -p "$CACHE_DIR" "$CONFIG_HOME/waybar"

# Single-instance guard.
if pgrep -x waybar >/dev/null 2>&1; then
  exit 0
fi

# Note: Removed `--print-config` check because it exits non-zero on several
# Waybar builds (including Debian) and prevents Waybar from starting on login.
setsid waybar -c "$CONFIG_HOME/waybar/config.jsonc" -s "$CONFIG_HOME/waybar/style.css" >>"$LOG_FILE" 2>&1 </dev/null &
disown 2>/dev/null || true

exit 0
