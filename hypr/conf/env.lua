-- Cursor (Qogir-Dark ships XCursor only, no hyprcursor build)
hl.env("XCURSOR_THEME", "Qogir-Dark")
hl.env("XCURSOR_SIZE", "24")

-- Toolkits
hl.env("GDK_BACKEND", "wayland,x11")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
hl.env("QT_AUTO_SCREEN_SCALE_FACTOR", "1")
hl.env("CLUTTER_BACKEND", "wayland")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")
hl.env("MOZ_ENABLE_WAYLAND", "1")

-- Hybrid GPU: the first AQ_DRM_DEVICES entry renders. The external ports sit on the NVIDIA card, so with
-- a monitor plugged in at login NVIDIA renders (no Intel->NVIDIA copy); otherwise Intel renders and NVIDIA can sleep.
-- Same rule as niri/render-gpu.sh. Decided once at startup: replugging later needs a relogin.
-- Stable names come from ~/dotfiles/udev/70-gpu-names.rules; cardN numbers can swap between boots.
-- Skipped until the rule is installed, so a missing symlink can never block startup.
local igpu, dgpu = "/dev/dri/intel-igpu", "/dev/dri/nvidia-dgpu"
local function exists(p) local f = io.open(p) if f then f:close() return true end return false end
local function external_connected()
    local ok, out = pcall(function()
        local p = assert(io.popen("cat /sys/class/drm/card*-DP-*/status /sys/class/drm/card*-HDMI-*/status 2>/dev/null"))
        local s = p:read("*a")
        p:close()
        return s
    end)
    return ok and ("\n" .. out):find("\nconnected") ~= nil
end
if exists(igpu) and exists(dgpu) then
    if external_connected() then
        hl.env("AQ_DRM_DEVICES", dgpu .. ":" .. igpu)
    else
        hl.env("AQ_DRM_DEVICES", igpu .. ":" .. dgpu)
    end
end
hl.env("LIBVA_DRIVER_NAME", "iHD")
