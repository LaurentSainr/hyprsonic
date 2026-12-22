#!/usr/bin/env bash
set -euo pipefail

# Helper: close/remove the active window from its layout.
# In Hyprland this is effectively killactive. We keep it as a named helper
# to match the requested binding semantics.

if command -v hyprctl >/dev/null 2>&1; then
  hyprctl dispatch killactive >/dev/null 2>&1 || true
fi
