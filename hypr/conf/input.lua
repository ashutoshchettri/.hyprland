hl.config({
    input = {
        kb_layout          = "us",
        numlock_by_default = true,
        repeat_delay       = 200,
        repeat_rate        = 40,
        accel_profile      = "flat",
        follow_mouse       = 1,
        special_fallthrough = true,
        touchpad = {
            natural_scroll       = true,
            disable_while_typing = true,
            clickfinger_behavior = true,
            scroll_factor        = 0.5,
        },
    },
    misc = {
        force_default_wallpaper  = 0,
        disable_hyprland_logo    = true,
        disable_splash_rendering = true,
        vrr                      = 2,
        mouse_move_enables_dpms  = true,
        enable_swallow           = true,
        swallow_regex            = "^(foot|footclient)$",
        focus_on_activate        = false,
        middle_click_paste       = false,
    },
    binds = {
        workspace_back_and_forth = true,
        allow_workspace_cycles   = true,
    },
    cursor = {
        inactive_timeout    = 20,
        no_hardware_cursors = true,  -- required for the cursor to render on the NVIDIA output
        no_warps            = true,
    },
    xwayland = {
        force_zero_scaling = true,
    },
})

hl.gesture({
    fingers   = 3,
    direction = "horizontal",
    action    = "workspace",
})
