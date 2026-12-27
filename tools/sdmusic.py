#!/usr/bin/env python3
"""sdmusic.py: a tune -> data for engine/sdmusic.asm (two sine voices).

    sdmusic.py SDOPT TUNE.txt LABEL > tune.inc      the data, LABEL: the tune
    sdmusic.py SDOPT TUNE.txt LABEL --report         each note's loop, tuning

SDOPT is the built tools/sdopt.c.  A tune file, a note a line:

    # a comment
    C5 E5   200         two pitches together, 200 ms (fades included)
    G4      150         one pitch
    -       50          a rest
    vol 0.8             the notes after it at this loudness (1: the most
                        the speaker gives without clipping; default 1)
    solo 1.4            one-pitch notes after it at this loudness instead
                        (default: as vol)
    carry               keep the beat: each note's rounding to whole loops
                        (a few ms, more for long loops) carried into the
                        next's, so the tune never drifts; without it each
                        note is rounded alone (tunes made before it), and
                        a long run of notes rounded the same way drags
                        or rushes (60-80 ms over 40 notes, heard)

Loudness past 1 clips where the voices peak together: louder (vol 2
nears a square wave's loudness, about +4.5 dB on vol 1 for two voices)
and edgier, an intensity that can suit the music.  vol scales the sum of
a note's sines, so a one-pitch note at vol 2 clips nearly to a square;
solo sets those apart (about 1.4 matches two voices at vol 2).

Pitches as notes.inc names them (C3 .. E6, sharps CS, DS ...), or a
frequency in Hz (440).  The speaker is one bit: the player sends it about
80,000 bits a second, each chosen ahead of time (tools/sdopt.c) so that
their sound below a few kHz is nearest the pitches.  Each note is a loop
of bits whose length fits its pitches' cycles to within a few cents, a
fade in before it and a fade out after it (each BRIDGE_G groups, ~8 ms,
chosen with the loop's bits so the joins are seamless); notes and rests
meet at silence.  A note's length is rounded to whole times round its
loop (a long loop: coarser), its fades counted in it.

The player's timing is read from engine/sdmusic.asm's SDM_T comments.
"""
import math
import os
import re
import subprocess
import sys
from multiprocessing import Pool

CLOCK = 3579545 / 4             # the MC-10's E clock (Hz)
HERE = os.path.dirname(os.path.abspath(__file__))


def read_timing(path=os.path.join(HERE, '..', 'engine', 'sdmusic.asm')):
    t = {}
    for m in re.finditer(r';\s*SDM_T\s+(\w+)\s+(\d+)', open(path).read()):
        t[m.group(1)] = int(m.group(2))
    return t


T = read_timing()
BIT, NEXT, GROUP = T['BIT'], T['NEXT'], T['GROUP']
WRAP_A, WRAP_B = T['WRAP_A'], T['WRAP_B']
assert (T['TAIL_A'], T['TAIL_B']) == (WRAP_A, WRAP_B)   # (into a fade out: as a wrap)
GROUP_CYCLES = 4 * (7 * BIT + NEXT) - NEXT + GROUP
END_HOLD = 38                   # a fade out's last bit to the rest (sdm_next)

# The error weighed as heard (sdopt's wout < 0): a first-order low-pass at
# FC (a TV's de-emphasis, the ear's falling keenness) and a second-order
# one at TOP.
FC, BAND, TOP, WOUT = 2000, 0, 12000, -1
BRIDGE_LF, BRIDGE_GLF = 300, 100
G_LO, G_HI, TOL = 16, 300, 5.0  # a loop's groups; tuning tolerance (cents)
TIME_TOL = 8.0                  # a note's length to within this (ms), if it can
BRIDGE_G = 20                   # a fade: 20 groups (~7.8 ms)
CONTEXT_G = 16                  # groups either side a fade is chosen with
OFF_G = 16                      # a rest's loop of silence (~6.3 ms)
PEAK = 0.88                     # the loudest sum of the sines

NAMES = ['C', 'CS', 'D', 'DS', 'E', 'F', 'FS', 'G', 'GS', 'A', 'AS', 'B']


def freq(s):
    m = re.fullmatch(r'([A-G]S?)(\d)', s.upper())
    if m:
        midi = 12 * (int(m.group(2)) + 1) + NAMES.index(m.group(1))
        return 440 * 2 ** ((midi - 69) / 12)
    return float(s)


def holds(groups):
    """The cycles each bit of `groups` groups is held (a loop's last: WRAP_A)."""
    h = []
    for g in range(groups):
        for byte in range(4):
            h += [BIT] * 7
            h.append(NEXT if byte < 3 else WRAP_A if g == groups - 1 else GROUP)
    return h


def loop_cycles(groups):
    return groups * GROUP_CYCLES - GROUP + WRAP_A + WRAP_B


def cents(f, groups):
    t = loop_cycles(groups) / CLOCK
    return 1200 * math.log2(max(round(f * t), 1) / t / f)


def fade_ms():
    return 2 * BRIDGE_G * GROUP_CYCLES / CLOCK * 1000


def timing_err(g, durs):
    """The worst error (ms) of the note lengths `durs` in whole times round."""
    t = loop_cycles(g) / CLOCK * 1000
    return max((abs(max(1, round((d - fade_ms()) / t)) * t - (d - fade_ms())) for d in durs),
               default=0)


def best_groups(freqs, durs=()):
    """The shortest loop that fits each pitch to within TOL cents and each
    of the note's lengths to within TIME_TOL ms; failing that, the best
    balance of the two."""
    best = None
    for g in range(G_LO, G_HI + 1):
        err = max(abs(cents(f, g)) for f in freqs)
        te = timing_err(g, durs)
        if err <= TOL and te <= TIME_TOL:
            return g
        score = err / TOL + te / TIME_TOL
        if best is None or score < best[0]:
            best = (score, g)
    return best[1]


def bits_of(by):
    return [(v >> (7 - i)) & 1 for v in by for i in range(8)]


def run(sdopt, lines):
    out = subprocess.run([sdopt], input='\n'.join(lines) + '\n', check=True,
                         capture_output=True, text=True).stdout.strip()
    return out


def make_loop(job):
    """A note's loop: (groups, bytes, wrap bit)."""
    sdopt, tl, durs = job
    g = best_groups([f for f, _ in tl], durs)
    h = holds(g) + [WRAP_B]             # (the wrap bit: chosen too)
    cyc = loop_cycles(g)
    inp = ['%d %d %r %r %r %r %r 0 %r %r 0 2' % (len(h), len(tl), FC, BAND, TOP, WOUT, CLOCK,
                                               BRIDGE_LF, BRIDGE_GLF),
           ' '.join(map(str, h))]
    inp += ['%d %r' % (round(f * cyc / CLOCK), a) for f, a in tl]
    out = run(sdopt, inp)
    assert len(out) == len(h)
    by = [int(out[i:i + 8], 2) for i in range(0, 32 * g, 8)]
    return g, by, int(out[-1])


def make_bridge(job):
    """A note's fade in (up) or out: its bytes."""
    sdopt, tl, g, by, wb, up = job
    T_ = loop_cycles(g)
    ks = [(round(f * T_ / CLOCK), a) for f, a in tl]

    def tone(t):
        return sum(a * math.sin(2 * math.pi * k * (t + 0.5) / T_) for k, a in ks)

    env = lambda u: 0.5 - 0.5 * math.cos(math.pi * u)
    hl, bl = holds(g), bits_of(by)
    ctx = min(CONTEXT_G, g) * 32
    hb = holds(BRIDGE_G)
    nb = len(hb)
    rest = holds(4)
    rest[-1] = GROUP
    if up:
        # rest, then the fade, then the loop's start (a group's boundary)
        hb[-1] = GROUP
        cb = sum(hb)
        h0, b0 = rest, [0] * len(rest)
        x0 = [-1.0] * sum(h0)
        xb = [-1 + env((c + 0.5) / cb) * (1 + tone(c - cb)) for c in range(cb)]
        h1, b1 = hl[:ctx], bl[:ctx]
        h1 = h1[:-1] + [GROUP]
        x1 = [tone(t) for t in range(sum(h1))]
        h = h0 + hb + h1
        fix = b0 + [2] * nb + b1
    else:
        # the loop's end (its last bit held TAIL_A, the wrap bit TAIL_B), the
        # fade, then rest
        s = sum(hl[:len(hl) - ctx])
        h0 = hl[-ctx:] + [WRAP_B]
        b0 = bl[-ctx:] + [wb]
        x0 = [tone(s + t) for t in range(sum(h0))]
        hb[-1] = END_HOLD
        cb = sum(hb)
        xb = [-1 + env(1 - (c + 0.5) / cb) * (1 + tone(T_ + c)) for c in range(cb)]
        h1 = rest
        b1 = [0] * len(h1)
        x1 = [-1.0] * sum(h1)
        h = h0 + hb + h1
        fix = b0 + [2] * nb + b1
    x = x0 + xb + x1
    assert len(x) == sum(h)
    inp = ['%d 0 %r %r %r %r %r 3 %r %r 0 2' % (len(h), FC, BAND, TOP, WOUT, CLOCK,
                                              BRIDGE_LF, BRIDGE_GLF),
           ' '.join(map(str, h)), ' '.join(map(str, fix)),
           ' '.join('%.5f' % v for v in x)]
    out = run(sdopt, inp)
    bits = out[len(h0):len(h0) + nb]
    assert out[:len(h0)] == ''.join(map(str, b0))
    return [int(bits[i:i + 8], 2) for i in range(0, len(bits), 8)]


def parse(path):
    """The tune: [(pitches, amplitude each, ms)] (pitches () for a rest)."""
    global CARRY, TOL
    notes, vol, solo = [], 1.0, None
    for n, line in enumerate(open(path), 1):
        line = line.split('#')[0].split(';')[0].split()
        if not line:
            continue
        if line[0].lower() == 'vol':
            vol = float(line[1])
            continue
        if line[0].lower() == 'solo':
            solo = float(line[1])
            continue
        if line[0].lower() == 'carry':
            CARRY = True
            continue
        if line[0].lower() == 'mark':           # (a list ends: the next, NAME, goes on from it)
            MARKS[len(notes)] = line[1]
            continue
        if line[0].lower() == 'tol':            # (this tune's tuning tolerance, cents)
            TOL = float(line[1])
            continue
        *ps, ms = line
        fs = () if ps == ['-'] else tuple(sorted(freq(p) for p in ps))
        if len(fs) > 2:
            sys.exit(f'{path}:{n}: two pitches at most')
        v = solo if len(fs) == 1 and solo is not None else vol
        notes.append((fs, PEAK * v / max(len(fs), 1), float(ms)))
    return notes


CARRY = False   # (a tune's 'carry': see parse)
MARKS = {}      # (a tune's 'mark NAME' lines: the note they come before -> NAME)


def nice():
    os.nice(19)


def main():
    args = [a for a in sys.argv[1:] if not a.startswith('--')]
    report = '--report' in sys.argv
    sdopt, path, label = args
    notes = parse(path)
    kinds = sorted({(fs, a) for fs, a, _ in notes if fs})
    jobs = int(os.environ.get('GEODE_JOBS', '8'))
    with Pool(min(jobs, 8), initializer=nice) as pool:
        loops = pool.map(make_loop, [(sdopt, [(f, a) for f in fs],
                                      [ms for f2, a2, ms in notes if (f2, a2) == (fs, a)])
                                     for fs, a in kinds])
        bj = []
        for (fs, a), (g, by, wb) in zip(kinds, loops):
            tl = [(f, a) for f in fs]
            bj += [(sdopt, tl, g, by, wb, True), (sdopt, tl, g, by, wb, False)]
        br = pool.map(make_bridge, bj)
    rec = {}
    for i, (k, (g, by, wb)) in enumerate(zip(kinds, loops)):
        rec[k] = (g, by, wb, br[2 * i], br[2 * i + 1])
    off_ms = loop_cycles(OFF_G) / CLOCK * 1000
    if report:
        size = 0
        for i, (fs, a) in enumerate(kinds):
            g, by, _, bu, bd = rec[(fs, a)]
            size += len(by) + len(bu) + len(bd)
            durs = [ms for f2, a2, ms in notes if (f2, a2) == (fs, a)]
            print('%-24s %3d groups %4d bytes %5.2f ms  %s  lengths off %.1f ms' % (
                ' '.join('%.1f' % f for f in fs), g, len(by) + len(bu) + len(bd),
                loop_cycles(g) / CLOCK * 1000, '  '.join('%+.1fc' % cents(f, g) for f in fs),
                timing_err(g, durs)))
        rest = 4 * OFF_G + 8 + 13 if any(not fs for fs, _, _ in notes) else 0
        print('total %d bytes (and a rest, %d)' % (size, rest))
        return
    name = {k: 'sdn_%s_%d' % (label, i) for i, k in enumerate(kinds)}
    out = ['; made by tools/sdmusic.py from %s (do not edit): for engine/sdmusic.asm'
           % os.path.basename(path), '%s:' % label]
    total = 0
    late = 0.0      # (carry: the time played so far less the time written)
    for i, (fs, a, ms) in enumerate(notes):
        if i in MARKS:                  # (a list ends; the next goes on from it)
            out.append('                fdb     0               ; (%.0f ms)' % total)
            out.append('%s:' % MARKS[i])
            total = 0
        want = ms - late if CARRY else ms
        if fs:
            g = rec[(fs, a)][0]
            loop = loop_cycles(g) / CLOCK * 1000
            n = max(1, round((want - fade_ms()) / loop))
            played = fade_ms() + n * loop
            r = name[(fs, a)]
        else:
            n = max(1, round(want / off_ms))
            played = n * off_ms
            r = 'sdn_%s_rest' % label
        late += played - ms
        if n > 255:
            sys.exit(f'{path}: a note of {ms} ms is too long for one entry: split it')
        out.append('                fdb     %s' % r)
        out.append('                fcb     %d' % n)
        total += ms
    out.append('                fdb     0               ; (%.0f ms)' % total)

    def data(lbl, by):
        out.append('%s:' % lbl)
        for i in range(0, len(by), 16):
            out.append('                fcb     ' + ','.join('$%02X' % v for v in by[i:i + 16]))

    split = next((int(a.split('=')[1]) for a in sys.argv if a.startswith('--split=')), None)
    size = {k: 13 + sum(len(b) for b in rec[k][1:2] + rec[k][3:5]) for k in kinds}    # (a header: 6 words, a byte)
    order, second = list(kinds), []
    if split is not None:               # (the first place filled best: largest first, each that
        first = []                      # ... still fits; the rest after SDM_SPLIT; the
        room = split - 3 * len(notes) - 2 * (len(MARKS) + 1)    # ... lists first)
        for k in sorted(kinds, key=lambda k: -size[k]):
            if size[k] <= room:
                first.append(k)
                room -= size[k]
            else:
                second.append(k)
        order = first + second
    for k in order:
        g, by, wb, bu, bd = rec[k]
        n = name[k]
        if second and k == second[0]:
            out.append('                SDM_SPLIT               ; (the records past here: another place)')
        out.append('%-15s fdb     %s_u-1, %d, %s_l-1, %d, %s_d-1, %d' % (
            n + ':', n, BRIDGE_G + g, n, g, n, BRIDGE_G))
        out.append('                fcb     %s' % ('$80' if wb else '0'))
        data(n + '_u', bu)              # (fade in, loop, fade out: in a row)
        data(n + '_l', by)
        data(n + '_d', bd)
    if any(not fs for fs, _, _ in notes):  # (a rest: its silence, if used)
        r = 'sdn_%s_rest' % label
        out.append('%-15s fdb     %s_u-1, %d, %s_l-1, %d, %s_d-1, 1' % (r + ':', r, 1 + OFF_G, r, OFF_G, r))
        out.append('                fcb     0')
        data(r + '_u', [0] * 4)
        data(r + '_l', [0] * (4 * OFF_G))
        data(r + '_d', [0] * 4)
    print('\n'.join(out))


if __name__ == '__main__':
    main()
