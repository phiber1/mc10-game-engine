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
A car 8 pixels wide covers 3 bytes at any shift (at shift 0 the third is
all mask: untouched).

  car_shp   the player's car: 4 shifts x CAR_ROWS x 9 bytes
  CAR_W, CAR_H, CAR_ROWS  its width (pixels), height (scanlines), art rows
  CAR_SH    bytes a shift's shape (CAR_ROWS x 9)

    python3 tools/carspr.py > bench/road_car.inc
"""

CAR = [                         # from above, nose up: 8 x 6
    "..YYYY..",
    "RYBBBBYR",
    ".YYYYYY.",
    ".YYYYYY.",
    "RYYBBYYR",
    "..YYYY..",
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
print(f"CAR_W           equ     {len(CAR[0])}")
print(f"CAR_ROWS        equ     {len(CAR)}")
print(f"CAR_H           equ     {len(CAR) * 2}")
print(f"CAR_SH          equ     {len(CAR) * 9}")
