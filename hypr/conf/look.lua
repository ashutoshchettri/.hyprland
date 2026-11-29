-- Minimal and fast: no borders, no shadows, short animations.
-- Light frosted blur behind every translucent surface: windows, foot and the Quickshell layers (see rules.lua).
hl.config({
    general = {
        gaps_in     = 3,
        gaps_out    = 6,
        border_size = 0,
        resize_on_border = false,
        allow_tearing    = false,
        layout           = "dwindle",
    },
    decoration = {
        rounding = 16, -- same radius as the bar pills (32 px tall)
        -- Windows stay opaque: translucent windows force Hyprland to redraw everything
        -- behind them every frame on both screens (the iGPU composites both). foot
        -- draws its own blurred translucent background instead.
        shadow   = { enabled = false },
        blur     = {
            enabled    = true,
            size       = 5,     -- 2 passes is much cheaper on the iGPU; a slightly larger radius keeps the look
            passes     = 2,
            noise      = 0.02,  -- slight grain keeps it from looking like plastic
            contrast   = 1.0,
            brightness = 0.9,
            vibrancy   = 0.2,   -- keeps wallpaper colors alive under the blur
        },
    },
    dwindle = {
        preserve_split = true,
    },
    animations = {
        enabled = 1,
    },
})

hl.curve("snap", { type = "bezier", points = { { 0.2, 0.9 }, { 0.1, 1.0 } } })

hl.animation({ leaf = "windows",     enabled = 1, speed = 2, bezier = "snap", style = "popin 90%" })
hl.animation({ leaf = "fade",        enabled = 1, speed = 2, bezier = "snap" })
hl.animation({ leaf = "workspaces",  enabled = 1, speed = 2, bezier = "snap", style = "slide" })
hl.animation({ leaf = "layers",      enabled = 1, speed = 2, bezier = "snap", style = "fade" })
hl.animation({ leaf = "border",      enabled = 0 })
hl.animation({ leaf = "borderangle", enabled = 0 })
