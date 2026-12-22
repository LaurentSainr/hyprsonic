#!/usr/bin/env bash
set -euo pipefail

# Installer for Hyprland ThinkPad T14 Concorde dotfiles.
# Usage: ./install.sh [--no-packages] [--no-backup] [--apt] [--pacman]

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
src_config="$script_dir/.config"
target_home="${HOME}"
target_config="$target_home/.config"

no_packages=0
no_backup=0
pkg_manager="auto"

for arg in "$@"; do
  case "$arg" in
    --no-packages)
      no_packages=1
      ;;
    --no-backup)
      no_backup=1
      ;;
    --apt)
      pkg_manager="apt"
      ;;
    --pacman)
      pkg_manager="pacman"
      ;;
    -h|--help)
      echo "Usage: $(basename "$0") [--no-packages] [--no-backup] [--apt] [--pacman]"
      exit 0
      ;;
    *)
      echo "Unknown option: $arg" >&2
      echo "Usage: $(basename "$0") [--no-packages] [--no-backup] [--apt] [--pacman]" >&2
      exit 2
      ;;
  esac
done

echo "==> Hyprland ThinkPad T14 dotfiles installer"
echo "    Source: $script_dir"
echo "    Target: $target_home"

backup_dir=""
if (( no_backup == 0 )); then
  backup_dir="$target_home/.config-backups/hyprland-t14-$(date +%Y%m%d-%H%M%S)"
  mkdir -p "$backup_dir"
  echo "==> Backups will be stored in: $backup_dir"
fi

backup_path() {
  local rel="$1"
  if (( no_backup == 1 )); then
    return 0
  fi
  local target="$target_config/$rel"
  if [[ -e "$target" ]]; then
    mkdir -p "$backup_dir/$(dirname "$rel")"
    cp -a "$target" "$backup_dir/$rel" 2>/dev/null || true
  fi
}

install_tree() {
  local dir="$1"
  [[ -d "$dir" ]] || return 0
  local entry rel
  for entry in "$dir"/* "$dir"/.[!.]* "$dir"/..?*; do
    [[ -e "$entry" ]] || continue
    rel="${entry#"$script_dir/.config/"}"
    backup_path "$rel"
    if [[ -d "$entry" && ! -L "$entry" ]]; then
      mkdir -p "$target_config/$rel"
      cp -a "$entry"/. "$target_config/$rel"/
    else
      mkdir -p "$(dirname "$target_config/$rel")"
      cp -a "$entry" "$target_config/$rel"
    fi
  done
}

install_tree "$src_config"

# Ensure scripts are executable
if [[ -d "$target_config/hypr/scripts" ]]; then
  chmod +x "$target_config"/hypr/scripts/*.sh 2>/dev/null || true
fi
if [[ -d "$target_config/waybar/scripts" ]]; then
  chmod +x "$target_config"/waybar/scripts/*.sh 2>/dev/null || true
fi
if [[ -f "$target_config/waybar/launch.sh" ]]; then
  chmod +x "$target_config/waybar/launch.sh"
fi
if [[ -f "$script_dir/remove-configs.sh" ]]; then
  chmod +x "$script_dir/remove-configs.sh"
fi

# Wallpapers: bundled copy with safe fallback
mkdir -p "$target_config/hypr/wallpapers"
for mode in dark light; do
  src="$target_config/hypr/wallpapers/concorde-${mode}.jpg"
  if [[ ! -f "$src" ]]; then
    echo "!! Warning: concorde-${mode}.jpg missing from package; skipping."
    continue
  fi
done

if [[ ! -f "$target_config/hypr/wallpapers/concorde-dark.jpg" && ! -f "$target_config/hypr/wallpapers/concorde-light.jpg" ]]; then
  echo "!! Warning: no bundled wallpapers found. Set your own image for swaybg."
fi

# Packages
if (( no_packages == 0 )); then
  if [[ "$pkg_manager" == "auto" ]]; then
    if command -v pacman >/dev/null 2>&1; then
      pkg_manager="pacman"
    elif command -v apt-get >/dev/null 2>&1; then
      pkg_manager="apt"
    else
      pkg_manager="none"
    fi
  fi

  if [[ "$pkg_manager" == "pacman" ]]; then
    if command -v pacman >/dev/null 2>&1; then
      echo "==> Installing Arch packages (may require sudo password)..."
      packages=(
        hyprland hyprlock swaybg waybar rofi-wayland kitty dunst xorg-xwayland
        dolphin firefox networkmanager network-manager-applet bluez bluez-utils blueman
        grim slurp wl-clipboard cliphist pipewire pipewire-pulse wireplumber
        brightnessctl eject jq python dbus polkit-gnome pavucontrol ttf-jetbrains-mono-nerd
      )
      missing=()
      for pkg in "${packages[@]}"; do
        if ! pacman -Qi "$pkg" >/dev/null 2>&1; then
          missing+=("$pkg")
        fi
      done
      if (( ${#missing[@]} > 0 )); then
        if command -v sudo >/dev/null 2>&1; then
          sudo pacman -S --needed "${missing[@]}" || echo "!! pacman failed; continuing with config install."
        else
          echo "!! sudo not available; install packages manually: ${missing[*]}"
        fi
      fi
    else
      echo "==> pacman not found; skipping package installation (use --no-packages to silence)."
    fi

  elif [[ "$pkg_manager" == "apt" ]]; then
    if command -v apt-get >/dev/null 2>&1; then
      echo "==> Installing Debian/Ubuntu packages via apt (may require sudo password)..."
      packages=(
        hyprland hyprlock swaybg waybar rofi kitty dunst xwayland
        dolphin firefox-esr network-manager network-manager-gnome bluez blueman
        grim slurp wl-clipboard cliphist pipewire pipewire-pulse wireplumber
        brightnessctl eject jq python3 dbus-user-session policykit-1-gnome
        pavucontrol fonts-jetbrains-mono
      )
      if command -v sudo >/dev/null 2>&1; then
        sudo apt-get update || echo "!! apt update failed; continuing."
        sudo apt-get install -y "${packages[@]}" || {
          echo "!! apt bulk install failed; retrying one-by-one..."
          for pkg in "${packages[@]}"; do
            sudo apt-get install -y "$pkg" || echo "!! could not install: $pkg"
          done
        }
      else
        echo "!! sudo not available; install packages manually: ${packages[*]}"
      fi
    else
      echo "==> apt-get not found; skipping package installation (use --no-packages to silence)."
    fi
  else
    echo "==> No supported package manager found; skipping package installation (use --no-packages to silence)."
  fi
fi

# Enable the services used by the Wi-Fi and Bluetooth controls when systemd is available.
if (( no_packages == 0 )) && command -v systemctl >/dev/null 2>&1 && command -v sudo >/dev/null 2>&1; then
  sudo systemctl enable --now NetworkManager.service >/dev/null 2>&1 || echo "!! Could not enable NetworkManager.service; enable it manually if needed."
  sudo systemctl enable --now bluetooth.service >/dev/null 2>&1 || echo "!! Could not enable bluetooth.service; enable it manually if needed."
fi

# Initial theme apply (without disturbing active session if not in Hyprland)
echo "==> Applying default dark theme files..."
bash "$target_config/hypr/scripts/theme-sync.sh" dark keep >/dev/null 2>&1 || {
  echo "!! Initial theme apply failed (normal outside a Hyprland session); files are installed."
}

echo "==> Done."
echo "    Log out/in or run: hyprctl reload"
echo "    Waybar log: ${XDG_CACHE_HOME:-$HOME/.cache}/hypr/waybar.log"
