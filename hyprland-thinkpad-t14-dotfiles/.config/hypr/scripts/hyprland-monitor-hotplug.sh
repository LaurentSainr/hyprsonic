#!/usr/bin/env bash set -euo pipefail

runtime="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}" sig="${HYPRLAND_INSTANCE_SIGNATURE:-}" [[ -n "$sig" ]] || sig="$(find "$runtime/hypr" -maxdepth 1 -mindepth 1 -type d -printf '%T@ %f\n' 2>/dev/null | sort -nr | awk 'NR==1 {print $2}')" sock="$runtime/hypr/$sig/.socket2.sock" [[ -S "$sock" ]] || exit 0

socat -U - "UNIX-CONNECT:$sock" | while IFS= read -r line; do case "$line" in monitoradded*|monitorremoved*) hyprctl keyword monitor ",preferred,auto,1" >/dev/null 2>&1 || true pkill -x waybar >/dev/null 2>&1 || true sleep 0.2 setsid bash "$HOME/.config/waybar/launch.sh" >/dev/null 2>&1 </dev/null & disown 2>/dev/null || true ;; esac dones