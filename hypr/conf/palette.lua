-- Tidepool — fixed palette.
-- Edge colors (teal, sand, red) sit at mid luminance: ~4.6:1 against both
-- pure black and pure white, so they stay visible on any wallpaper.
-- Ink colors are lighter variants for text on the palette's own dark surfaces.

return {
    bg       = "121618",
    surface  = "1a1f22",
    overlay  = "252c30",
    muted    = "5d6a6e",
    subtext  = "9aa5a6",
    text     = "d7dcd9",

    teal     = "458076",
    teal_hi  = "8fc7bb",
    teal_lo  = "1f3d38",
    teal_ink = "7fbfb2",

    sand     = "917037",
    sand_ink = "d4b27a",

    red      = "b15d5d",
    red_ink  = "e08f8a",
}
