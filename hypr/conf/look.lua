-- Minimal and fast: no borders, no shadows, smooth ease-out animations.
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
        rounding = 16, -- same radius as the shell (Style.radius)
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

-- ease-out-quint: fast start, long soft settle (same curve as mango).
hl.curve("quint", { type = "bezier", points = { { 0.22, 1.0 }, { 0.36, 1.0 } } })

hl.animation({ leaf = "windowsIn",   enabled = 1, speed = 2.8, bezier = "quint", style = "popin 90%" })
hl.animation({ leaf = "windowsOut",  enabled = 1, speed = 2, bezier = "quint", style = "popin 90%" })
hl.animation({ leaf = "windowsMove", enabled = 1, speed = 2.8, bezier = "quint" })
hl.animation({ leaf = "fade",        enabled = 1, speed = 2.4,  bezier = "quint" })
hl.animation({ leaf = "workspaces",  enabled = 1, speed = 3.2,  bezier = "quint", style = "slide" })
hl.animation({ leaf = "specialWorkspace", enabled = 1, speed = 3.2, bezier = "quint", style = "slidevert" })
hl.animation({ leaf = "layers",      enabled = 1, speed = 2.4,  bezier = "quint", style = "fade" })
hl.animation({ leaf = "border",      enabled = 0 })
hl.animation({ leaf = "borderangle", enabled = 0 })
