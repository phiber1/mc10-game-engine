#!/usr/bin/env python3
"""rg6view.py: an RG6 screen (6,144 bytes: 192 lines of 32) as a PNG, the
way a display shows its artifact colors.

    rg6view.py SCREEN.bin OUT.png                     crisp: pair colors
    rg6view.py SCREEN.bin OUT.png --lut TABLE.json    soft: a 5-dot table
                                    [--glow G]        ... and a glow (0-1)
    rg6view.py SCREEN.bin OUT.png --both --lut TABLE.json [--glow G]
                                                      side by side

crisp: each pair of dots one of four colors (00 black, 01 blue, 10
orange, 11 white), as VMC10 shows them, and as digital adapters (CoCoVGA,
HDMI) likely do: literal pixels, no blending.

soft: each dot's color from its phase and the two dots each side of it
(a CRT decodes color from a stretch of the signal, so neighbors tint
each other: fine patterns blend into other shades), from a table: JSON,
keys "P" + five dots ("001100": phase 0, dots 0 1 1 0 0), values RGB.
Such a table can be measured from any display's or emulator's picture of
the engine's test card (bench/testcard.asm), which shows every case.
--glow spreads each dot into its neighbors and the lines into each other
(a CRT's glow, its scanlines' blur): an approximation, 0 off.

Output: 2x2 pixels a dot (512x384), or 1032x384 with --both.

Public domain (Unlicense)."""
import json
import sys
from PIL import Image

PAIR = {0: (16, 16, 16), 1: (48, 120, 216), 2: (216, 136, 80), 3: (240, 240, 240)}


def dots(scr, y):
    out = []
    for b in scr[y * 32:(y + 1) * 32]:
        out += [(b >> (7 - i)) & 1 for i in range(8)]
    return out


def crisp(scr):
    img = Image.new('RGB', (256, 192))
    px = img.load()
    for y in range(192):
        d = dots(scr, y)
        for k in range(0, 256, 2):
            c = PAIR[d[k] * 2 + d[k + 1]]
            px[k, y] = px[k + 1, y] = c
    return img.resize((512, 384), Image.NEAREST)


def soft(scr, lut, glow):
    rows = []
    for y in range(192):
        d = dots(scr, y)
        row = []
        for k in range(256):
            key = str(k % 2) + ''.join(str(d[k + j]) if 0 <= k + j < 256 else '0' for j in (-2, -1, 0, 1, 2))
            row.append(lut[key])
        rows.append(row)
    big = [[None] * 512 for _ in range(384)]
    for y in range(192):
        for x in range(256):
            for dy in (0, 1):
                for dx in (0, 1):
                    big[2 * y + dy][2 * x + dx] = rows[y][x]
    if glow:
        # each pixel takes glow of its neighbors (a small cross), the second
        # row of each line dimmed a little and spread from the lines beside
        out = [[None] * 512 for _ in range(384)]
        for y in range(384):
            for x in range(512):
                c = big[y][x]
                acc = [v * (1 - glow) for v in c]
                n = [big[y][max(0, x - 1)], big[y][min(511, x + 1)],
                     big[max(0, y - 1)][x], big[min(383, y + 1)][x]]
                for m in n:
                    for j in range(3):
                        acc[j] += m[j] * glow / 4
                if y % 2:
                    acc = [v * (1 - glow * 0.3) for v in acc]
                out[y][x] = tuple(int(min(255, v)) for v in acc)
        big = out
    img = Image.new('RGB', (512, 384))
    px = img.load()
    for y in range(384):
        for x in range(512):
            px[x, y] = tuple(int(v) for v in big[y][x])
    return img


def main():
    args = sys.argv[1:]
    scr = open(args[0], 'rb').read()[:6144]
    out = args[1]
    lut = json.load(open(args[args.index('--lut') + 1])) if '--lut' in args else None
    glow = float(args[args.index('--glow') + 1]) if '--glow' in args else 0.0
    if '--both' in args:
        a, b = crisp(scr), soft(scr, lut, glow)
        img = Image.new('RGB', (1032, 384), (90, 90, 90))
        img.paste(a, (0, 0))
        img.paste(b, (520, 0))
    elif lut:
        img = soft(scr, lut, glow)
    else:
        img = crisp(scr)
    img.save(out)


main()
