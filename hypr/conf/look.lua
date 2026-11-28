-- Minimal and fast: no borders, no shadows, short animations. Blur is on but only rofi is translucent (see rules.lua).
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
        rounding = 8,
        shadow   = { enabled = false },
        blur     = { enabled = true, size = 8, passes = 3 },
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
