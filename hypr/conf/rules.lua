local term = "^foot$"

-- Floating dialogs and utility windows
hl.window_rule({ match = { title = "^(Authentication Required)$" }, float = true, center = true })
hl.window_rule({ match = { class = "^(xdg-desktop-portal-gtk)$" }, float = true, size = "monitor_w*0.7 monitor_h*0.7" })
hl.window_rule({ match = { class = "^(pavucontrol|org.pulseaudio.pavucontrol)$" }, float = true, size = "monitor_w*0.6 monitor_h*0.7" })
hl.window_rule({ match = { class = "^(org.quickshell)$", title = "^(Settings)$" }, float = true, center = true, size = "monitor_w*0.55 monitor_h*0.7" })
hl.window_rule({ match = { class = "^(com.gabm.satty)$" }, float = true, size = "monitor_w*0.6 monitor_h*0.6" })
hl.window_rule({ match = { class = "^(localsend)$" }, float = true, size = "monitor_w*0.4 monitor_h*0.4" })
hl.window_rule({ match = { class = "^(org.kde.kcalc)$" }, float = true, size = "monitor_w*0.3 monitor_h*0.55" })

-- Terminals launched by title (see binds.lua)
hl.window_rule({ match = { class = term, title = "^(floating)$" }, float = true, size = "monitor_w*0.55 monitor_h*0.75" })
hl.window_rule({ match = { class = term, title = "^(yazi)$" }, float = true, center = true, size = "monitor_w*0.6 monitor_h*0.6" })

-- Workspace assignment
hl.window_rule({ match = { class = term, title = "^(main)$" }, workspace = "1" })
hl.window_rule({ match = { class = "^(firefox|zen|helium)$" }, workspace = "2" })
hl.window_rule({ match = { class = "^(code|code-url-handler|jetbrains-.+)$" }, workspace = "3" })
hl.window_rule({ match = { class = "^(com.obsproject.Studio)$" }, workspace = "3" })


-- Keep the screen awake while anything is fullscreen (video, meetings)
hl.window_rule({ match = { class = ".*" }, idle_inhibit = "fullscreen" })

-- no_anim: Quickshell animates its own panels; Hyprland's layer fade on top made
-- every open/close run two mismatched animations.
hl.layer_rule({ match = { namespace = "^qs-.*$" }, no_anim = true })
