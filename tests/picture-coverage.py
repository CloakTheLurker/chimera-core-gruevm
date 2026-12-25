#!/usr/bin/env python3
"""Checks that a 32-bit TGA picture has both coloured picture pixels and
bright text/font pixels, so a graphical Glk test cannot pass on a blank or
text-only screen.

usage: picture-coverage.py <tga> <min-colours> <min-colour-pixels> <min-bright-pixels>
"""
import struct
import sys


def read_tga(d):
    w, h = struct.unpack("<HH", d[12:16])
    if d[16] != 32:
        sys.exit(f"a TGA of {d[16]} bits a pixel")
    px = d[18 + d[0]:18 + d[0] + w * h * 4]
    for i in range(0, len(px), 4):
        # TGA stores BGR(A)
        yield px[i + 2], px[i + 1], px[i]


if len(sys.argv) != 5:
    sys.exit(__doc__)
path, min_colours, min_colour_px, min_bright_px = (
    sys.argv[1], int(sys.argv[2]), int(sys.argv[3]), int(sys.argv[4]))
d = open(path, "rb").read()
w, h = struct.unpack("<HH", d[12:16])
colours = set()
colour_px = bright_px = 0
for r, g, b in read_tga(d):
    colours.add((r, g, b))
    if max(r, g, b) - min(r, g, b) >= 24:
        colour_px += 1
    if min(r, g, b) >= 200:
        bright_px += 1
if len(colours) < min_colours or colour_px < min_colour_px or bright_px < min_bright_px:
    sys.exit(f"{w}x{h}: {len(colours)} colours, {colour_px} coloured and "
             f"{bright_px} bright pixels (wanted {min_colours}, {min_colour_px}, {min_bright_px})")
print(f"{w}x{h}: {len(colours)} colours, {colour_px} coloured and {bright_px} bright pixels")
