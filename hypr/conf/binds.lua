local mod     = "SUPER"
local scripts = os.getenv("HOME") .. "/.config/hypr/scripts"
local term    = "foot"

-- bind(keys, dispatcher, description, extra options)
-- Descriptions feed the SUPER+SHIFT+H help menu.
local function bind(keys, dsp, desc, opts)
    opts = opts or {}
    opts.description = desc
    hl.bind(keys, dsp, opts)
end
local function exec(cmd) return hl.dsp.exec_cmd(cmd) end
local function sh(name) return exec(scripts .. "/" .. name) end
local media     = { locked = true }
local media_rep = { locked = true, repeating = true }

-- Apps
bind(mod .. " + Return",         exec(term .. " --title main"),     "Terminal")
bind(mod .. " + SHIFT + Return", exec(term .. " --title floating"), "Terminal (floating)")
bind(mod .. " + E",              exec("nemo"),                      "File manager")
bind(mod .. " + SHIFT + E",      exec(term .. " --title yazi yazi"), "Yazi")
bind(mod .. " + B",              exec("firefox"),                   "Browser")
bind(mod .. " + SHIFT + B",      exec("firefox --private-window"),  "Browser (private)")
bind(mod .. " + C",              exec("code"),                      "VS Code")
bind(mod .. " + A",              exec("pypr toggle term"),          "Dropdown terminal")

-- Menus
bind(mod .. " + D",         exec("qs ipc call launcher toggle"), "App launcher")
bind(mod .. " + SHIFT + D", exec("qs ipc call launcher emoji"),     "Emoji picker")
bind(mod .. " + Tab",       exec("qs ipc call launcher windows"),   "Window switcher")
bind(mod .. " + ALT + C",   exec("qs ipc call launcher clipboard"), "Clipboard history (clear it from there)")
bind(mod .. " + SHIFT + H", exec("qs ipc call launcher keybinds"),  "Keybind help")
bind(mod .. " + CTRL + E",  exec("qs ipc call edit toggle"),       "Edit dotfiles")
bind("Print",               exec("qs ipc call screenshot toggle"), "Screenshot")

-- Wallpaper
bind(mod .. " + W",                sh("wallpaper.sh random"), "Random wallpaper")
bind(mod .. " + SHIFT + W",        exec("qs ipc call launcher wallpapers"), "Pick wallpaper")

-- Session
bind(mod .. " + X",         exec("qs ipc call power toggle"),     "Power menu")
bind(mod .. " + SHIFT + L", exec("loginctl lock-session"), "Lock screen")
bind(mod .. " + CTRL + R",  exec("hyprctl reload && notify-send 'Hyprland' 'Config reloaded'"), "Reload Hyprland")
bind("CTRL + Escape",       exec("qs kill; qs -d"), "Restart shell")

-- Windows
bind(mod .. " + Q",         hl.dsp.window.close(),                     "Close window")
bind(mod .. " + V",         hl.dsp.window.float({ action = "toggle" }), "Toggle floating")
bind(mod .. " + F",         hl.dsp.window.fullscreen(),                "Fullscreen")
bind(mod .. " + P",         hl.dsp.window.pseudo(),                    "Pseudotile")
bind(mod .. " + G",         hl.dsp.group.toggle(),                     "Toggle group")
bind(mod .. " + M",         hl.dsp.layout("splitratio 0.3"),           "Grow split")
bind("ALT + Tab",           hl.dsp.window.cycle_next(),                "Cycle windows")
bind(mod .. " + N",         exec("pypr toggle_special minimized"),     "Minimize window")
bind(mod .. " + SHIFT + N", hl.dsp.workspace.toggle_special("minimized"), "Show minimized")
bind(mod .. " + Z",         exec("pypr zoom"),                         "Zoom toggle")
bind(mod .. " + SHIFT + Z", exec("pypr zoom ++0.5"),                   "Zoom in")

-- Focus / move / resize  (h j k l = left down up right)
local dirs = { h = "left", j = "down", k = "up", l = "right" }  -- dir names double as arrow keysyms
local step = { h = { -50, 0 }, j = { 0, 50 }, k = { 0, -50 }, l = { 50, 0 } }
for key, dir in pairs(dirs) do
    bind(mod .. " + " .. key,        hl.dsp.focus({ direction = dir }),       "Focus " .. dir)
    bind(mod .. " + " .. dir,        hl.dsp.focus({ direction = dir }),       "Focus " .. dir)
    bind(mod .. " + CTRL + " .. key, hl.dsp.window.move({ direction = dir }), "Move window " .. dir)
    bind(mod .. " + ALT + " .. key,
        hl.dsp.window.resize({ x = step[key][1], y = step[key][2], relative = true }),
        "Resize " .. dir, { repeating = true })
end

-- Workspaces 1-10 (key 0 = 10)
for i = 1, 10 do
    local key = i % 10
    bind(mod .. " + " .. key,         hl.dsp.focus({ workspace = i }),                     "Workspace " .. i)
    bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }),               "Move to workspace " .. i)
    bind(mod .. " + ALT + " .. key,   hl.dsp.window.move({ workspace = i, silent = true }), "Send to workspace " .. i)
end
bind(mod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }), "Next workspace")
bind(mod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }), "Previous workspace")
bind(mod .. " + mouse:272",  hl.dsp.window.drag(),   "Drag window",   { mouse = true })
bind(mod .. " + mouse:273",  hl.dsp.window.resize(), "Resize window", { mouse = true })

-- Monitors: , = previous, . = next
bind(mod .. " + comma",           hl.dsp.focus({ monitor = "-1" }),         "Focus previous monitor")
bind(mod .. " + period",          hl.dsp.focus({ monitor = "+1" }),         "Focus next monitor")
bind(mod .. " + SHIFT + comma",   hl.dsp.window.move({ monitor = "-1" }),   "Move window to previous monitor")
bind(mod .. " + SHIFT + period",  hl.dsp.window.move({ monitor = "+1" }),   "Move window to next monitor")

-- Media / brightness (also work on the lockscreen).
-- The shell OSD sees volume changes on its own (PipeWire events); brightness needs a push.
local sink = "@DEFAULT_AUDIO_SINK@"
local vol_up   = exec("wpctl set-mute " .. sink .. " 0 && wpctl set-volume -l 1.5 " .. sink .. " 5%+")
local vol_down = exec("wpctl set-mute " .. sink .. " 0 && wpctl set-volume " .. sink .. " 5%-")
local vol_mute = exec("wpctl set-mute " .. sink .. " toggle")
local osd = " && qs ipc call brightness refresh"
local br_up    = exec("brightnessctl -e4 -n2 set 5%+" .. osd)
local br_down  = exec("brightnessctl -e4 -n2 set 5%-" .. osd)

bind("XF86AudioMute",         vol_mute, "Mute",            media)
bind("XF86AudioLowerVolume",  vol_down, "Volume down",     media_rep)
bind("XF86AudioRaiseVolume",  vol_up,   "Volume up",       media_rep)
bind("F9",                    vol_mute, "Mute",            media)
bind("F10",                   vol_down, "Volume down",     media_rep)
bind("F11",                   vol_up,   "Volume up",       media_rep)
bind("XF86AudioMicMute",      exec("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), "Mute mic", media)
bind("XF86AudioPlay",         exec("playerctl play-pause"),    "Play/pause",      media)
bind("XF86AudioPause",        exec("playerctl play-pause"),    "Play/pause",      media)
bind("XF86AudioNext",         exec("playerctl next"),          "Next track",      media)
bind("XF86AudioPrev",         exec("playerctl previous"),      "Previous track",  media)
bind("XF86MonBrightnessUp",   br_up,    "Brightness up",   media_rep)
bind("XF86MonBrightnessDown", br_down,  "Brightness down", media_rep)
bind("F4",                    br_up,    "Brightness up",   media_rep)
bind("F3",                    br_down,  "Brightness down", media_rep)
