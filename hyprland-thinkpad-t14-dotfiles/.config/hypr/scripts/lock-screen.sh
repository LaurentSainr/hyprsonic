#!/usr/bin/env bash
set -euo pipefail

CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
LOG_FILE="/tmp/lock-screen.log"

if command -v hyprlock >/dev/null 2>&1; then
  if pgrep -x hyprlock >/dev/null 2>&1; then
    exit 0
  fi
  hyprlock >>"$LOG_FILE" 2>&1 &
  disown 2>>"$LOG_FILE" || true
  exit 0
fi

if command -v swaylock >/dev/null 2>&1; then
  if pgrep -x swaylock >/dev/null 2>&1; then
    exit 0
  fi
  swaylock -f >>"$LOG_FILE" 2>&1 &
  disown 2>>"$LOG_FILE" || true
  exit 0
fi

echo "No supported screen locker found (hyprlock/swaylock)" >>"$LOG_FILE"
exit 1
