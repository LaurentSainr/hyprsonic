#!/usr/bin/env bash
# Toggle transparency + blur for the bar, panels, launcher, terminal and lock screen.
f="$HOME/.cache/hypr-theme/transparency"; mkdir -p "$(dirname "$f")"
[ "$(cat "$f" 2>/dev/null || echo on)" = on ] && new=off || new=on
echo "$new" > "$f"
"$HOME/.config/hypr/scripts/theme.sh" refresh
notify-send -t 1500 -a Hyprsonic "Transparency $new"
