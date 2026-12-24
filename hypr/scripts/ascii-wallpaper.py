#!/usr/bin/env python3
"""ascii-wallpaper.py color|mono|original: redraw the current wallpaper as text and apply it."""
import random
import re
import subprocess
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont, ImageOps

RAMP = "+*?xoaeSAO#%&8@"  # even the thinnest is readable: black areas show as text too
BACKGROUND = "#131317"  # Elara surface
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
    font = ImageFont.truetype(path, 10)
    w, h = 6, 11  # one character cell: about 32,000 of them on 1920x1080
    cols, rows = -(-SIZE[0] // w), -(-SIZE[1] // h)
    image = ImageOps.fit(Image.open(source).convert("RGB"), SIZE)
    image = image.filter(ImageFilter.UnsharpMask(radius=8, percent=160))  # outlines survive the glyphs
    light = ImageOps.autocontrast(image.convert("L"), cutoff=1).resize((cols, rows), Image.Resampling.BOX)

    glyphs = []
    for char in RAMP:
        glyph = Image.new("L", (w, h))
        ImageDraw.Draw(glyph).text((0, 0), char, font=font, fill=255)
        glyphs.append(glyph)
    mask = Image.new("L", SIZE)
    jitter = random.Random(0)  # or flat areas repeat one character like a grid
    for y in range(rows):
        for x in range(cols):
            index = light.getpixel((x, y)) * len(RAMP) // 256 + jitter.randint(-1, 2)
            mask.paste(glyphs[min(max(index, 0), len(RAMP) - 1)], (x * w, y * h))

    # The picture itself, dimmed, lies behind the characters, which are a lifted copy of it:
    # the lift keeps black areas readable.
    if style == "mono":
        gray = image.convert("L")
        back = ImageOps.colorize(gray, BACKGROUND, "#2a2940")
        front = ImageOps.colorize(gray, "#4a4870", "#e5e4ff")
    else:
        back = image.point(lambda v: v * 2 // 10)
        front = image.point(lambda v: min(round(255 * (v / 255) ** 0.65) + 26, 255))
    canvas = Image.composite(front, back, mask)
    canvas.save(out)

subprocess.run([str(HOME / ".config/hypr/scripts/wallpaper.sh"), "set", str(out)], check=True)
