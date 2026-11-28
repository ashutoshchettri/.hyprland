local scripts = os.getenv("HOME") .. "/.config/hypr/scripts"

hl.on("hyprland.start", function()
    hl.exec_cmd(scripts .. "/wallpaper.sh restore")
    hl.exec_cmd("qs")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1")
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
    hl.exec_cmd("pypr")
    hl.exec_cmd("blueman-applet")
    hl.exec_cmd("kdeconnectd")
    hl.exec_cmd("mcontrolcenter")
end)
