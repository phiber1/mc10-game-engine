#!/usr/bin/env python3
"""tonegen.py: the telephone tones of bench/tones.asm as loops of 1-bit
sound, made ahead of time.

Each tone is the sum of two true sines (one, for 2600 Hz).  The MC-10's
speaker is one bit, on or off; the player (sd_play in bench/tones.asm)
sends it a bit every 10 to 48 cycles, about 82,000 bits a second, and
tools/sdopt.c chooses the bits: those whose sound, below 4 kHz, is
nearest the sines (noise shaping, as a 1-bit DAC does, worked out exactly
for the player's own timing).

A loop is G groups of 4 bytes, G chosen so that each frequency fits a
whole number of cycles into the loop, to within a few cents: the loop
repeats seamlessly and is in tune.

    tonegen.py SDOPT > build/tones_sd.inc    the data, for bench/tones.asm
    tonegen.py SDOPT --report                each loop's length and tuning

(SDOPT: the built tools/sdopt.c.)
"""
import math
import os
import subprocess
import sys
from multiprocessing import Pool

CLOCK = 3579545 / 4             # the MC-10's E clock (Hz)

# The player's timing, in cycles from one speaker write to the next: bits
# 0-6 of a byte 10 (aslb tba anda staa); a byte's last bit 12 to the next
# byte (pulb tba anda staa); 34 after a group's 4th byte (the key test,
# dex beq jmp as well); 51 at the end of the loop (lds ldx dec beq too).
BIT, NEXT, GROUP, WRAP = 10, 12, 34, 51
GROUP_CYCLES = 4 * (7 * BIT + NEXT) - NEXT + GROUP     # 350

# The bits' noise must go somewhere: kept low below 4 kHz, and lowish to
# 12 kHz (sdopt's trellis filters at FC, its polish weighs the error fully
# to BAND and at WOUT to TOP); above 12 kHz, where ears and small speakers
# are least keen, it can't be helped.
FC, BAND, TOP, WOUT = 6000, 4000, 12000, 0.03


def holds(groups):
    """The cycles each bit of a loop of `groups` groups is held."""
    h = []
    for g in range(groups):
        for byte in range(4):
            h += [BIT] * 7
            h.append(NEXT if byte < 3 else WRAP if g == groups - 1 else GROUP)
    return h


def loop_cycles(groups):
    return groups * GROUP_CYCLES + (WRAP - GROUP)


def cents(f, groups):
    t = loop_cycles(groups) / CLOCK
    return 1200 * math.log2(max(round(f * t), 1) / t / f)


def best_groups(freqs, lo, hi, tol, durs=()):
    """The shortest loop (groups) that fits each tone to within `tol`
    cents (and whose whole times round come within 0.5% of each of `durs`,
    ms), or failing that the closest fit."""
    best = None
    for g in range(lo, hi + 1):
        err = max(abs(cents(f, g)) for f in freqs)
        t = loop_cycles(g) / CLOCK * 1000
        if any(abs(round(d / t) * t - d) > 0.005 * d for d in durs):
            continue
        if err <= tol:
            return g
        if best is None or err < best[0]:
            best = (err, g)
    return best[1]


G_LO, G_HI, TOL = 80, 260, 2.0
LOW_SIZE = 0x2000 - 0x0400       # the low segment (layout.inc LOW..LOW_END)

# The loops: name, then (frequency, amplitude).  DTMF's high group is sent
# 2 dB hotter, as telephones do; the others' tones are equal.
HI, LO, EQ = 0.46, 0.46 / 10 ** (2 / 20), 0.40
DTMF = [('0', 941, 1336), ('1', 697, 1209), ('2', 697, 1336),
        ('3', 697, 1477), ('4', 770, 1209), ('5', 770, 1336),
        ('6', 770, 1477), ('7', 852, 1209), ('8', 852, 1336),
        ('9', 852, 1477), ('star', 941, 1209), ('hash', 941, 1477),
        ('a', 697, 1633), ('b', 770, 1633), ('c', 852, 1633),
        ('d', 941, 1633)]
MF = [('0', 1300, 1500), ('1', 700, 900), ('2', 700, 1100),
      ('3', 900, 1100), ('4', 700, 1300), ('5', 900, 1300),
      ('6', 1100, 1300), ('7', 700, 1500), ('8', 900, 1500),
      ('9', 1100, 1500), ('kp', 1100, 1700), ('st', 1500, 1700)]
LOOPS = ([('dtmf_' + n, [(hi, HI), (lo, LO)]) for n, lo, hi in DTMF] +
         [('mf_' + n, [(a, EQ), (b, EQ)]) for n, a, b in MF] +
         [('dial', [(350, EQ), (440, EQ)]), ('ring', [(440, EQ), (480, EQ)]),
          ('busy', [(480, EQ), (620, EQ)]), ('2600', [(2600, 0.8)]),
          ('rampup', []), ('rampdn', [])])

# The tones the program plays: name, its loop, how long (ms): a digit's
# least length, or a call progress tone's time on (0: steady); and its time
# off: the speaker off, between a ramp down and a ramp up.
TONES = ([('dtmf_' + n, 'dtmf_' + n, 60, 0) for n, _, _ in DTMF] +
         [('mf_' + n, 'mf_' + n, 100 if n == 'kp' else 68, 0) for n, _, _ in MF] +
         [('dial', 'dial', 0, 0), ('ring', 'ring', 2000, 4000),
          ('busy', 'busy', 500, 500), ('reorder', 'busy', 250, 250),
          ('2600', '2600', 0, 0),
          ('rampup', 'rampup', 1, 0), ('rampdn', 'rampdn', 1, 0)])


# Not tones: the ramps before and after each tone.  A ramp eases the
# speaker's mean level (smootherstep) between off (-1), where it rests, and
# the middle (0), where a tone's bits sit: a jump would be a thump through
# the speaker's capacitor.  Its bits come from a first-order sigma-delta
# worked in true time (so the mean follows exactly), lightly dithered (so a
# thin stream of bits doesn't sing as it thickens).
RAMP_G = 204                    # 71,417 cycles: 79.8 ms
SPECIAL = {'rampup': 1, 'rampdn': -1}
SQ_LOOP = 58                    # cycles a loop of tone2 (the off's silence)
ORDER2, DITHER = 1.5, 0.0


def ramp(g, way):
    import random
    rnd = random.Random(1)
    h = holds(g)
    total = sum(h)
    bits, u1, u2, y, t = [], 0.0, 0.0, -1, 0
    for d in h:
        u = (t + d / 2) / total
        r = u * u * u * (u * (6 * u - 15) + 10)
        x = (r - 1) if way > 0 else -r
        w = d / BIT                         # (a bit's weight: how long held)
        u1 += w * (x - y)
        u2 += w * (u1 - ORDER2 * y)
        y = 1 if u2 + rnd.uniform(-DITHER, DITHER) > 0 else -1
        bits.append(1 if y > 0 else 0)
        t += d
    # (a bit chosen at the end of one hold is held through the next)
    bits = bits[:1] * 0 + [0] + bits[:-1]
    return [int(''.join(map(str, bits[i:i + 8])), 2) for i in range(0, len(bits), 8)]


def make(job):
    sdopt, name, tl = job
    if name in SPECIAL:
        return name, RAMP_G, ramp(RAMP_G, SPECIAL[name])
    durs = [ms for _, loop, ms, _ in TONES if loop == name and ms >= 200]
    g = best_groups([f for f, _ in tl], G_LO, G_HI, TOL, durs)
    h = holds(g)
    cyc = loop_cycles(g)
    inp = ['%d %d %r %r %r %r %r' % (len(h), len(tl), FC, BAND, TOP, WOUT, CLOCK),
           ' '.join(map(str, h))]
    inp += ['%d %r' % (round(f * cyc / CLOCK), a) for f, a in tl]
    out = subprocess.run([sdopt], input='\n'.join(inp) + '\n', check=True,
                         capture_output=True, text=True).stdout.strip()
    assert len(out) == len(h)
    by = [int(out[i:i + 8], 2) for i in range(0, len(out), 8)]
    return name, g, by


def nice():
    os.nice(19)


def main():
    sdopt = sys.argv[1]
    report = '--report' in sys.argv
    jobs = int(os.environ.get('GEODE_JOBS', '8'))
    with Pool(min(jobs, 8), initializer=nice) as pool:
        loops = {name: (g, by) for name, g, by in
                 pool.map(make, [(sdopt, n, tl) for n, tl in LOOPS])}
    if report:
        size = 0
        for name, tl in LOOPS:
            g, by = loops[name]
            size += len(by)
            print('%-10s %3d groups %4d bytes %5.2f ms  %s' % (
                name, g, len(by), loop_cycles(g) / CLOCK * 1000, '  '.join(
                    '%d %+.1fc' % (f, cents(f, g)) for f, _ in tl)))
        print('total %d bytes' % size)
        return
    out = ['; tones_sd.inc: made by tools/tonegen.py (do not edit)',
           ';',
           '; a tone: fdb its loop (less 1: the player pulls it), the loop\'s',
           '; groups of 4 bytes; fcb times round on (0: 256); fdb the off\'s',
           '; silence between its ramps, in tone2\'s loops (0: none)']
    tr = loop_cycles(RAMP_G) / CLOCK * 1000
    for name, loop, ms, off in TONES:
        g, _ = loops[loop]
        t = loop_cycles(g) / CLOCK * 1000
        # (a digit: at least its least length; a cadence: nearest its time)
        times = 0 if ms == 0 else max(1, math.ceil(ms / t) if ms < 200 else round(ms / t))
        offs = round((off - 2 * tr) * CLOCK / 1000 / SQ_LOOP) if off else 0
        out.append('%-15s fdb     sdl_%s-1, %d' % ('sd_' + name + ':', loop, g))
        out.append('                fcb     %d' % times)
        out.append('                fdb     %d%s' % (offs, '' if ms < 2 else
                   '               ; %.1f ms on, %.1f off' % (
                       times * t, offs * SQ_LOOP / CLOCK * 1000 + 2 * tr)))
    # the loops: as many as fit in the low segment (7K), the rest here
    low, here, room = [], [], LOW_SIZE
    for name, _ in LOOPS:
        n = len(loops[name][1])
        if n <= room:
            low.append(name)
            room -= n
        else:
            here.append(name)

    def emit(names):
        for name in names:
            _, by = loops[name]
            out.append('sdl_%s:' % name)
            for i in range(0, len(by), 16):
                out.append('                fcb     ' + ','.join('$%02X' % v for v in by[i:i + 16]))
    out.append('sd_here:')
    out.append('                org     LOW')
    emit(low)
    out.append('                org     sd_here')
    emit(here)
    print('\n'.join(out))


if __name__ == '__main__':
    main()
