#!/usr/bin/env python3
"""carspr.py: the cars for bench/road.asm (bench/road_car.inc): their
shapes, as masks and pixels a byte, ready to be laid over the road.

CG6: 4 pixels a byte, 2 bits each: 0 green, 1 yellow, 2 blue, 3 red.
Art below: '.' see-through, G Y B R.  Each art row is two scanlines (a
CG6 pixel is two dots wide).

A shape at each of the 4 pixel shifts within a byte: for each art row,
3 bytes of mask (the road's bits kept: where the car is see-through),
3 of the car's pixels (a byte on the screen = road AND mask OR car), 3
of its body (the high bit of each pixel pair it covers: blue or red
under them sets them: the crash test).
A car up to 9 pixels wide covers at most 3 bytes (any it misses at a
shift are all mask: untouched).

  car_shp   the player's car: 4 shifts x CAR_ROWS x 9 bytes
  CAR_W, CAR_H, CAR_ROWS  its width (pixels), height (scanlines), art rows
  CAR_SH    bytes a shift's shape (CAR_ROWS x 9)
  cs_off, cs_on     the car's lines to the screen at X, from road.asm's
            cf_cn (dash off, on), straight-line; cs_off_t, cs_on_t: an
            entry at each line

    python3 tools/carspr.py > bench/road_car.inc
"""

CAR = [                         # from above, nose up: 6 x 7: a red
    "..RR..",                   # ... body, yellow windows, blue wheels:
    ".RRRR.",
    "BRYYRB",                   # ... a narrow, boxy roadster
    ".RRRR.",
    ".RRRR.",
    "BRYYRB",
    ".RRRR.",
]
COL = {'G': 0, 'Y': 1, 'B': 2, 'R': 3}
NB = 3                          # bytes a row covers


def row_bytes(row, s):
    px = [None] * s + list(row) + [None] * (NB * 4 - s - len(row))
    masks, cars = [], []
    for b in range(NB):
        m = c = 0
        for i in range(4):
            p = px[b * 4 + i]
            sh = (3 - i) * 2
            if p is None or p == '.':
                m |= 3 << sh
            else:
                c |= COL[p] << sh
        masks.append(m)
        cars.append(c)
    bodies = [(~m & 0xFF) & 0xAA for m in masks]   # (the body's high bits)
    return masks + cars + bodies


print("; road_car.inc: made by tools/carspr.py: the cars' shapes (see the tool)")
print("car_shp:")
for s in range(4):
    for row in CAR:
        print("                fcb     " + ",".join(f"${v:02X}" for v in row_bytes(row, s)))
# the stores: the car's lines from its art rows over the road (cf_cn in
# road.asm: 3 bytes an art row, dash off; then the same dash on) to the
# screen, straight-line, an entry at each line (X: the screen byte of
# the car's left on the line entered at, less 7 rows' worth if it's at
# line 7 or below: as the code would have it there)
H = len(CAR) * 2
for v, name in ((0, "off"), (3 * len(CAR), "on")):
    print(f"cs_{name}:")
    for i in range(H):
        if i and i % 7 == 0:
            print("                ldab    #7*32")
            print("                abx")
        print(f"cs_{name}{i}:")
        k = v + 3 * (i // 2)
        print(f"                ldd     cf_cn+{k}")
        print(f"                std     {(i % 7) * 32},x")
        print(f"                ldaa    cf_cn+{k + 2}")
        print(f"                staa    {(i % 7) * 32 + 2},x")
    print("                rts")
    print(f"cs_{name}_t:     fdb     " + ",".join(f"cs_{name}{i}" for i in range(H)))
print(f"CAR_W           equ     {len(CAR[0])}")
print(f"CAR_ROWS        equ     {len(CAR)}")
print(f"CAR_H           equ     {len(CAR) * 2}")
print(f"CAR_SH          equ     {len(CAR) * 9}")
