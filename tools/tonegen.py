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
# dex beq jmp as well); 51 at the end of the loop (dec beq lds ldx too).
BIT, NEXT, GROUP = 10, 12, 34
WRAP_A, WRAP_B, TAIL_B = 35, 23, 40   # at a loop's end: its last bit held
#   WRAP_A, then the loop's wrap bit, WRAP_B to its start again (TAIL_B on
#   into a tone's fade out); see sd_wrap, sd_last
WRAP = WRAP_A                   # (holds(): a loop's last bit)
GROUP_CYCLES = 4 * (7 * BIT + NEXT) - NEXT + GROUP     # 350

# The bits' noise must go somewhere; it is put where it is heard least:
# the error is weighed as a TV and the ear hear it (sdopt's wout < 0: a
# first-order low-pass at FC, as the TV's 75 us de-emphasis and the ear's
# falling keenness above 2 kHz, and a second-order one at TOP).  Heard
# through a modelled TV (VMC10's default) and A-weighted, that is 3 dB
# quieter than a flat 4 kHz band with a step at 8 kHz.
FC, BAND, TOP, WOUT = 2000, 0, 12000, -1


def holds(groups):
    """The cycles each bit of a loop of `groups` groups is held."""
    h = []
    for g in range(groups):
        for byte in range(4):
            h += [BIT] * 7
            h.append(NEXT if byte < 3 else WRAP if g == groups - 1 else GROUP)
    return h


def loop_cycles(groups):
    return groups * GROUP_CYCLES - GROUP + WRAP_A + WRAP_B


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


G_LO, G_HI, TOL = 80, 260, 2.5
ROWS = 0x3F                     # the keyboard's row bits
LOW_SIZE = 0x2000 - 0x0400       # the low segment (layout.inc LOW..LOW_END)

# The loops: name, then (frequency, amplitude).  DTMF's high group is sent
# 2 dB hotter, as telephones do; the others' tones are equal.
HI, LO, EQ = 0.50, 0.50 / 10 ** (2 / 20), 0.44     # (peak about 0.9)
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
          ('busy', [(480, EQ), (620, EQ)]), ('2600', [(2600, 0.88)]),
          ('rampup', []), ('rampdn', []), ('off', [])])

# The digits: name, loop, least length (ms).  The call progress tones:
# name, loop, time on (0: steady), time off (ms).
DIGITS = ([('dtmf_' + n, 'dtmf_' + n, 60) for n, _, _ in DTMF] +
          [('mf_' + n, 'mf_' + n, 100 if n == 'kp' else 68) for n, _, _ in MF])
CADENCES = [('dial', 'dial', 0, 0), ('ring', 'ring', 2000, 4000),
            ('busy', 'busy', 500, 500), ('reorder', 'busy', 250, 250),
            ('2600', '2600', 0, 0)]

# Not tones.  The ramps before and after each sound ease the speaker's mean
# level between off (-1), where it rests, and the middle (0),
# where a tone's bits sit: a jump would be a thump through the speaker's
# capacitor.  Their bits come from sdopt too (modes 1 and 2), noise shaped
# as a tone's.  'off' is a loop of the speaker off: a cadence's quiet.
RAMP_G = 128                    # 44,817 cycles: 50.1 ms
OFF_G = 16                      # 5,617 cycles: 6.28 ms
SPECIAL = {'rampup': 1, 'rampdn': 2}
RAMP_LF, RAMP_GLF = 300, 100    # sdopt's low path for a ramp (Hz, weight)
RAMP_P = 2                      # its curve (see sdopt.c)

# sd_run goes from one passage to the next within its loop, never pausing
# (sd_chain in bench/tones.asm; check these there): a passage's last bit,
# always 0, is held HAND_LAST cycles; then the player writes HAND's bits
# (within a sound; at rest all 0) while it works, so the speaker is never
# left at one level long.  The bridges are chosen knowing them.
def read_hand(path=os.path.join(os.path.dirname(__file__), '..', 'bench', 'tones.asm')):
    """sd_chain's writes and their cycles, from its comments in tones.asm:
    the last bit's hold, then (bit within a sound, cycles held) each."""
    import re
    s = open(path).read()
    blk = s[s.index('; HANDOVER BEGIN'):s.index('; HANDOVER END')]
    t = int(re.search(r'BEGIN \((\d+) cycles', blk).group(1))
    end_extra = int(re.search(r'HANDOVER END \((\d+) cycles', s).group(1))
    writes = []
    for line in blk.splitlines()[1:]:
        code = line.split(';')[0]
        if 'ldx     2,x' in code or 'bra     sc_b1' in code or 'jmp     sd_end' in code:
            continue                            # (a list's jump: not timed)
        if 'HON' in code:
            t += 7
            writes.append((t, 1))
        elif 'HOFF' in code:
            t += 6
            writes.append((t, 0))
        else:
            m = re.search(r';\s*(\d+)', line)
            if code.strip() and m:
                t += int(m.group(1))
    end = t + end_extra
    segs = [(b, (writes[i + 1][0] if i + 1 < len(writes) else end) - w)
            for i, (w, b) in enumerate(writes)]
    return writes[0][0], segs


HAND_LAST, HAND = read_hand()


def make(job):
    """A loop: (name, groups, its bytes, its wrap bit)."""
    sdopt, name, tl = job
    if name == 'off':
        return name, OFF_G, [0] * (4 * OFF_G), 0
    mode = SPECIAL.get(name, 0)
    if mode:
        g = RAMP_G
    else:
        durs = [ms for _, loop, ms, _ in CADENCES if loop == name and ms >= 200]
        g = best_groups([f for f, _ in tl], G_LO, G_HI, TOL, durs)
    h = holds(g)
    pre = 0
    if mode:
        h[-1] = WRAP_A + HAND_LAST      # (its last bit and wrap bit both 0)
    else:
        h.append(WRAP_B)                # (the wrap bit: chosen too)
    cyc = loop_cycles(g)
    inp = ['%d %d %r %r %r %r %r %d %r %r %d %r' % (len(h), len(tl), FC, BAND, TOP, WOUT, CLOCK,
                                                   mode, RAMP_LF, RAMP_GLF, pre, RAMP_P),
           ' '.join(map(str, h))]
    inp += ['%d %r' % (round(f * cyc / CLOCK), a) for f, a in tl]
    out = subprocess.run([sdopt], input='\n'.join(inp) + '\n', check=True,
                         capture_output=True, text=True).stdout.strip()
    assert len(out) == len(h)
    wbit = 0 if mode else int(out[-1])
    by = [int(out[i:i + 8], 2) for i in range(0, 32 * g, 8)]
    return name, g, by, wbit


# A bridge joins a ramp and a tone seamlessly (the noise shaping of things
# made apart would not join: a burst of hiss): free bits between the bits
# played before and after it, chosen knowing both, and fading the tone in
# (or out) over its length: a soft start (and end), no edge to click.
BRIDGE_G = 8                    # 2,817 cycles: 3.15 ms
CONTEXT_G = 16                  # groups either side it is chosen with


def bits_of(by):
    return [(v >> (7 - i)) & 1 for v in by for i in range(8)]


def ramp_target(n_cycles, up):
    out = []
    for c in range(n_cycles):
        u = (c + 0.5) / n_cycles
        out.append(-(1 - u) ** RAMP_P if up else -u ** RAMP_P)
    return out


def bridge(job):
    """A bridge for loop `name`: up (ramp up, it, the loop) or down."""
    sdopt, name, tl, loops, up = job
    g, by, wb = loops[name]
    T = loop_cycles(g)
    ks = [(round(f * T / CLOCK), a) for f, a in tl]

    def tone(t):
        return sum(a * math.sin(2 * math.pi * k * (t + 0.5) / T) for k, a in ks)
    hb = holds(BRIDGE_G)
    nb = len(hb)
    ctx = CONTEXT_G * 32
    hl, bl = holds(g), bits_of(by)
    gr, br = RAMP_G, bits_of(loops['rampup' if up else 'rampdn'][1])
    hr = holds(gr)
    hr[-1] = WRAP_A + HAND_LAST
    rt = ramp_target(sum(hr), up)
    hh, hbits = [d for _, d in HAND], [b for b, _ in HAND]
    ch = sum(hh)
    if up:
        # it is played just before the loop, as part of its first time round
        # (its last bit held GROUP); before it: the ramp up, a handover
        hb[-1] = GROUP
        cb = sum(hb)
        h0, b0 = hr[-ctx:] + hh, br[-ctx:] + hbits
        x0 = rt[sum(hr) - sum(hr[-ctx:]):] + [0.0] * ch
        xb = []
        for c in range(cb):
            u = (c + 0.5) / cb
            xb.append((0.5 - 0.5 * math.cos(math.pi * u)) * tone(c - cb))
        h1, b1 = hl[:ctx], bl[:ctx]
        x1 = [tone(t) for t in range(sum(h1))]
        fix = b0 + [2] * nb + b1
    else:
        # it follows the loop's last time round in memory (the loop's wrap
        # bit held TAIL_B); after it: the loop's wrap bit again (14 cycles),
        # a handover, the ramp down
        hb[-1] = WRAP_A
        hb.append(HAND_LAST)
        cb = sum(hb)
        h0 = hl[-ctx:] + [TAIL_B]
        b0 = bl[-ctx:] + [wb]
        t0 = sum(hl) - sum(hl[-ctx:])
        x0 = [tone(t0 + t) for t in range(sum(h0))]
        tb = sum(hl) + TAIL_B
        xb = []
        for c in range(cb):
            u = (c + 0.5) / cb
            xb.append((0.5 + 0.5 * math.cos(math.pi * u)) * tone(tb + c))
        h1, b1 = hh + hr[:ctx], hbits + br[:ctx]
        x1 = [0.0] * ch + rt[:sum(hr[:ctx])]
        fix = b0 + [2] * nb + [wb] + b1
    h = h0 + hb + h1
    x = x0 + xb + x1
    inp = ['%d 0 %r %r %r %r %r 3 %r %r 0 %r' % (len(h), FC, BAND, TOP, WOUT, CLOCK,
                                              RAMP_LF, RAMP_GLF, RAMP_P),
           ' '.join(map(str, h)), ' '.join(map(str, fix)),
           ' '.join('%.5f' % v for v in x)]
    out = subprocess.run([sdopt], input='\n'.join(inp) + '\n', check=True,
                         capture_output=True, text=True).stdout.strip()
    bits = out[len(h0):len(h0) + nb]          # (not the wrap bit after bd)
    assert out[:len(h0)] == ''.join(map(str, b0))
    by = [int(bits[i:i + 8], 2) for i in range(0, nb, 8)]
    return ('bu_' if up else 'bd_') + name, BRIDGE_G, by, 0


def nice():
    os.nice(19)


def main():
    sdopt = sys.argv[1]
    report = '--report' in sys.argv
    jobs = int(os.environ.get('GEODE_JOBS', '8'))
    with Pool(min(jobs, 8), initializer=nice) as pool:
        loops = {name: (g, by, wb) for name, g, by, wb in
                 pool.map(make, [(sdopt, n, tl) for n, tl in LOOPS])}
        tones = [(n, tl) for n, tl in LOOPS if tl]
        bridges = pool.map(bridge, [(sdopt, n, tl, loops, up)
                                    for n, tl in tones for up in (True, False)])
    for name, g, by, wb in bridges:
        loops[name] = (g, by, wb)
    if report:
        size = 0
        for name, tl in LOOPS:
            g, by, _ = loops[name]
            size += len(by)
            print('%-10s %3d groups %4d bytes %5.2f ms  %s' % (
                name, g, len(by), loop_cycles(g) / CLOCK * 1000, '  '.join(
                    '%d %+.1fc' % (f, cents(f, g)) for f, _ in tl)))
        print('total %d bytes' % size)
        return
    ms = {name: loop_cycles(g) / CLOCK * 1000 for name, (g, _, _) in loops.items()}
    out = ['; tones_sd.inc: made by tools/tonegen.py (do not edit)',
           ';',
           '; sdr_LOOP: fdb its first time round (less 1: the player pulls it)',
           '; and its groups of 4 bytes (a tone: its fade in, then the loop);',
           '; the loop again, its groups; the fade out after it, its groups;',
           '; fcb the loop\'s wrap bit.',
           '; sdr_LOOPn: a tone without its fade in.',
           ';',
           '; Play lists, for sd_run (see bench/tones.asm): each entry fdb a',
           '; loop; fcb times round (0: 256), the keys watched (mask), a key',
           '; let go goes on (1) or stops (0); fdb the list to go on with if a',
           '; key stops it; fcb the least times round before stopping, the',
           '; handover\'s bit at its end ($80 within a sound, 0 at rest), its',
           '; fade out at its end ($FF) or only if stopped (0).',
           '; fdb $FF00, LIST: go on with LIST.  fdb 0: the end.']
    tones = [n for n, tl in LOOPS if tl]
    for name in [n for n, _ in LOOPS]:
        g = loops[name][0]
        if name in tones:
            wb = '$80' if loops[name][2] else '0'
            out.append('%-15s fdb     sdl_bu_%s-1, %d, sdl_%s-1, %d, %d' % (
                'sdr_' + name + ':', name, BRIDGE_G + g, name, g, BRIDGE_G))
            out.append('                fcb     %s' % wb)
            out.append('%-15s fdb     sdl_%s-1, %d, sdl_%s-1, %d, %d' % (
                'sdr_' + name + 'n:', name, g, name, g, BRIDGE_G))
            out.append('                fcb     %s' % wb)
        else:
            out.append('%-15s fdb     sdl_%s-1, %d, sdl_%s-1, %d, 0' % (
                'sdr_' + name + ':', name, g, name, g))
            out.append('                fcb     0')

    def entry(loop, times, km, rel, stop, least, tnow=0):
        hand = 0 if loop in ('rampdn', 'off') else 0x80     # (at its end)
        out.append('                fdb     sdr_%s' % loop)
        out.append('                fcb     %d, $%02X, %d' % (times, km, rel))
        out.append('                fdb     %s' % stop)
        out.append('                fcb     %d, $%02X, $%02X' % (least, hand, tnow))

    def goto(label):
        out.append('                fdb     $FF00, %s' % label)

    def end():
        out.append('                fdb     0')
    out.append('SDD_HELD        equ     32              ; (a digit\'s list held)')
    out.append('sd_stopdn:')                        # stopped: ramp down
    entry('rampdn', 1, 0, 0, 'sd_endl', 0)
    out.append('sd_endl:        fdb     0')
    out.append('sd_upl:')                           # the ramps alone (square)
    entry('rampup', 1, 0, 0, 'sd_endl', 0)
    end()
    out.append('sd_dnl:')
    entry('rampdn', 1, 0, 0, 'sd_endl', 0)
    end()
    for name, loop, least in DIGITS:
        n = max(1, math.ceil(least / ms[loop]))
        out.append('; %s: at least %d times round (%.0f ms)' % (name, n, n * ms[loop]))
        out.append('sdd_%s:' % name)                   # (its key up already)
        entry('rampup', 1, 0, 0, 'sd_endl', 0)
        entry(loop, n, 0, 0, 'sd_endl', 0, 0xFF)
        entry('rampdn', 1, 0, 0, 'sd_endl', 0)
        end()
        out.append('sdd_%s_h:' % name)                 # (held: SDD_HELD on)
        entry('rampup', 1, ROWS, 0, 'sdd_%s_s' % name, 0)
        entry(loop, 0, ROWS, 0, 'sd_stopdn', n)
        out.append('sdd_%s_t:' % name)                 # (held 256 times round)
        entry(loop + 'n', 0, ROWS, 0, 'sd_stopdn', 0)
        goto('sdd_%s_t' % name)
        out.append('sdd_%s_s:' % name)                 # (let go in the ramp up)
        entry(loop, n, 0, 0, 'sd_endl', 0, 0xFF)
        entry('rampdn', 1, 0, 0, 'sd_endl', 0)
        end()
    for name, loop, on, off in CADENCES:
        out.append('sdc_%s:' % name)
        entry('rampup', 1, ROWS, 1, 'sd_stopdn', 0)
        if not on:
            entry(loop, 0, ROWS, 1, 'sd_stopdn', 0)
            out.append('sdc_%s_t:' % name)
            entry(loop + 'n', 0, ROWS, 1, 'sd_stopdn', 0)
            goto('sdc_%s_t' % name)
            continue
        tb = loop_cycles(BRIDGE_G) / CLOCK * 1000
        n = round((on - 2 * tb) / ms[loop])
        q = round((off - 2 * ms['rampup']) / ms['off'])
        out.append('; %.1f ms on (fades included), %.1f off (ramps included)' % (
            n * ms[loop] + 2 * tb, q * ms['off'] + 2 * ms['rampup']))
        entry(loop, n, ROWS, 1, 'sd_stopdn', 0, 0xFF)
        entry('rampdn', 1, ROWS, 1, 'sd_endl', 0)
        while q > 0:
            entry('off', min(q, 255), ROWS, 1, 'sd_endl', 0)
            q -= min(q, 255)
        goto('sdc_%s' % name)
    # the loops (a tone's fade in, loop, fade out together): as many as fit
    # in the low segment (7K), the rest here
    blocks = [[n] if n not in tones else ['bu_' + n, n, 'bd_' + n]
              for n, _ in LOOPS]
    low, here, room = [], [], LOW_SIZE
    for blk in blocks:
        size = sum(len(loops[n][1]) for n in blk)
        if size <= room:
            low += blk
            room -= size
        else:
            here += blk

    def emit(names):
        for name in names:
            by = loops[name][1]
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
