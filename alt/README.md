# Hyprsonic — Concorde-themed Hyprland dotfiles (ThinkPad T14 Gen 2)

A sharp-edged, Concorde-themed Hyprland setup. Light theme on sunrise (Air France Concorde in a blue sky), dark theme by sunset (Concorde over an eclipse)

**Needs Hyprland 0.55 or newer** (the config is `hyprland.lua`; Hyprland moved from the old `hyprland.conf` format to Lua in 0.55).

## Install (Arch)
```
git clone https://github.com/laurentsainr/hyprsonic.git
cd hyprsonic/hyprsonic
bash install.sh
```
Backs up your existing `hypr waybar swaync rofi kitty` configs, installs packages, copies everything to `~/.config`.
Other distros: install the packages in `install.sh`, then `bash install.sh --no-packages`.

## What you get
| Piece | Tool |
|---|---|
| Compositor | Hyprland (square corners, 1px borders, blur) |
| Top bar | Waybar — logo, app name, File/Edit/View/Window/Help, desktops 1-5, open apps, tray, eject, sound, battery, Wi-Fi, control centre, date/time |
| Notifications + Control Centre | swaync (translucent panel: toggles, volume, brightness, media, notifications) |
| Launcher | rofi (Super+Space) |
| Lock / idle | hyprlock (Super+L) + hypridle |
| Terminal | kitty |
| Wallpaper | swaybg: Air France Concorde in a blue sky (light) and Concorde over an eclipse (dark) |

## Shortcuts (Super + / shows them on screen)
| Keys | Action |
|---|---|
| Super+Space | App launcher |
| Super+T / E / B | Terminal / Files / Browser |
| Super+Q or W | Close window (Shift = force quit) |
| Super+Right Shift (or F) / Shift+F / V | Fullscreen / maximise / floating |
| Super+Arrows (+Shift, +Alt) | Focus / move / resize |
| Super+Tab, Alt+Tab | Switch windows |
| Super+1-9 (+Shift) | Go to desktop / send window |
| Super+Ctrl+←/→ | Previous / next desktop |
| Super+S | Scratchpad |
| **Super+L** | **Lock screen** |
| **Super+Enter** | **Transparency on/off** |
| Super+Shift+T | Light/dark right now (auto-sync resumes at next sunrise/sunset) |
| Super+M / Super+Alt+M | Control Centre + notifications / Do Not Disturb |
| Super+Shift+V | Clipboard history |
| Print / Shift+Print | Screenshot area / full screen |
| Super+Shift+E | Power menu |
| Super+, | Hyprsonic Settings app |
| Super+Shift+R | Reload config |
| Alt+Shift | Switch keyboard layout (us / sk) |

Volume, brightness, mic-mute and media keys work as on any ThinkPad. 3-finger swipe changes desktop.

## Settings app (Super + , or search "Hyprsonic Settings" in the launcher)
GUI for: animation speed and styles, gaps/borders/blur/shadows, light/dark mode (auto, always light, always dark), transparency, sunrise/sunset location, keyboard layouts and touchpad, default apps, and idle/lock/suspend timeouts. **Apply** saves and reloads the desktop.
It does not rewrite `hyprland.lua`. It saves `~/.config/hypr/settings.json` and generates `settings.lua`, `hypridle.conf`, `location.conf` and `theme-mode`, which the config reads. Keybinds are not in the app; edit them in `hyprland.lua` (Super+Shift+R reloads).
Needs `python-gobject` and `gtk3` (the installer adds them).

## Animations
One fast-start, soft-landing curve; three speeds (Quick ~0.25 s, Smooth, Relaxed) and a choice of window and desktop-switch styles, all in the settings app. Bar and panel hovers fade in ~0.1 s.

## How the theming works
`~/.config/hypr/scripts/theme.sh` holds both palettes and regenerates the colour files for Hyprland, hyprlock, Waybar, swaync, rofi and kitty, swaps the wallpaper and flips GTK dark/light. `autostart.sh` checks the sun position every minute (`sun.py`, no internet needed). Transparency (Super+Enter) makes the bar, panels, launcher, terminal and lock-screen field opaque and turns blur off.

## Customising
- **Location for sunrise/sunset:** Settings app > Theme (or `~/.config/hypr/location.conf`).
- **Wallpapers:** replace `~/.config/hypr/wallpapers/concorde-light.jpg` / `concorde-dark.jpg` with any images (keep the names). They appear at the next theme change (`theme.sh refresh`).
- **Keyboard layout, default apps:** Settings app.
- **Manual theme:** `theme.sh dark|light|toggle|refresh`.

## Notes
- The File/Edit/View/Window/Help items open real pop-up menus of window and session actions (Waybar can't read an app's own menus).
- Control Centre and Notification Centre are one swaync panel, opened by the sliders/bell icon (right-click = Do Not Disturb).
- The eject icon runs `eject` on the default optical drive (the T14 has none; it works with a USB DVD drive).
- If something misbehaves after a Hyprland update: `hyprctl configerrors`. Waybar: run `waybar` in a terminal to see errors.
- If you only want the dotfiles it self, go to /hyprsonic/.config


Made by a human on earth not a LLM