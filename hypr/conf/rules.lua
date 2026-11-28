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

-- rofi: blur the wallpaper behind it (xray skips windows); ignore_alpha (just under the 0.65 tint) blurs only the solid area, so the anti-aliased corner ring never shows blur
hl.layer_rule({ match = { namespace = "^rofi$" }, blur = true, xray = true, ignore_alpha = 0.6 })

-- Quickshell bar and panels are slightly translucent; blur what is behind them.
-- ignore_alpha skips the transparent gaps and anti-aliased edges around each shape.
hl.layer_rule({ match = { namespace = "^qs-(bar|dashboard|launcher|power|sysmon|notifications|osd)$" }, blur = true, ignore_alpha = 0.5 })
