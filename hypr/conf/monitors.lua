hl.monitor({
    output   = "eDP-1",
    mode     = "1920x1080@144",
    position = "0x0",
    scale    = "1",
})

-- External monitor: wired to the NVIDIA GPU.
hl.monitor({
    output   = "DP-1",
    mode     = "1920x1080@100",
    position = "1920x0",
    scale    = "1",
})

-- Any other monitor (another machine, a projector): its preferred mode, placed automatically.
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = "auto",
})
