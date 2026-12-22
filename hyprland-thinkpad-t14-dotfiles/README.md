# Hyprland ThinkPad T14 / VM Dotfiles — Concorde

A Wayland-first Hyprland configuration for Arch Linux, with Debian/Ubuntu installer support. Concorde palettes, 2px rounding, sharp 1px borders, and a transparent segmented Waybar.

## Included

- Hyprland + hyprlock with a themed lockscreen (`ALT+SUPER+SHIFT+L`)
- Waybar with detached module blocks; the unused bar surface is transparent
- Active-only workspaces, dynamically updated active-window title, Wi-Fi, volume, battery, theme, optional optical eject, tray icons, keyboard layout, clock, keybind help, Control Center, and power menu
- Rofi menus with Wofi fallback
- A compact Control Center opened from Waybar for Wi-Fi/Bluetooth status and toggles, recent Dunst notifications, theme, audio mute, and opacity
- Swaybg wallpapers, selected from the active Concorde theme
- Kitty theme synchronization, Dunst notifications, screenshots, volume/brightness helpers
- `remove-configs.sh` to safely remove this package's config directories

Dark palette: base `#5B595B`, accent `#650A0B`. Light palette: base `#A9A6A6`, accent `#9A0101`.

## Install

```bash
unzip hyprland-thinkpad-t14-dotfiles.zip
cd hyprland-thinkpad-t14-dotfiles
chmod +x install.sh
./install.sh --pacman
```

Installer flags:

- `--no-packages` — install configs only
- `--no-backup` — skip the default config backup
- `--pacman` — use Arch packages
- `--apt` — use Debian/Ubuntu packages

The installer includes `xorg-xwayland` on Arch (`xwayland` on Debian/Ubuntu), enables XWayland in Hyprland, installs Dolphin/Firefox, Swaybg, NetworkManager, BlueZ, and tray applets. Where systemd and sudo are available it attempts to enable NetworkManager and Bluetooth. Existing config backups go to `~/.config-backups/hyprland-t14-<timestamp>/`.

## Remove package configs

By default, the removal script asks before removing and backs up the package's configuration directories first:

```bash
./remove-configs.sh --dry-run
./remove-configs.sh
```

Use `--yes` for non-interactive confirmation or `--no-backup` to skip backup. It removes only `hypr`, `waybar`, `kitty`, `rofi`, `dunst`, and `wofi` under `XDG_CONFIG_HOME`; it does not uninstall packages or remove user documents.

## Bar layout

Left modules: Power, Rofi launcher, Theme, and active-only workspaces beside it. Right modules: tray/background app icons, INTERNET click target, volume, keyboard layout, Control Center, clock, and keybinds. The Waybar layer has no full-width surface; only used module blocks are visible. Tray items appear when compatible background applications publish a StatusNotifier icon; the tray has no capsule when empty.

The active workspace is filled in solid mode. With opacity/transparency enabled (`ALT+SHIFT+O`), its background becomes transparent and uses the accent outline. Inactive workspaces remain visible without a highlight border.

## Controls

| Bind | Action |
|---|---|
| `ALT + 1..9` | Switch workspace |
| `ALT + SHIFT + 1..9` | Move window to workspace |
| `ALT + T` | Kitty terminal |
| `ALT + SPACE` | Application launcher |
| `ALT + Q` | Close active window |
| `ALT + ARROWS` | Focus window |
| `ALT + SHIFT + ARROWS` | Move window |
| `ALT + K` | Toggle split |
| `ALT + L` | Split direction helper |
| `ALT + P` | Toggle pseudo-tiling |
| `ALT + SHIFT + O` | Toggle opacity/transparency |
| `ALT + SHIFT + D` | Cycle dark → light → auto theme |
| `ALT + SHIFT + A` | Set automatic Bratislava theme |
| `ALT + M` | Control menu |
| `ALT + N` | Notification history |
| `LEFT ALT / OPTION + SHIFT + L` | Lock screen (`hyprlock`) |
| `LEFT ALT / OPTION + E` | Dolphin file manager |
| `LEFT ALT / OPTION + B` | Browser (Firefox, then Brave, then Chromium) |
| `PRINT` | Region screenshot |

Power actions are opened from the Waybar power icon; no power-menu keybind is configured. The menu offers lock, logout, Hyprland reload, Waybar restart, suspend, reboot, and shutdown. It confirms logout/suspend/reboot/shutdown before proceeding.

## Theme and wallpaper commands

```bash
~/.config/hypr/scripts/theme-cycle.sh keep   # dark -> light -> auto
~/.config/hypr/scripts/theme-sync.sh auto
~/.config/hypr/scripts/theme-sync.sh dark
~/.config/hypr/scripts/theme-sync.sh light
~/.config/hypr/scripts/theme-sync.sh wallpaper
```

`wallpaper` reports the selected image, swaybg availability/process, and recent wallpaper log lines. Theme changes start Swaybg with the matching bundled image. `hyprpaper` is not used.

## Notes

- Wi-Fi controls require NetworkManager (`nmcli`); Bluetooth controls require BlueZ (`bluetoothctl`).
- The notification list reads Dunst history. Waybar's dynamic window module shows the focused application title. Native global application menus are not part of this package's current implementation; Waybar/Hyprland do not provide a universal app-menu protocol for arbitrary applications.
- Active-only workspaces use Waybar's native Hyprland module.
- Rofi list menus feed plain-text rows (without injected Pango markup) and use fixed list geometry for bind/notification rows to avoid compressed text rendering.
- Keyboard mapping: `kb_options = altwin:swap_lalt_lwin` in the `input {}` block maps physical Left Alt/Option to the Hyprland `$mainMod` (ALT), physical Win/Cmd to ALT, and physical Right Alt to ALT. The lock bind is physical Left Alt/Option + Shift + L.
- `ALT + Escape` is intentionally not configured.
- Waybar is launched once through `waybar/launch.sh`; theme changes use CSS/USR2 refresh and do not kill Waybar.
- The lockscreen is launched through `~/.config/hypr/scripts/lock-screen.sh --config ...` so both keybind and power menu use the same hyprlock config.
