-- ~/.config/hypr/hyprland.lua  (Hyprland 0.55+)
-- Hyprsonic: Concorde-themed, sharp-edged, light/dark by sunrise/sunset.
-- Colours + the transparency state come from theme.lua, which scripts/theme.sh generates.

local home = os.getenv("HOME")
local S    = home .. "/.config/hypr/scripts/"

-- dofile (not require) so `hyprctl reload` always picks up the freshly generated theme
local ok, theme = pcall(dofile, home .. "/.config/hypr/theme.lua")
if not ok or type(theme) ~= "table" then
    theme = { blur = true, border_active = "rgb(0a84ff)", border_inactive = "rgb(58585a)" }
end

-- User settings written by the Hyprsonic Settings app (settings.lua). Missing keys fall back to these.
local defaults = {
    animations = { enabled = true, preset = "quick", window_style = "popin 90%", workspace_style = "slide" },
    appearance = { gaps_in = 3, gaps_out = 6, border_size = 1, blur_size = 6, blur_passes = 3, shadow = true, shadow_range = 12 },
    input      = { layout = "us,sk", natural_scroll = true, tap_to_click = true, scroll_factor = 0.6, repeat_rate = 40, repeat_delay = 250 },
    apps       = { terminal = "kitty", files = "thunar", browser = "firefox" },
}
local function merge(d, o)
    for k, v in pairs(o or {}) do
        if type(v) == "table" and type(d[k]) == "table" then merge(d[k], v) else d[k] = v end
    end
    return d
end
local okc, user = pcall(dofile, home .. "/.config/hypr/settings.lua")
local cfg = merge(defaults, (okc and type(user) == "table") and user or {})

local terminal    = cfg.apps.terminal
local fileManager = cfg.apps.files
local browser     = cfg.apps.browser
local launcher    = "rofi -show drun"
local mod         = "SUPER"

---------------------------------------------------------------- MONITOR
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

---------------------------------------------------------------- ENV
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("MOZ_ENABLE_WAYLAND", "1")

---------------------------------------------------------------- AUTOSTART
hl.on("hyprland.start", function()
    hl.exec_cmd(S .. "autostart.sh")
end)

---------------------------------------------------------------- LOOK
hl.config({
    general = {
        gaps_in = cfg.appearance.gaps_in,
        gaps_out = cfg.appearance.gaps_out,
        border_size = cfg.appearance.border_size,
        col = {
            active_border   = theme.border_active,
            inactive_border = theme.border_inactive,
        },
        resize_on_border = true,
        allow_tearing = false,
        layout = "dwindle",
    },
    decoration = {
        rounding = 0,                      -- sharp edges everywhere
        active_opacity = 1.0,
        inactive_opacity = 1.0,
        shadow = { enabled = cfg.appearance.shadow, range = cfg.appearance.shadow_range, render_power = 3, color = 0x66000000 },
        blur = {
            enabled = theme.blur,          -- toggled by the transparency macro
            size = cfg.appearance.blur_size, passes = cfg.appearance.blur_passes, vibrancy = 0.15,
        },
    },
    animations = { enabled = cfg.animations.enabled },
    dwindle = { preserve_split = true },
    misc = {
        disable_hyprland_logo = true,
        force_default_wallpaper = 0,
    },
})

-- Animations: one fast-start / soft-landing curve; speed is in units of 100 ms (lower = faster).
-- Pick the preset and styles in the Hyprsonic Settings app.
local presets = {
    quick   = { win_in = 2.4, win_out = 1.8, fade = 2.2, ws = 2.6, layer = 2.2, border = 3.0 },
    smooth  = { win_in = 3.6, win_out = 2.8, fade = 3.2, ws = 4.0, layer = 3.4, border = 5.0 },
    relaxed = { win_in = 5.5, win_out = 4.5, fade = 5.0, ws = 6.0, layer = 5.0, border = 7.0 },
}
local p = presets[cfg.animations.preset] or presets.quick
hl.curve("snap",   { type = "bezier", points = { {0.16, 1}, {0.3, 1} } })
hl.curve("linear", { type = "bezier", points = { {0, 0}, {1, 1} } })
hl.animation({ leaf = "windows",    enabled = true, speed = p.win_in,  bezier = "snap" })
hl.animation({ leaf = "windowsIn",  enabled = true, speed = p.win_in,  bezier = "snap",   style = cfg.animations.window_style })
hl.animation({ leaf = "windowsOut", enabled = true, speed = p.win_out, bezier = "linear", style = cfg.animations.window_style })
hl.animation({ leaf = "fade",       enabled = true, speed = p.fade,    bezier = "snap" })
hl.animation({ leaf = "layers",     enabled = true, speed = p.layer,   bezier = "snap", style = "fade" })
hl.animation({ leaf = "workspaces", enabled = true, speed = p.ws,      bezier = "snap", style = cfg.animations.workspace_style })
hl.animation({ leaf = "border",     enabled = true, speed = p.border,  bezier = "snap" })

---------------------------------------------------------------- INPUT (ThinkPad)
hl.config({
    input = {
        kb_layout = cfg.input.layout,      -- Alt+Shift switches layouts
        kb_options = "grp:alt_shift_toggle",
        follow_mouse = 1,
        sensitivity = 0,
        repeat_rate = cfg.input.repeat_rate,
        repeat_delay = cfg.input.repeat_delay,
        touchpad = {
            natural_scroll = cfg.input.natural_scroll,
            tap_to_click = cfg.input.tap_to_click,
            disable_while_typing = true,
            clickfinger_behavior = true,   -- 2-finger click = right, 3 = middle
            scroll_factor = cfg.input.scroll_factor,
        },
    },
})
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

---------------------------------------------------------------- BLUR FOR BARS / PANELS
-- (these only show when blur is enabled, i.e. transparency on)
for _, ns in ipairs({ "^waybar$", "^rofi$", "^swaync-control-center$", "^swaync-notification-window$" }) do
    hl.layer_rule({ match = { namespace = ns }, blur = true, ignore_alpha = 0.2 })
end

---------------------------------------------------------------- WINDOW RULES
hl.window_rule({ name = "suppress-maximize", match = { class = ".*" }, suppress_event = "maximize" })
hl.window_rule({ name = "idle-inhibit-fullscreen", match = { class = ".*" }, idle_inhibit = "fullscreen" })
hl.window_rule({
    name = "fix-xwayland-drags",
    match = { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false },
    no_focus = true,
})
hl.window_rule({
    name = "float-utilities",
    match = { class = "^(pavucontrol|org[.]pulseaudio[.]pavucontrol|nm-connection-editor|blueman-manager|.*polkit.*|org[.]gnome[.]Calculator)$" },
    float = true,
    center = true,
})

---------------------------------------------------------------- KEYBINDS
-- Apps
hl.bind(mod .. " + SPACE",         hl.dsp.exec_cmd(launcher))                 -- app launcher
hl.bind(mod .. " + T",             hl.dsp.exec_cmd(terminal))
hl.bind(mod .. " + E",             hl.dsp.exec_cmd(fileManager))
hl.bind(mod .. " + B",             hl.dsp.exec_cmd(browser))

-- Windows
hl.bind(mod .. " + Q",             hl.dsp.window.close())                     
hl.bind(mod .. " + W",             hl.dsp.window.close())
hl.bind(mod .. " + SHIFT + Q",     hl.dsp.window.kill())                      -- force quit
hl.bind(mod .. " + Shift_R",       hl.dsp.window.fullscreen())
hl.bind(mod .. " + F",             hl.dsp.window.fullscreen())                 -- backup for Super+Right Shift
hl.bind(mod .. " + SHIFT + F",     hl.dsp.window.fullscreen({ mode = "maximized" }))
hl.bind(mod .. " + V",             hl.dsp.window.float({ action = "toggle" }))
hl.bind(mod .. " + P",             hl.dsp.window.pseudo())
hl.bind(mod .. " + J",             hl.dsp.layout("togglesplit"))
hl.bind(mod .. " + C",             hl.dsp.window.center())

-- Focus / move / resize (arrow keys; Super+L is the lock screen)
for key, dir in pairs({ left = "left", right = "right", up = "up", down = "down" }) do
    hl.bind(mod .. " + " .. key,             hl.dsp.focus({ direction = dir }))
    hl.bind(mod .. " + SHIFT + " .. key,     hl.dsp.window.move({ direction = dir }))
end
hl.bind(mod .. " + ALT + left",  hl.dsp.window.resize({ x = -40, y = 0,  relative = true }), { repeating = true })
hl.bind(mod .. " + ALT + right", hl.dsp.window.resize({ x = 40,  y = 0,  relative = true }), { repeating = true })
hl.bind(mod .. " + ALT + up",    hl.dsp.window.resize({ x = 0,   y = -40, relative = true }), { repeating = true })
hl.bind(mod .. " + ALT + down",  hl.dsp.window.resize({ x = 0,   y = 40,  relative = true }), { repeating = true })

-- App switcher
local function cycle()
    hl.dispatch(hl.dsp.window.cycle_next())
    hl.dispatch(hl.dsp.window.alter_zorder({ mode = "top" }))
end
hl.bind(mod .. " + TAB", cycle)
hl.bind("ALT + TAB",     cycle)

-- Workspaces ("desktops" 1-9)
for i = 1, 9 do
    hl.bind(mod .. " + " .. i,           hl.dsp.focus({ workspace = i }))
    hl.bind(mod .. " + SHIFT + " .. i,   hl.dsp.window.move({ workspace = i }))
end
hl.bind(mod .. " + CTRL + left",  hl.dsp.focus({ workspace = "e-1" }))
hl.bind(mod .. " + CTRL + right", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mod .. " + mouse_down",   hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mod .. " + mouse_up",     hl.dsp.focus({ workspace = "e-1" }))
hl.bind(mod .. " + S",            hl.dsp.workspace.toggle_special("scratch"))
hl.bind(mod .. " + SHIFT + S",    hl.dsp.window.move({ workspace = "special:scratch" }))

-- Mouse
hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Session
hl.bind(mod .. " + L",         hl.dsp.exec_cmd("loginctl lock-session"))      -- lock screen
hl.bind(mod .. " + SHIFT + E", hl.dsp.exec_cmd(S .. "powermenu.sh"))
hl.bind(mod .. " + SHIFT + R", hl.dsp.exec_cmd("hyprctl reload"))

-- Look & feel macros
hl.bind(mod .. " + RETURN",    hl.dsp.exec_cmd(S .. "transparency.sh"))       -- transparency on/off
hl.bind(mod .. " + SHIFT + T", hl.dsp.exec_cmd(S .. "theme.sh toggle"))       -- light/dark now (auto-sync resumes at next sunrise/sunset)
hl.bind(mod .. " + M",         hl.dsp.exec_cmd("swaync-client -t -sw"))       -- notifications + control centre
hl.bind(mod .. " + ALT + M",   hl.dsp.exec_cmd("swaync-client -d -sw"))       -- do not disturb
hl.bind(mod .. " + SHIFT + V", hl.dsp.exec_cmd(S .. "clipboard.sh"))          -- clipboard history
hl.bind(mod .. " + COMMA",         hl.dsp.exec_cmd(S .. "hyprsonic-settings.py"))   -- settings app
hl.bind(mod .. " + SLASH",     hl.dsp.exec_cmd(S .. "cheatsheet.sh"))         -- shortcut cheat sheet

-- Screenshots (Super+Shift+3/4 are "send window to desktop 3/4", so these use Print)
hl.bind("Print",               hl.dsp.exec_cmd(S .. "screenshot.sh area"))
hl.bind("SHIFT + Print",       hl.dsp.exec_cmd(S .. "screenshot.sh full"))
hl.bind(mod .. " + Print",     hl.dsp.exec_cmd(S .. "screenshot.sh area"))

-- Hardware keys (ThinkPad)
hl.bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true })
hl.bind("XF86AudioMute",         hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true })
hl.bind("XF86AudioMicMute",      hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   { locked = true })
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"),                  { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"),                  { locked = true, repeating = true })
hl.bind("XF86AudioNext",         hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPrev",         hl.dsp.exec_cmd("playerctl previous"),   { locked = true })
hl.bind("XF86AudioPlay",         hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPause",        hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
