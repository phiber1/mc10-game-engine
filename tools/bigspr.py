#!/usr/bin/env python3
"""bigspr.py: the big CG6 sprites for bench/ground.asm (bench/ground_spr.inc).

CG6: 4 pixels a byte, 2 bits each: 0 green, 1 yellow, 2 blue (the sky),
3 red.  Art below: '.' sky, G Y R; each drawn as its left half, mirrored.

Each sprite is compiled, for each of the 4 pixel shifts within a byte, to
straight-line code: entered with X = the screen address of its top-left
byte, it stores its bytes with LDD #/STD n,X (LDAA #/STAA n,X for a lone
byte), moving X on by 224 every 7 rows.  Uses A, B, X.

  ship  the player's ship from behind: 32x16, with a column of sky either
        side, so a move of up to 4 pixels a frame erases itself: every byte
        is stored.
  al    an alien saucer, 32x16 at its nearest, scaled to 8x4, 12x6, 16x8,
        24x12 and 32x16 as it approaches; bytes all sky are skipped, and
        each image has an erasing routine too, storing sky where it
        stores (the program erases every object's old place first).
  ps/as your shots and the aliens', 8x4 at their nearest.

  sh    the ship again at the alien's five sizes (skipping sky), for the
        end of a level, as it pulls away.

And the approach: an object's nearness step 0-63, far to near: its size
and the scale of its offsets (256 / distance); and sin64, for the aliens'
loops.

    python3 tools/bigspr.py > bench/ground_spr.inc
"""

SHIP = [
    "...............Y",
    "...............Y",
    "..............YY",
    ".............YGG",
    "...........YYGGG",
    ".........YYYYGGG",
    ".......YYYYYYYYY",
    "......YYYGGGGYYY",
    ".....YYYGRRRRGYY",
    "...YYYYYGRYYRGYY",
    ".YYYYYYYGRYYRGYY",
    "YYYYYYYYGRRRRGYY",
    "YYYYYYYYYGGGGYYY",
    ".......YYYYYYYYY",
    ".........YYYYYYY",
    "...........YYYYY",
]
ALIEN = [
    "...........GGGGG",
    ".........GGGGGGG",
    "........GGYYGGGG",
    "........GYYYYGGG",
    ".....RRRRRRRRRRR",
    "...RRRRRRRRRRRRR",
    ".RRRYYRRRYYRRRYY",
    "RRRRYYRRRYYRRRYY",
    ".RRRRRRRRRRRRRRR",
    "...RRRRRRRRRRRRR",
    ".....GG....GG...",
    "....GG.....GG...",
    "...GG......GG...",
    "..GG.......GG...",
    ".GG........GG...",
    "GG.........GG...",
]
PSHOT = [                           # your shot, 8x4 at its nearest
    "..RY",
    ".RYY",
    ".RYY",
    "..RY",
]
ASHOT = [                           # an alien's
    "..GY",
    ".GYY",
    ".GYY",
    "..GY",
]
SKY = 2
COL = {'.': SKY, 'G': 0, 'Y': 1, 'R': 3}
SIZES = [8, 12, 16, 24, 32]         # the alien's widths (heights half)


def full(half):
    return [[COL[c] for c in row + row[::-1]] for row in half]


def scale(img, w, h):
    """w x h: each pixel the commonest non-sky color of its source block
    (sky if the block is mostly sky)"""
    H, W = len(img), len(img[0])
    out = []
    for y in range(h):
        row = []
        for x in range(w):
            y0, y1 = y * H // h, max(y * H // h + 1, (y + 1) * H // h)
            x0, x1 = x * W // w, max(x * W // w + 1, (x + 1) * W // w)
            cnt = {}
            for yy in range(y0, y1):
                for xx in range(x0, x1):
                    cnt[img[yy][xx]] = cnt.get(img[yy][xx], 0) + 1
            n = (y1 - y0) * (x1 - x0)
            sky = cnt.pop(SKY, 0)
            row.append(SKY if not cnt or sky * 2 > n else max(cnt, key=cnt.get))
        out.append(row)
    return out


def shifted(img, s, wb):
    """rows of wb bytes: img shifted s pixels right, sky around"""
    rows = []
    for r in img:
        px = [SKY] * s + r + [SKY] * (wb * 4 - s - len(r))
        rows.append([(px[i] << 6) | (px[i + 1] << 4) | (px[i + 2] << 2) | px[i + 3]
                     for i in range(0, wb * 4, 4)])
    return rows


def wbytes(w):
    """bytes stored for a sprite w pixels wide, at any of the 4 shifts"""
    return (w + 3 + 3) // 4


def compile_erase(name, rows):
    """name: sky ($AA) where the sprite's code stores a byte"""
    sky = SKY * 0x55
    print(f"{name}:")
    print("                ldd     #$AAAA")
    base = 0
    for y, r in enumerate(rows):
        if y and y % 7 == 0:
            print("                ldab    #224")
            print("                abx")
            print("                ldab    #$AA")
            base += 224
        off = y * 32 - base
        i = 0
        while i < len(r):
            if r[i] == sky:
                i += 1
                continue
            if i + 1 < len(r) and r[i + 1] != sky:
                print(f"                std     {off + i},x")
                i += 2
            else:
                print(f"                staa    {off + i},x")
                i += 1
    print("                rts")


def compile_(name, rows, skip_sky):
    sky = SKY * 0x55
    print(f"{name}:")
    base = 0
    for y, r in enumerate(rows):
        if y and y % 7 == 0:
            print("                ldab    #224")
            print("                abx")
            base += 224
        off = y * 32 - base
        i = 0
        while i < len(r):
            if skip_sky and r[i] == sky:
                i += 1
                continue
            if i + 1 < len(r) and not (skip_sky and r[i + 1] == sky):
                print(f"                ldd     #${r[i]:02X}{r[i + 1]:02X}")
                print(f"                std     {off + i},x")
                i += 2
            else:
                print(f"                ldaa    #${r[i]:02X}")
                print(f"                staa    {off + i},x")
                i += 1
    print("                rts")


print("; ground_spr.inc: made by tools/bigspr.py: the big sprites (see the tool)")
ship = full(SHIP)
ship = [[SKY] * 4 + r + [SKY] * 4 for r in ship]     # a column of sky each side
SHIP_WB = 11
for s in range(4):
    compile_(f"ship_s{s}", shifted(ship, s, SHIP_WB), False)
print("ship_tab:       fdb     ship_s0,ship_s1,ship_s2,ship_s3")
print(f"SHIP_W          equ     {len(ship[0])}            ; pixels, with its sky columns")
print(f"SHIP_H          equ     {len(ship)}")

def sized(name, img, sizes=SIZES):
    """name<k>_s<s>: img at each of sizes (width; height half), for each
    shift (sky bytes skipped), and name<k>_e<s> its erasing; the tables,
    and name_desc: fdb name_tab, name_w, name_wb, name_h, name_etab"""
    for k, w in enumerate(sizes):
        sim = scale(img, w, max(1, w // 2))
        for s in range(4):
            rows = shifted(sim, s, wbytes(w))
            compile_(f"{name}{k}_s{s}", rows, True)
            compile_erase(f"{name}{k}_e{s}", rows)
    for t, suf in (("tab", "s"), ("etab", "e")):
        print(f"{name}_{t}:")
        for k in range(len(sizes)):
            print("                fdb     " + ",".join(f"{name}{k}_{suf}{s}" for s in range(4)))
    pad = lambda lab: lab + ":" + " " * max(1, 15 - len(lab))
    print(pad(f"{name}_w") + "fcb     " + ",".join(str(w) for w in sizes))
    print(pad(f"{name}_wb") + "fcb     " + ",".join(str(wbytes(w)) for w in sizes))
    print(pad(f"{name}_h") + "fcb     " + ",".join(str(max(1, w // 2)) for w in sizes))
    print(pad(f"{name}_desc") + f"fdb     {name}_tab,{name}_w,{name}_wb,{name}_h,{name}_etab")


sized("sh", full(SHIP))         # the ship pulling away (the level's end)

sized("al", full(ALIEN))         # the aliens
sized("ps", full(PSHOT), [2, 2, 4, 6, 8])   # the shots
sized("as", full(ASHOT), [2, 2, 4, 6, 8])

# the approach: distance 4 (far) to 1 (near); width 32 / distance
size, recip = [], []
for z in range(64):
    d = 4 - 3 * z / 63
    w = 32 / d
    size.append(min(range(len(SIZES)), key=lambda k: abs(SIZES[k] - w)))
    recip.append(min(255, round(256 / d)))
for name, t in (("pz_size", size), ("pz_recip", recip)):
    print(f"{name}:")
    for i in range(0, 64, 16):
        print("                fcb     " + ",".join(str(v) for v in t[i:i + 16]))

# sin64: 64 sin(2 pi i / 256), signed bytes (the aliens' loops)
import math
print("sin64:")
for i in range(0, 256, 16):
    print("                fcb     " + ",".join(str(round(64 * math.sin(2 * math.pi * j / 256)) & 0xFF)
                                          for j in range(i, i + 16)))
