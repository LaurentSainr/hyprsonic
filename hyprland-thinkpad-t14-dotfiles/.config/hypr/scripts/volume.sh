#!/usr/bin/env bash
set -euo pipefail

action="${1:-up}"
step="${2:-5%}"

have_wpctl() { command -v wpctl >/dev/null 2>&1; }
have_pactl() { command -v pactl >/dev/null 2>&1; }

notify_vol() {
  local vol muted
  if have_wpctl; then
    vol="$(wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null | awk '{printf "%d", $2 * 100}' || true)"
    muted="$(wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null | grep -q MUTED && echo yes || echo no)"
  elif have_pactl; then
    vol="$(pactl get-sink-volume @DEFAULT_SINK@ 2>/dev/null | grep -Po '[0-9]+(?=%)' | head -n1 || true)"
    muted="$(pactl get-sink-mute @DEFAULT_SINK@ 2>/dev/null | awk '{print $2}' || true)"
  else
    return 0
  fi
  if command -v notify-send >/dev/null 2>&1; then
    if [[ "$muted" == "yes" || "$muted" == "true" ]]; then
      notify-send -a "volume" -h "string:x-dunst-stack-tag:volume" "Volume" "Muted"
    else
      notify-send -a "volume" -h "int:value:${vol:-0}" -h "string:x-dunst-stack-tag:volume" "Volume" "${vol:-0}%"
    fi
  fi
}

case "$action" in
  up)
    if have_wpctl; then
      wpctl set-mute @DEFAULT_AUDIO_SINK@ 0
      wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ "${step}+"
    elif have_pactl; then
      pactl set-sink-mute @DEFAULT_SINK@ 0
      pactl set-sink-volume @DEFAULT_SINK@ "+${step}"
    fi
    ;;
  down)
    if have_wpctl; then
      wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ "${step}-"
    elif have_pactl; then
      pactl set-sink-volume @DEFAULT_SINK@ "-${step}"
    fi
    ;;
  mute)
    if have_wpctl; then
      wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle
    elif have_pactl; then
      pactl set-sink-mute @DEFAULT_SINK@ toggle
    fi
    ;;
  mic-mute)
    if have_wpctl; then
      wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle
    elif have_pactl; then
      pactl set-source-mute @DEFAULT_SOURCE@ toggle
    fi
    ;;
  *)
    echo "Usage: $(basename "$0") {up|down|mute|mic-mute} [step]" >&2
    exit 2
    ;;
esac

notify_vol
