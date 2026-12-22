#!/usr/bin/env bash
set -euo pipefail

# Remove only the configuration trees installed by this dotfiles package.
# User data and installed packages are not touched.

home="${HOME:?HOME is not set}"
config_home="${XDG_CONFIG_HOME:-$home/.config}"
backup_root="$home/.config-backups/hyprland-t14-remove-$(date +%Y%m%d-%H%M%S)"
dry_run=0
yes=0
no_backup=0

usage() {
  cat <<'USAGE'
Usage: ./remove-configs.sh [--dry-run] [--yes] [--no-backup]

Removes this package's config directories from XDG_CONFIG_HOME:
  hypr waybar kitty rofi dunst wofi

Existing configs are backed up by default to ~/.config-backups/.
This does not remove packages, wallpapers outside those config trees, or user data.
USAGE
}

for arg in "$@"; do
  case "$arg" in
    --dry-run) dry_run=1 ;;
    --yes|-y) yes=1 ;;
    --no-backup) no_backup=1 ;;
    --help|-h) usage; exit 0 ;;
    *) printf 'Unknown option: %s\n' "$arg" >&2; usage >&2; exit 2 ;;
  esac
done

targets=(hypr waybar kitty rofi dunst wofi)

printf 'Configuration root: %s\n' "$config_home"
printf 'Targets: %s\n' "${targets[*]}"
if (( no_backup == 0 )); then
  printf 'Backup location: %s\n' "$backup_root"
fi

if (( yes == 0 && dry_run == 0 )); then
  read -r -p 'Remove these configuration directories? [y/N] ' answer || answer=""
  case "$answer" in
    [yY]|[yY][eE][sS]) ;;
    *) printf 'Cancelled.\n'; exit 0 ;;
  esac
fi

for name in "${targets[@]}"; do
  target="$config_home/$name"
  [[ -e "$target" || -L "$target" ]] || continue
  if (( dry_run )); then
    printf 'Would remove: %s\n' "$target"
    continue
  fi
  if (( no_backup == 0 )); then
    mkdir -p "$backup_root"
    cp -a "$target" "$backup_root/$name"
  fi
  rm -rf -- "$target"
  printf 'Removed: %s\n' "$target"
done

if (( dry_run )); then
  printf 'Dry run complete; nothing was changed.\n'
elif (( no_backup == 0 )) && [[ -d "$backup_root" ]]; then
  printf 'Backup saved to: %s\n' "$backup_root"
fi
