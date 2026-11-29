local scripts = os.getenv("HOME") .. "/.config/hypr/scripts"

hl.on("hyprland.start", function()
    hl.exec_cmd(scripts .. "/wallpaper.sh restore")
    hl.exec_cmd("qs")
    hl.exec_cmd("hypridle")
    -- polkit prompts come from the Quickshell agent (modules/polkit); only one agent can register.
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
    hl.exec_cmd("pypr")
    hl.exec_cmd("blueman-applet")
    hl.exec_cmd("kdeconnectd")
    hl.exec_cmd("mcontrolcenter")
end)
