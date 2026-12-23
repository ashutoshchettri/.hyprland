#!/usr/bin/env python3
"""Build a monospaced copy of Google Sans Rounded for the terminal (needs fontTools).

Terminals give every character one cell, and the original is proportional.
Wide glyphs are squeezed into the cell, narrow ones are centred in it.
"""
import sys

from fontTools.pens.recordingPen import DecomposingRecordingPen
from fontTools.pens.transformPen import TransformPen
from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools.ttLib import TTFont

FAMILY = "Google Sans Rounded Mono"

font = TTFont(sys.argv[1])
cell = round(font["head"].unitsPerEm * 0.6)
glyphs, metrics = font.getGlyphSet(), font["hmtx"].metrics

built = {}
for name in font.getGlyphOrder():
    advance = metrics[name][0]
    outline = DecomposingRecordingPen(glyphs)
    glyphs[name].draw(outline)
    scale = min(1, cell / advance) if advance else 1
    shift = (cell - advance * scale) / 2 if advance else 0
    pen = TTGlyphPen(None)
    outline.replay(TransformPen(pen, (scale, 0, 0, 1, shift, 0)))
    built[name] = (pen.glyph(), cell if advance else 0)

for name, (glyph, advance) in built.items():
    glyph.recalcBounds(font["glyf"])
    font["glyf"][name] = glyph
    metrics[name] = (advance, getattr(glyph, "xMin", 0))

# Kerning, hinting and device metrics describe the old widths.
for table in ("GPOS", "kern", "hdmx", "LTSH", "VDMX", "fpgm", "prep", "cvt "):
    if table in font:
        del font[table]
font["post"].isFixedPitch = 1
font["OS/2"].panose.bProportion = 9
font["OS/2"].xAvgCharWidth = cell
for record in font["name"].names:
    if record.nameID in (1, 4, 16):
        record.string = FAMILY
    elif record.nameID == 6:
        record.string = FAMILY.replace(" ", "")

font.save(sys.argv[2])
assert {w for w, _ in TTFont(sys.argv[2])["hmtx"].metrics.values()} <= {0, cell}
