-- Minimal and fast: no borders, no shadows, short animations.
-- No compositor blur (CPU/GPU cost at 144 Hz).
hl.config({
    general = {
        gaps_in     = 5,
        gaps_out    = 5,
        border_size = 0,
        resize_on_border = false,
        allow_tearing    = false,
        layout           = "dwindle",
    },
    decoration = {
        rounding = 16, -- same radius as the bar pills (32 px tall)
        shadow   = { enabled = false },
        blur     = { enabled = false }, -- Hyprland's default is on
        -- No borders, so dim unfocused windows to show which one has focus.
        dim_inactive = true,
        dim_strength = 0.15,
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
hl.animation({ leaf = "specialWorkspace", enabled = 1, speed = 2, bezier = "snap", style = "slidevert" })
hl.animation({ leaf = "layers",      enabled = 1, speed = 2, bezier = "snap", style = "fade" })
hl.animation({ leaf = "border",      enabled = 0 })
hl.animation({ leaf = "borderangle", enabled = 0 })
