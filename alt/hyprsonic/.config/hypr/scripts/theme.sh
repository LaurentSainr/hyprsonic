#!/usr/bin/env bash
# theme.sh [dark|light|toggle|refresh] [--boot]
# Single source of truth for colours. Regenerates the colour files for Hyprland, hyprlock,
# Waybar, swaync, rofi and kitty, switches GTK dark/light, swaps the wallpaper and reloads everything.
# Transparency on/off is read from ~/.cache/hypr-theme/transparency (see transparency.sh).
set -u
STATE="$HOME/.cache/hypr-theme"; CFG="$HOME/.config"; WALLS="$CFG/hypr/wallpapers"
mkdir -p "$STATE"
cur=$(cat "$STATE/mode" 2>/dev/null || echo dark)
trans=$(cat "$STATE/transparency" 2>/dev/null || echo on)

case "${1:-refresh}" in
  dark|light) mode=$1 ;;
  toggle)     [ "$cur" = dark ] && mode=light || mode=dark ;;
  refresh)    mode=$cur ;;
  *) echo "usage: theme.sh [dark|light|toggle|refresh] [--boot]"; exit 1 ;;
esac
boot=false; [ "${2:-}" = "--boot" ] && boot=true
echo "$mode" > "$STATE/mode"

# ---------- palettes ----------
if [ "$mode" = dark ]; then
  BAR="#3a3a3c"; PANEL="#2c2c2e"; FG="#f2f2f7"; DIM="#a1a1a6"; BORDER="#58585a"; HOVER="#505053"
  ACCENT="#0a84ff"; URGENT="#ff453a"; TBG="#1c1c1e"; TFG="#f2f2f7"; WALL="concorde-dark.jpg"
  SCHEME="prefer-dark"; GTK="Adwaita-dark"
  C=("#1c1c1e" "#ff453a" "#32d74b" "#ffd60a" "#0a84ff" "#bf5af2" "#64d2ff" "#d1d1d6"
     "#636366" "#ff6961" "#30db5b" "#ffe14d" "#409cff" "#da8fff" "#70d7ff" "#ffffff")
else
  BAR="#e4e4e7"; PANEL="#f5f5f7"; FG="#1c1c1e"; DIM="#6e6e73"; BORDER="#c7c7cc"; HOVER="#d1d1d6"
  ACCENT="#007aff"; URGENT="#ff3b30"; TBG="#f9f9fb"; TFG="#1c1c1e"; WALL="concorde-light.jpg"
  SCHEME="default"; GTK="Adwaita"
  C=("#1c1c1e" "#d70015" "#248a3d" "#a05a00" "#0040dd" "#8944ab" "#0071a4" "#6e6e73"
     "#3a3a3c" "#ff3b30" "#1d9a3a" "#b25000" "#007aff" "#af52de" "#32ade6" "#1c1c1e")
fi

if [ "$trans" = on ]; then A_BAR=0.78; A_PANEL=0.82; A_TERM=0.88; A_HOVER=0.60; A_FIELD=0.55; BLUR=true
else                        A_BAR=1; A_PANEL=1; A_TERM=1; A_HOVER=1; A_FIELD=1; BLUR=false; fi

rgb()  { local h=${1#\#}; printf '%d, %d, %d' "0x${h:0:2}" "0x${h:2:2}" "0x${h:4:2}"; }
hexa() { printf '%02x' "$(awk -v a="$1" 'BEGIN{printf "%d", a*255+0.5}')"; }
pct()  { awk -v a="$1" 'BEGIN{printf "%d", a*100+0.5}'; }
nohash() { echo "${1#\#}"; }

# ---------- Hyprland (read by hyprland.lua) ----------
cat > "$CFG/hypr/theme.lua" <<LUA
return {
  blur = $BLUR,
  border_active = "rgb($(nohash $ACCENT))",
  border_inactive = "rgb($(nohash $BORDER))",
}
LUA

# ---------- hyprlock ----------
cat > "$CFG/hypr/hyprlock-colors.conf" <<CONF
\$lock_bg = $WALLS/$WALL
\$lock_fg = rgb($(nohash $FG))
\$lock_field = rgba($(nohash $PANEL)$(hexa $A_FIELD))
\$lock_outline = rgb($(nohash $BORDER))
CONF

# ---------- Waybar + swaync (GTK CSS) ----------
gtkcss() { cat <<CSS
@define-color bar_bg rgba($(rgb $BAR), $A_BAR);
@define-color panel_bg rgba($(rgb $PANEL), $A_PANEL);
@define-color fg $FG;
@define-color dim $DIM;
@define-color border $BORDER;
@define-color hover rgba($(rgb $HOVER), $A_HOVER);
@define-color accent $ACCENT;
@define-color urgent $URGENT;
CSS
}
mkdir -p "$CFG/waybar" "$CFG/swaync" "$CFG/rofi" "$CFG/kitty"
gtkcss > "$CFG/waybar/colors.css"
gtkcss > "$CFG/swaync/colors.css"

# ---------- rofi ----------
cat > "$CFG/rofi/colors.rasi" <<RASI
* {
  bg: rgba($(rgb $PANEL), $(pct $A_PANEL)%);
  fg: $FG;
  dim: $DIM;
  border: $BORDER;
  accent: $ACCENT;
  hover: rgba($(rgb $HOVER), $(pct $A_HOVER)%);
}
RASI

# ---------- kitty ----------
cat > "$CFG/kitty/theme.conf" <<KITTY
background $TBG
foreground $TFG
background_opacity $A_TERM
selection_background $ACCENT
selection_foreground #ffffff
cursor $ACCENT
url_color $ACCENT
$(for i in "${!C[@]}"; do echo "color$i ${C[$i]}"; done)
KITTY

# ---------- wallpaper (swaybg) ----------
want="$WALLS/$WALL"
if [ "$(cat "$STATE/wall" 2>/dev/null)" != "$want" ] || ! pgrep -x swaybg >/dev/null; then
  old=$(pgrep -x swaybg || true)
  setsid swaybg -i "$want" -m fill >/dev/null 2>&1 &
  echo "$want" > "$STATE/wall"
  sleep 0.6; [ -n "$old" ] && kill $old 2>/dev/null
fi

# ---------- GTK / libadwaita apps ----------
if command -v gsettings >/dev/null; then
  gsettings set org.gnome.desktop.interface color-scheme "$SCHEME" 2>/dev/null
  gsettings set org.gnome.desktop.interface gtk-theme "$GTK" 2>/dev/null
fi

# ---------- live reload ----------
[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ] && hyprctl reload >/dev/null 2>&1
if ! $boot; then
  pkill -SIGUSR2 waybar 2>/dev/null
  swaync-client -rs >/dev/null 2>&1
  pkill -SIGUSR1 kitty 2>/dev/null
fi
exit 0
