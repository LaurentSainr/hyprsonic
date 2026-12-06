# Hyprsonic

Concorde-themed Hyprland dotfiles.

Requires **Hyprland 0.55+** (Lua config).

**Demo:** https://laurentsainr.github.io/hyprsonic/index2.html

## Install (Arch)

```bash
git clone https://github.com/LaurentSainr/hyprsonic.git
cd hyprsonic/hyprsonic
bash install.sh
```

Other distros: install packages from `install.sh`, then run `bash install.sh --no-packages`.

Backs up existing configs, installs packages, deploys to `~/.config`.

## Stack

- **Compositor:** Hyprland
- **Bar:** Waybar (Apple-style menu bar)
- **Notifications / Control Centre:** swaync
- **Launcher:** rofi
- **Lock:** hyprlock + hypridle
- **Terminal:** kitty
- **Wallpapers:** Concorde light/dark (swaybg)

## Shortcuts

| Keys | Action |
|------|--------|
| Super + Space | Launcher |
| Super + T | Terminal |
| Super + Q | Close window |
| Super + L | Lock |
| Super + Enter | Toggle transparency |
| Super + M | Control Centre |
| Super + , | Settings app |
| Super + / | Full keybind list |

## Settings

Super + , opens a GTK app for animations, gaps, blur, theme mode, location, keyboard, and idle timeouts.

## Customise

- Location: `~/.config/hypr/location.conf` or Settings app
- Wallpapers: replace `concorde-light.jpg` / `concorde-dark.jpg` in `~/.config/hypr/wallpapers/`
- Theme: `~/.config/hypr/scripts/theme.sh dark|light|toggle`

## Notes

- Built for ThinkPad T14 Gen 2, works on any Hyprland 0.55+ machine
- Troubleshooting: `hyprctl configerrors` (good luck, youre on it alone)
