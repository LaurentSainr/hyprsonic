#!/usr/bin/env bash
set -euo pipefail

CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
LOG_FILE="/tmp/waybar-launch.log"

pkill -x waybar >>"$LOG_FILE" 2>&1 || true
sleep 0.2

waybar -c "${CONFIG_HOME}/waybar/config.jsonc" -s "${CONFIG_HOME}/waybar/style.css" >>"$LOG_FILE" 2>&1 &
disown 2>>"$LOG_FILE" || true
