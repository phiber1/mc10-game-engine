#!/usr/bin/env python3
"""carspr.py: the car for bench/road.asm (bench/road_car.inc): compiled
CG6 routines that draw it over whatever is under it, keeping what they
cover, and put that back.

CG6: 4 pixels a byte, 2 bits each: 0 green, 1 yellow, 2 blue, 3 red.
Art below: '.' see-through, G Y B R.  Each art row is two scanlines (a
CG6 pixel is two dots wide).

For each of the 4 pixel shifts within a byte:

  car_d<s>  X = the screen address of the car's top-left byte: each byte
            it covers is kept in car_save (in order), then written back
            with the car's pixels in (all of it, or masked: the road shows
            round its outline).  Uses A, B, X.
  car_e<s>  X the same: the kept bytes put back.
  car_t<s>  the crash test: Z clear if the kept bytes have blue (10) or
            red (11) under the car's body: each kept byte tested for the
            high bits of the pixel pairs the body covers (the road's green
            and the dash's yellow have none).  Uses A.

and car_dt, car_et, car_tt: the routines and lists by shift; CAR_W,
CAR_H (pixels, scanlines), CAR_SAVE (the most bytes kept).

    python3 tools/carspr.py > bench/road_car.inc
"""

CAR = [                         # from above, nose up: 12 x 13 art rows
    "...RYYYYR...",
    "..YYYYYYYY..",
    ".YYBBBBBBYY.",
    ".YYBBBBBBYY.",
    "RRYYYYYYYYRR",
    "RRYYYYYYYYRR",
    ".YYYYYYYYYY.",
    ".YYYYYYYYYY.",
    ".YYBBBBBBYY.",
    "RRYYYYYYYYRR",
    "RRYYYYYYYYRR",
    "..YYYYYYYY..",
    "..RR....RR..",
]
COL = {'G': 0, 'Y': 1, 'B': 2, 'R': 3}
ROWS = [r for r in CAR for _ in (0, 1)]          # each art row: 2 scanlines


def bytes_of(row, s):
    """(mask, car) per byte for a row at shift s: mask keeps the screen's
    bits where the car is see-through"""
    n = (len(row) + s + 3) // 4
    px = [None] * s + list(row) + [None] * (n * 4 - s - len(row))
    out = []
    for b in range(n):
        m = c = 0
        for i in range(4):
            p = px[b * 4 + i]
            sh = (3 - i) * 2
            if p is None or p == '.':
                m |= 3 << sh
            else:
                c |= COL[p] << sh
        out.append((m, c))
    return out


def routine(s):
    draw, erase, hit = [f"car_d{s}:"], [f"car_e{s}:"], [f"car_t{s}:"]
    k = 0
    base = 0
    for y, row in enumerate(ROWS):
        if y and y % 7 == 0:                    # (offsets stay under 256)
            for out in (draw, erase):
                out.append("                ldab    #224")
                out.append("                abx")
            base += 224
        for b, (m, c) in enumerate(bytes_of(row, s)):
            if m == 0xFF:
                continue                        # (see-through: untouched)
            off = y * 32 + b - base
            draw.append(f"                ldaa    {off},x")
            draw.append(f"                staa    car_save+{k}")
            if m:
                draw.append(f"                anda    #${m:02X}")
                draw.append(f"                oraa    #${c:02X}")
            else:
                draw.append(f"                ldaa    #${c:02X}")
            draw.append(f"                staa    {off},x")
            erase.append(f"                ldaa    car_save+{k}")
            erase.append(f"                staa    {off},x")
            body = (~m & 0xFF) & 0xAA           # (the high bits it covers)
            if body:
                hit.append(f"                ldaa    car_save+{k}")
                hit.append(f"                bita    #${body:02X}")
                hit.append(f"                beq     ct{s}_{k}")     # (out of reach of a
                hit.append(f"                jmp     ct_hit{s}")     # ... branch: over a jmp)
                hit.append(f"ct{s}_{k}:")
            k += 1
    draw.append("                rts")
    erase.append("                rts")
    hit.append("                clra                    ; (Z: no crash)")
    hit.append("                rts")
    hit.append(f"ct_hit{s}:       ldaa    #1              ; (not Z: a crash)")
    hit.append("                rts")
    return draw + erase + hit, k


print("; road_car.inc: made by tools/carspr.py: the car (see the tool)")
most = 0
for s in range(4):
    lines, k = routine(s)
    most = max(most, k)
    print("\n".join(lines))
print("car_dt:         fdb     " + ",".join(f"car_d{s}" for s in range(4)))
print("car_et:         fdb     " + ",".join(f"car_e{s}" for s in range(4)))
print("car_tt:         fdb     " + ",".join(f"car_t{s}" for s in range(4)))
print(f"CAR_W           equ     {len(CAR[0])}")
print(f"CAR_H           equ     {len(ROWS)}")
print(f"CAR_SAVE        equ     {most}")
