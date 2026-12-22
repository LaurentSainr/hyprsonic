#!/usr/bin/env bash
set -euo pipefail

# Shared dark -> light -> auto cycle for CLI and Waybar theme controls.
exec bash "${XDG_CONFIG_HOME:-$HOME/.config}/hypr/scripts/theme-sync.sh" cycle "${1:-keep}"
