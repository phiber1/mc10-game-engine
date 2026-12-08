#!/usr/bin/env python3
"""hirise.py: the HI-RISE SPIES benchmark's building (bench/hirise_bld.inc).

The building as line patterns, as BUMPER JUMPER's road: every line of
the building is one of a few dozen 32-byte lines (RG6 artifact color:
128 pixels a line, 2 bits each), and the building is a table of pattern
numbers, a byte a row.  The benchmark scrolls by drawing only the screen
lines whose pattern changes.

    python3 tools/hirise.py > bench/hirise_bld.inc

Colors (artifact, at color phase 0): K black 00, B blue 01, O orange 10,
W white 11.

Public domain (Unlicense)."""

import random

FLOOR_H = 56            # lines a floor: slab, wall, frame tops, doors
SLAB, WALL, FRAME = 4, 10, 2
DOOR = FLOOR_H - SLAB - WALL - FRAME
NFLOORS = 12
SKY = 24                # rows of sky above the roof
ROOF = 8
STREET = 24             # rows below the ground floor
SHAFT_L, SHAFT_R = 56, 72   # the elevator shaft: pixels SHAFT_L .. SHAFT_R-1
CABLE = 63
DOOR_W, DOOR_STEP = 10, 13

K, B, O, W = 0, 1, 2, 3


def margin(f):
    """the building's margin (pixels each side) on floor f (0 = top)"""
    return 24 if f < 4 else 12 if f < 8 else 4


def doors(f):
    """the door columns (left pixels) on floor f: either side of the shaft"""
    m = margin(f)
    out = []
    x = SHAFT_L - 3 - DOOR_W
    while x >= m + 3:
        out.append(x)
        x -= DOOR_STEP
    x = SHAFT_R + 3
    while x + DOOR_W <= 128 - m - 3:
        out.append(x)
        x += DOOR_STEP
    return sorted(out)


def line(f, kind, marked=()):
    """the 128 pixels of a line of floor f"""
    m = margin(f)
    px = [K] * 128
    if kind == "sky":
        return px
    for x in range(m, 128 - m):
        px[x] = W if kind in ("slab", "roof", "street") else K
    if kind == "street":
        return [W] * 128
    if kind not in ("roof",):
        px[m] = px[128 - m - 1] = W                 # the building's sides
        for x in range(SHAFT_L, SHAFT_R):           # the shaft: open
            px[x] = K
        px[SHAFT_L] = px[SHAFT_R - 1] = W           # its walls
        px[CABLE] = W                               # the cable
    if kind == "frame":
        for d in doors(f):
            for x in range(d, d + DOOR_W):
                px[x] = W
    if kind == "door":
        for i, d in enumerate(doors(f)):
            px[d] = px[d + DOOR_W - 1] = W
            for x in range(d + 1, d + DOOR_W - 1):
                px[x] = B if i in marked else O
    return px


CAR_H = 44              # the elevator car: lines (its floor on the slab)
SPY = [                 # the rider: 8 pixels, each row two lines
    "..OOOO..",
    ".OOOOOO.",
    "..WWWW..",
    "..WWWW..",
    "...WW...",
    ".BBBBBB.",
    "BBBBBBBB",
    "BBBBBBBB",
    "WBBBBBBW",
    ".BBBBBB.",
    ".BBBBBB.",
    ".BB..BB.",
    ".BB..BB.",
    ".BB..BB.",
    ".OO..OO.",
    "OOO..OOO",
]


def car():
    """the car's lines: 16 pixels (4 bytes) each, the rider inside"""
    col = {".": K, "B": B, "O": O, "W": W}
    out = []
    for y in range(CAR_H):
        if y < 2 or y >= CAR_H - 2:
            px = [W] * 16
        else:
            px = [W] + [K] * 14 + [W]
            r = (y - (CAR_H - 2 - 2 * len(SPY))) // 2
            if 0 <= r < len(SPY):
                for i, ch in enumerate(SPY[r]):
                    px[4 + i] = col[ch]
        v = 0
        out.append(bytes(int("".join(f"{c:02b}" for c in px[b * 4:b * 4 + 4]), 2)
                         for b in range(4)))
    return out


def pack(px):
    out = []
    for b in range(32):
        v = 0
        for k in range(4):
            v = (v << 2) | px[b * 4 + k]
        out.append(v)
    return bytes(out)


def main():
    rnd = random.Random(7)
    pats, index, rows = [], {}, []

    def use(px, n):
        p = pack(px)
        if p not in index:
            index[p] = len(pats)
            pats.append(p)
        rows.extend([index[p]] * n)

    use(line(0, "sky"), SKY)
    use(line(0, "roof"), ROOF)
    for f in range(NFLOORS):
        nd = len(doors(f))
        marked = set(rnd.sample(range(nd), 1 if f % 3 else 2))
        use(line(f, "wall"), WALL)
        use(line(f, "frame"), FRAME)
        use(line(f, "door", marked), DOOR)
        use(line(f, "slab"), SLAB)
    use(line(0, "street"), STREET)

    print("; hirise_bld.inc: made by tools/hirise.py (the benchmark's building)")
    print(f"HB_ROWS         equ     {len(rows)}")
    print(f"HB_NPAT         equ     {len(pats)}")
    print(f"HB_FLOOR_H      equ     {FLOOR_H}")
    print(f"HB_TOP          equ     {SKY + ROOF}  ; (the top floor's first row)")
    print("hb_pats:")
    for p in pats:
        print("                fcb     " + ",".join(f"${v:02X}" for v in p))
    print(f"CAR_H           equ     {CAR_H}")
    print(f"SHAFT_B         equ     {SHAFT_L // 4}  ; (the shaft's first byte)")
    print("car_art:                         ; the car's lines, 4 bytes each")
    for r in car():
        print("                fcb     " + ",".join(f"${v:02X}" for v in r))
    print("hb_pp:                           ; each pattern's place")
    for i in range(len(pats)):
        print(f"                fdb     hb_pats+{i * 32}")
    print("hb_bnd:                          ; rows where the pattern changes")
    bnd = [r for r in range(1, len(rows)) if rows[r] != rows[r - 1]]
    for i in range(0, len(bnd), 12):
        print("                fdb     " + ",".join(str(v) for v in bnd[i:i + 12]))
    print("                fdb     $FFFF")
    print("hb_rows:")
    for i in range(0, len(rows), 16):
        print("                fcb     " + ",".join(str(v) for v in rows[i:i + 16]))


if __name__ == "__main__":
    main()
