-- The external monitor is the main screen, so it sits on the left and the laptop panel to its right.
hl.monitor({
    output   = "eDP-1",
    mode     = "1920x1080@144",
    position = "1920x0",
    scale    = "1",
})

-- External monitor: wired to the NVIDIA GPU.
hl.monitor({
    output   = "DP-1",
    mode     = "1920x1080@100",
    position = "0x0",
    scale    = "1",
})

-- Workspaces 1-5 live on the external monitor, 6-10 on the laptop panel.
-- With the external monitor unplugged, Hyprland keeps them all on the panel.
for i = 1, 10 do
    hl.workspace_rule({
        workspace = tostring(i),
        monitor   = i <= 5 and "DP-1" or "eDP-1",
        default   = (i == 1 or i == 6),
    })
end

-- Any other monitor (another machine, a projector): its preferred mode, placed automatically.
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = "auto",
})
