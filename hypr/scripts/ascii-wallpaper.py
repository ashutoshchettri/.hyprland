#!/usr/bin/env python3
"""ascii-wallpaper.py color|mono|original: redraw the current wallpaper as text and apply it."""
import re
import subprocess
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont, ImageOps, ImageStat

RAMP = " .:-=+*#%@"
BACKGROUND, PRIMARY = "#131317", "#c2c1ff"  # Elara surface and primary
SIZE = (1920, 1080)
HOME = Path.home()

style = sys.argv[1] if len(sys.argv) == 2 else ""
if style not in ("color", "mono", "original"):
    sys.exit(__doc__)

current = (HOME / ".cache/hypr/current_wallpaper").resolve(strict=True)
# The source's full name stays in the output's, so converting twice starts from the source again.
source = current.with_name(re.sub(r"\.ascii-(color|mono)\.png$", "", current.name))
if not source.is_file():
    sys.exit(f"original wallpaper is gone: {source}")
out = source

if style != "original":
    out = source.with_name(f"{source.name}.ascii-{style}.png")
    path = subprocess.check_output(["fc-match", "-f", "%{file}", "JetBrainsMono Nerd Font:bold"], text=True)
    font = ImageFont.truetype(path, 14)
    w, h = round(font.getlength("M")), 16
    cols, rows = SIZE[0] // w, SIZE[1] // h
    image = ImageOps.fit(Image.open(source).convert("RGB"), SIZE).resize((cols, rows), Image.Resampling.BOX)
    light = ImageOps.autocontrast(image.convert("L"), cutoff=1)
    # A bright picture would fill the screen with "@": draw its dark parts instead.
    if ImageStat.Stat(light).mean[0] > 127:
        light = ImageOps.invert(light)
    canvas = Image.new("RGB", SIZE, BACKGROUND)
    draw = ImageDraw.Draw(canvas)
    left, top = (SIZE[0] - cols * w) // 2, (SIZE[1] - rows * h) // 2
    for y in range(rows):
        for x in range(cols):
            value = light.getpixel((x, y))
            char = RAMP[value * len(RAMP) // 256]
            if char == " ":
                continue
            fill = PRIMARY
            if style == "color":
                rgb = image.getpixel((x, y))
                # Brighten dim pixels: thin glyphs look darker than a solid block.
                gain = min(255 / max(max(rgb), 1), 1.8)
                # Near black would vanish on the dark background.
                fill = tuple(int(c * gain) for c in rgb) if max(rgb) > 60 else PRIMARY
            draw.text((left + x * w, top + y * h), char, font=font, fill=fill)
    canvas.save(out)

subprocess.run([str(HOME / ".config/hypr/scripts/wallpaper.sh"), "set", str(out)], check=True)
