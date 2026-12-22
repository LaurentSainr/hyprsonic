#!/usr/bin/env bash
set -euo pipefail

STATE_FILE="${XDG_CONFIG_HOME:-$HOME/.config}/hypr/theme.env"
mode="dark"
requested="dark"
if [[ -f "$STATE_FILE" ]]; then
  # shellcheck disable=SC1090
  source "$STATE_FILE" || true
  mode="${THEME_MODE:-dark}"
  requested="${THEME_REQUESTED:-$mode}"
fi

case "$mode" in
  light) resolved="LIGHT" ;;
  *) mode="dark"; resolved="DARK" ;;
esac

case "$requested" in
  auto)
    text="THEME: AUTO ($resolved)"
    ;;
  light)
    text="THEME: LIGHT"
    ;;
  *)
    requested="dark"
    text="THEME: DARK"
    ;;
esac

printf '{"text":"%s","tooltip":"Theme cycle: dark -> light -> auto (current: %s)","class":"%s"}\n' \
  "$text" "$requested" "$mode"
