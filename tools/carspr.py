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

  shp_NAME  each car's shape: 4 shifts x CAR_ROWS x 9 bytes (the player,
            the light car, the heavy car); W_NAME its width (pixels)
  shp_med, shp_large  the player's car in the air, two sizes: 4 shifts x
            rows x 8 bytes (4 masks, 4 of pixels); W_, R_ their width, rows
  CAR_H, CAR_ROWS  the cars' height (scanlines), art rows (all alike)
  CAR_SH    bytes a shift's shape (CAR_ROWS x 9)
  cs_tt     the store code's tables (dash off: 1, 2, 3 bytes; dash on:
            1, 2, 3), each the entries, one a line: a car over
            the road (its buffer: 3 bytes an art row, dash off, then dash
            on) to the screen, straight-line, the bytes it touches; the bytes pulled with the
            stack (S: the buffer's byte before the line's art row), X the
            car's top-left byte on the screen (7 rows on if the entry's
            line is 8 or more); it ends with S from cs_sp, interrupts on,
            and RTS (see cs_run in road.asm)

    python3 tools/carspr.py > bench/road_car.inc
    python3 tools/carspr.py big > bench/road_big.inc   (its big cars' stores:
            road.asm puts them in the low segment)
"""

CARS = {
    "player": [                 # from above, nose up: red body, yellow
        "..RR..",               # ... windows, blue wheels: a narrow,
        ".RRRR.",               # ... boxy roadster
        "BRYYRB",
        ".RRRR.",
        ".RRRR.",
        "BRYYRB",
        ".RRRR.",
    ],
    "light": [                  # the light car: skinny, yellow, red
        ".YY.",                 # ... windows, blue wheels: easy to shove
        ".YY.",
        "BRRB",
        ".YY.",
        ".YY.",
        "BYYB",
        ".YY.",
    ],
    "heavy": [                  # the heavy car: wide, blue, yellow
        "..BBBB..",             # ... windows, red wheels: hard to move
        ".BBBBBB.",
        "RBYYYYBR",
        ".BBBBBB.",
        ".BBBBBB.",
        "RBYYYYBR",
        ".BBBBBB.",
    ],
    "dropper": [                # the dropper: bigger than the heavy
        "..RRRRR..",            # ... car, red (orange in winter), its
        ".RRRRRRR.",            # ... wheels blue
        "BRYYYYYRB",
        ".RRRRRRR.",
        "BRRRRRRRB",
        ".RRYYYRR.",
        ".RRRRRRR.",
    ],
    "mine_s": [                 # its mines: a little plus (the summer's
        ".....",                # ... blue; winter: mine_w, cyan)
        ".....",
        "..B..",
        ".BBB.",
        "..B..",
        ".....",
        ".....",
    ],
    "mine_w": [
        ".....",
        ".....",
        "..Y..",
        ".YYY.",
        "..Y..",
        ".....",
        ".....",
    ],
    "boom1": [                  # a car crashed: a burst, two frames
        "..Y..Y..",
        ".YRYYRY.",
        "..RYYR..",
        "YYRRRRYY",
        "..RYYR..",
        ".YRYYRY.",
        "..Y..Y..",
    ],
    "boom2": [
        "Y..R...Y",
        ".R.YY.R.",
        "..YRRY..",
        "RYR..RYR",
        "..YRRY..",
        ".R.YY.R.",
        "Y..R...Y",
    ],
}
# the player's car in the air (a jump): bigger, two sizes; each art row
# still two lines
BIGS = {
    "med": [                    # 8 x 9
        "...RR...",
        "..RRRR..",
        ".RRRRRR.",
        "BRRYYRRB",
        ".RRRRRR.",
        ".RRRRRR.",
        ".RRRRRR.",
        "BRRYYRRB",
        ".RRRRRR.",
    ],
    "large": [                  # 10 x 12
        "....RR....",
        "...RRRR...",
        "..RRRRRR..",
        ".RRRRRRRR.",
        "BRRYYYYRRB",
        "BRRYYYYRRB",
        ".RRRRRRRR.",
        ".RRRRRRRR.",
        ".RRRRRRRR.",
        "BRRRYYRRRB",
        "BRRRRRRRRB",
        ".RRRRRRRR.",
    ],
}
COL = {'G': 0, 'Y': 1, 'B': 2, 'R': 3}
NB = 3                          # bytes a row covers
ROWS = 7


def row_bytes(row, s, nb=NB):
    px = [None] * s + list(row) + [None] * (nb * 4 - s - len(row))
    masks, cars = [], []
    for b in range(nb):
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


CAR = CARS["player"]
if __name__ == "__main__":
    import builtins, sys
    _out = {"main": [], "big": []}
    _cur = ["main"]

    def print(*a):              # (two files: the big cars' stores apart)
        _out[_cur[0]].append(" ".join(str(x) for x in a))
    print("; road_car.inc: made by tools/carspr.py: the cars' shapes (see the tool)")
    for name, art in CARS.items():
        assert len(art) == ROWS and all(len(r) == len(art[0]) for r in art)
        assert len(art[0]) <= 9
        print(f"shp_{name}:")
        for s in range(4):
            for row in art:
                print("                fcb     " + ",".join(f"${v:02X}" for v in row_bytes(row, s)))
        print(f"W_{name.upper()}         equ     {len(art[0])}")
    # the big cars: 4 bytes a row's masks, then its pixels (no body: a
    # car in the air doesn't crash)
    for name, art in BIGS.items():
        assert all(len(r) == len(art[0]) for r in art) and len(art[0]) <= 13
        print(f"shp_{name}:")
        for s in range(4):
            for row in art:
                print("                fcb     " + ",".join(f"${v:02X}" for v in row_bytes(row, s, 4)[:8]))
        print(f"W_{name.upper()}           equ     {len(art[0])}")
        print(f"R_{name.upper()}           equ     {len(art)}")
    # the stores: an art row is two lines; X moves on 7 rows before
    # line 8; a car touching n bytes (1-3: its shift and width) stores n
    # of each row's 3 (the rest pulled past)
    H = ROWS * 2
    off = lambda i: (i if i < 8 else i - 7) * 32

    def store(n, o, two):
        """the row's bytes (pulled) to line offsets o (and o + 32 if two)"""
        out = []
        ls = [o, o + 32] if two else [o]
        if n == 1:
            out.append("pula")
            out += [f"staa    {l},x" for l in ls]
            out += ["pula", "pula"]
        else:
            out += ["pula", "pulb"]
            out += [f"std     {l},x" for l in ls]
            out.append("pula")
            if n == 3:
                out += [f"staa    {l + 2},x" for l in ls]
        return out

    for v in ("off", "on"):
        for n in (1, 2, 3):
            t = f"cs_{v}{n}"
            print(f"{t}:")
            for r in range(ROWS):
                a = 2 * r
                print(f"{t}_r{r}:")
                if a == 8:
                    print("                ldab    #7*32")
                    print("                abx")
                print(f"{t}_{a}:")
                for ins in store(n, off(a), True):
                    print("                " + ins)
            print(f"{t}_end:")
            print("                lds     cs_sp")
            print("                cli")
            print("                rts")
            for r in range(ROWS):       # (entries at a row's second line)
                b = 2 * r + 1
                print(f"{t}_{b}:")
                for ins in store(n, off(b), False):
                    print("                " + ins)
                nxt = f"{t}_r{r + 1}" if r + 1 < ROWS else f"{t}_end"
                print(f"                jmp     {nxt}")
            print(f"{t}_t:       fdb     " + ",".join(f"{t}_{i}" for i in range(H)))
    print("cs_tt:          fdb     " + ",".join(f"cs_{v}{n}_t" for v in ("off", "on") for n in (1, 2, 3)))
    _cur[0] = "big"
    print("; road_big.inc: made by tools/carspr.py big: the big cars' stores")
    # the big cars' stores: the same, from a buffer 4 bytes an art row
    # (dash off rows, then dash on), the bytes it touches (2-4); X moves
    # on 6 rows before lines 8, 14, 20 (an entry's X: so many on)
    BADJ = (8, 14, 20)

    def boff(i):
        return (i - 6 * sum(i >= t for t in BADJ)) * 32

    def bstore(n, o, two):
        out = ["pula", "pulb"]
        ls = [o, o + 32] if two else [o]
        out += [f"std     {l},x" for l in ls]
        if n == 4:
            out += ["pula", "pulb"] + [f"std     {l + 2},x" for l in ls]
        elif n == 3:
            out += ["pula"] + [f"staa    {l + 2},x" for l in ls] + ["pula"]
        else:
            out += ["pula", "pula"]
        return out

    tabs = []
    for name, art in BIGS.items():
        R = len(art)
        for n in (2, 3, 4):
            for v in ("off", "on"):
                t = f"bs_{name}{n}{v}"
                tabs.append(t)
                print(f"{t}:")
                for r in range(R):
                    a = 2 * r
                    print(f"{t}_r{r}:")
                    if a in BADJ:
                        print("                ldab    #6*32")
                        print("                abx")
                    print(f"{t}_{a}:")
                    for ins in bstore(n, boff(a), True):
                        print("                " + ins)
                print(f"{t}_end:")
                print("                lds     cs_sp")
                print("                cli")
                print("                rts")
                for r in range(R):      # (entries at a row's second line)
                    b = 2 * r + 1
                    print(f"{t}_{b}:")
                    for ins in bstore(n, boff(b), False):
                        print("                " + ins)
                    nxt = f"{t}_r{r + 1}" if r + 1 < R else f"{t}_end"
                    print(f"                jmp     {nxt}")
                print(f"{t}_t:       fdb     " + ",".join(f"{t}_{i}" for i in range(2 * R)))
    print("bs_tt:          fdb     " + ",".join(t + "_t" for t in tabs))
    _cur[0] = "main"
    print(f"CAR_ROWS        equ     {ROWS}")
    print(f"CAR_H           equ     {H}")
    print(f"CAR_SH          equ     {ROWS * 9}")
    which = "big" if sys.argv[1:] == ["big"] else "main"
    builtins.print("\n".join(_out[which]))
