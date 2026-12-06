#!/usr/bin/env bash
# Hyprsonic installer (Arch / pacman). Other distros: install the packages listed in README.md, then re-run with --no-packages.
set -e
HERE="$(cd "$(dirname "$0")" && pwd)"
PKGS=(hyprland hyprlock hypridle hyprpolkitagent xdg-desktop-portal-hyprland xdg-desktop-portal-gtk
      waybar swaync rofi kitty swaybg grim slurp wl-clipboard cliphist brightnessctl playerctl
      pipewire pipewire-pulse wireplumber networkmanager network-manager-applet bluez bluez-utils
      pavucontrol thunar firefox eject libnotify python inter-font ttf-jetbrains-mono
      ttf-nerd-fonts-symbols noto-fonts noto-fonts-emoji adwaita-icon-theme python-gobject gtk3)

if [ "${1:-}" != "--no-packages" ]; then
  command -v pacman >/dev/null || { echo "pacman not found - see README for the package list, then run: $0 --no-packages"; exit 1; }
  # rofi merged Wayland support upstream; older repos still ship rofi-wayland
  pacman -Si rofi >/dev/null 2>&1 || PKGS=("${PKGS[@]/rofi/rofi-wayland}")
  sudo pacman -S --needed "${PKGS[@]}"
  sudo systemctl enable --now NetworkManager bluetooth 2>/dev/null || true
fi

backup="$HOME/.config-backup-$(date +%Y%m%d-%H%M%S)"
for d in hypr waybar swaync rofi kitty; do
  if [ -e "$HOME/.config/$d" ]; then mkdir -p "$backup"; mv "$HOME/.config/$d" "$backup/"; fi
done
[ -d "$backup" ] && echo "Old configs moved to $backup"

mkdir -p "$HOME/.config"
cp -r "$HERE/.config/"* "$HOME/.config/"
chmod +x "$HOME/.config/hypr/scripts/"*
mkdir -p "$HOME/Pictures/Screenshots" "$HOME/.local/share/applications"

# settings app: launcher entry + first generated settings files
rm -f "$HOME/.local/share/applications/concorde-settings.desktop"
cat > "$HOME/.local/share/applications/hyprsonic-settings.desktop" <<DESKTOP
[Desktop Entry]
Type=Application
Name=Hyprsonic Settings
Comment=Animations, appearance, theme, input and power for your Hyprland setup
Exec=python3 $HOME/.config/hypr/scripts/hyprsonic-settings.py
Icon=preferences-system
Categories=Settings;
DESKTOP
python3 "$HOME/.config/hypr/scripts/hyprsonic-settings.py" --apply

# generate the first set of colour files (light/dark picked from the sun position)
. "$HOME/.config/hypr/location.conf"
mode=$(python3 "$HOME/.config/hypr/scripts/sun.py" "$LAT" "$LON" || echo dark)
"$HOME/.config/hypr/scripts/theme.sh" "$mode" --boot || true

echo
echo "Done. Log out and start Hyprland (or run: hyprctl reload)."
echo "Shortcuts: Super + /     Settings app: Super + ,     Lock: Super + L     Transparency: Super + Enter"
echo "Sunrise/sunset location: edit ~/.config/hypr/location.conf"
