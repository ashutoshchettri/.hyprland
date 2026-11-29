local term = "^(foot|footclient)$"

-- Floating dialogs and utility windows
hl.window_rule({ match = { title = "^(Authentication Required)$" }, float = true, center = true })
hl.window_rule({ match = { class = "^(xdg-desktop-portal-gtk)$" }, float = true, size = "monitor_w*0.7 monitor_h*0.7" })
hl.window_rule({ match = { class = "^(pavucontrol|org.pulseaudio.pavucontrol)$" }, float = true, size = "monitor_w*0.6 monitor_h*0.7" })
hl.window_rule({ match = { class = "^(com.gabm.satty)$" }, float = true, size = "monitor_w*0.6 monitor_h*0.6" })
hl.window_rule({ match = { class = "^(localsend)$" }, float = true, size = "monitor_w*0.4 monitor_h*0.4" })
hl.window_rule({ match = { class = "^(org.kde.kcalc)$" }, float = true, size = "monitor_w*0.3 monitor_h*0.55" })

-- foot draws its own translucent background (alpha in the matugen template) with
-- solid text; keep the window itself opaque so the text doesn't fade too.
hl.window_rule({ match = { class = term }, opacity = "1.0 override 1.0 override" })

-- Terminals launched by title (see binds.lua)
hl.window_rule({ match = { class = term, title = "^(floating)$" }, float = true, size = "monitor_w*0.55 monitor_h*0.75" })
hl.window_rule({ match = { class = term, title = "^(yazi)$" }, float = true, center = true, size = "monitor_w*0.6 monitor_h*0.6" })

-- Workspace assignment
hl.window_rule({ match = { class = term, title = "^(main)$" }, workspace = "1" })
hl.window_rule({ match = { class = "^(firefox|zen)$" }, workspace = "2" })
hl.window_rule({ match = { class = "^(code|code-url-handler|jetbrains-.+)$" }, workspace = "3" })
hl.window_rule({ match = { class = "^(com.obsproject.Studio)$" }, workspace = "3" })


-- Quickshell bar and panels are slightly translucent; blur what is behind them.
-- ignore_alpha skips the transparent gaps and anti-aliased edges around each shape.
-- no_anim: Quickshell animates its own panels; Hyprland's layer fade on top made
-- every open/close run two mismatched animations.
hl.layer_rule({ match = { namespace = "^qs-.*$" }, blur = true, ignore_alpha = 0.5, no_anim = true })
-- xray: blur only the wallpaper, not the windows behind. The bar only ever sits over the
-- wallpaper, so the drawers growing out of it must see the same backdrop or the same
-- colour comes out lighter on the bar than on the drawer. Also cheaper: the wallpaper
-- blur is cached instead of redone on every redraw (clock, island, visualizer).
hl.layer_rule({ match = { namespace = "^qs-.*$" }, xray = true })
