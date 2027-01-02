# mc10-game-engine reference

A sprite and sound engine for full-screen graphics games on the TRS-80
MC-10, in 6803 assembly.  This document is for people writing programs
with it: it describes every module, call, option and data format.  Each
module's source also starts with a summary of its calls.

Cycle counts in this document are 6803 E-clock cycles (894,886 a
second).  Where a figure was counted from the source or measured in the
emulator, the text says so.

## Contents

* [Capabilities at a glance](#capabilities-at-a-glance)
* [Requirements](#requirements)
* [Building a program](#building-a-program)
* [Memory layout](#memory-layout)
* [A program's skeleton](#a-programs-skeleton)
* [Compile-time options](#compile-time-options)
* [Graphics modes (gfx.asm)](#graphics-modes-gfxasm)
* [The frame tick (frame.asm)](#the-frame-tick-frameasm)
* [Sound (sound.asm)](#sound-soundasm)
* [Sine music (sdmusic.asm)](#sine-music-sdmusicasm)
* [Sprites: files and spritec](#sprites-files-and-spritec)
* [Drawing sprites (sprite.asm)](#drawing-sprites-spriteasm)
* [The sprite manager (sprman.asm)](#the-sprite-manager-sprmanasm)
* [Flight paths (flight.asm, sintab.asm)](#flight-paths-flightasm-sintabasm)
* [The star field (stars.asm)](#the-star-field-starsasm)
* [Text (text.asm, font.asm)](#text-textasm-fontasm)
* [Input (input.asm)](#input-inputasm)
* [Artifact color swap (colswap.asm)](#artifact-color-swap-colswapasm)
* [Hardware definitions (hw.inc)](#hardware-definitions-hwinc)
* [Macros (macros.inc)](#macros-macrosinc)
* [The SD card: files and overlays (MCX32-SD BIOS)](#the-sd-card-files-and-overlays-mcx32-sd-bios)
* [Debugging and measuring](#debugging-and-measuring)
* [Tools](#tools)
* [Demo programs (bench/)](#demo-programs-bench)
* [Licence](#licence)

## Capabilities at a glance

**Graphics**

* Three full-screen modes, chosen when assembling (no run-time cost):
  RG6 256x192 in 2 colors; RG6 artifact color 128x192 in black, orange,
  blue and white (NTSC only); CG6 128x192 in 4 real colors (green,
  yellow, blue, red, or buff, cyan, magenta, orange), NTSC and PAL.
* Any plain background color (`GFX_BG`): screen clear, text and halo
  sprites all use it at no extra cost.
* Color-set switch at run time (`gfx_css`), keeping the speaker bit.
* Screen clear: about 44,500 cycles (three frames).

**Sprites**

* Compiled sprites from text art (`tools/spritec`): unrolled code, one
  routine per sub-byte position, no shifting at run time.  Up to 64x192
  pixels including padding.
* Kinds: **halo** (draws and erases its old position in one pass, never
  flickers, draws in front of earlier sprites; the recommended kind),
  **self-erasing store** (`pad N`, the cheapest), **OR**, **XOR**,
  **erase**, **XOR delta** (moves one pixel in any of 8 directions in one
  pass), **masked** (`halo 0 noerase`), and **single-shift** sprites
  (`shift S`, for big sprites that never move sideways: a quarter or an
  eighth of the code).
* Sprites slide off and on the top and bottom edges whole (32-row hidden
  gutters above and below the screen).
* Measured in the emulator: 16-20 sprites a 60 Hz frame with OR draw and
  erase, 29-32 self-erasing, 16 halo sprites through the sprite manager
  with simple game logic in 74% of a frame.
* Each generated routine carries spritec's own cycle count.

**Objects**

* Sprite manager: a table of objects with 8.8 fixed-point positions and
  velocities (sub-pixel speeds), table order as draw priority, a
  per-object descriptor, optional extra game bytes per object.
* Box collision test between two objects (`hit_test`).
* Frame-list animation of an object (explosions), freeing it at the end.
* Status-band support: the manager counts sprites that touch a top band
  so the program can redraw it in front.
* Scripted flight paths: heading, turn rate and speed driven by a byte
  script (fly-and-turn, set heading, set speed, turn at once, aim at a
  target, goto, game events, side wrapping); 3 speeds (2, 1 and
  0.5 pixels a frame); half horizontal speed for the 4-color modes.
  A Python simulator (`tools/pathsim.py`) checks paths' extents.

**Sound** (background, on the timer interrupt: the game runs meanwhile)

* One voice on the 1-bit speaker: square-wave **tone** or **noise**
  (16-bit LFSR, a new random bit every HALF cycles).
* **Pitch slides**: every segment has a signed per-frame SWEEP added to
  its half-period, for zaps, falls, rising alarms and deepening rumbles.
* Effects are lists of segments (tone, noise, rest), any length.
* **Priorities**: an effect can't interrupt one of higher priority.
* **A background line** (`sndbg.asm`): a bass line, say, under the
  effects: its notes in time (by the frame count, not slowed by slow
  updates), each only when no effect is playing; with pulse-width
  plucks, an effect cutting in reads as phrasing.
* Musical note names C3-E6 (`notes.inc`) and `NOTE` / `REST` macros for
  simple tunes.
* Cost: about 128 cycles per half-period for a tone (about 149 for
  noise), so roughly 128 / HALF of the CPU: 7.5% at C4, 29% at 1 kHz.
* **Noise with a tone in it** (`SND_MIX`, an option): two voices on the
  one speaker, taking turns event by event: a buzz with a pitch in it
  (a zap, an electrocution), at the cost of plain noise.
* **Loudness**: a square wave has one loudness, the speaker's whole
  swing (no volume control as such).  With `SND_PW` (an option),
  **pulse-width tones**: the on time a share of the period, set and
  stepped every frame: narrower is quieter and thinner, so a width
  falling is a **decay** (a plucked bass, a pluck), rising a **swell**: for low notes (high ones crackle and barely decay); the same
  cost as a square.

**Music** (foreground, in two sine voices: nothing else runs meanwhile)

* Tunes of one or two pitches at a time as true sines, not square waves:
  each note a loop of speaker bits chosen ahead of time (noise shaping),
  played at about 80,000 bits a second, with ~8 ms fades in and out so
  notes join without clicks (`sdmusic.asm`, `tools/sdmusic.py`).
* Written as a text file of notes and lengths (`tunes/NAME.tun`).
* Keeps the screen in its graphics mode; any key ends a tune cleanly.
* **Loudness** set in the tune (`vol`, `solo`): quieter, or past the
  clean maximum, clipped where the voices peak together: louder (two
  voices at `vol 2` come near a square wave's loudness) and with an
  edge of urgency.  At `vol 1` sine music is about half as loud as the
  square-wave sounds, so a player who turns the volume down for those
  hears the music faint: match them.
* Memory: about 300 to 700 bytes for each different note or pair of
  notes in a tune (each used again for free); load tunes from the SD card
  as overlays to keep them out of the main program.

**Timing**

* 60 Hz frame tick (exactly 14,934 cycles apart, whatever sound plays),
  beam-independent: nothing races the beam.
* `frame_count` tick counter for timing game events.

**Other**

* Text: 3x5 font (digits, A-Z and some punctuation), 32 characters a
  line, any color, double height, BCD numbers (scores).
* Falling parallax star field (any even number of stars), optional
  "behind the text" mode and a top limit for a status bar.
* Keyboard as joystick (W A S Z, SPACE), merged with Alice/Extension
  Multiport joysticks (either port); PiKey-10 joysticks work as keys.
* Artifact color swap at run time (`col_swap`), for NTSC machines that
  power up in the other color phase.
* SD card through the MCX32-SD BIOS: load overlays (`LOADM` of a DECB
  binary while the game runs) and read and write data files (high
  scores, level data).
* **The overlay module** (`overlay.asm`): overlays assembled with the
  game (sharing its labels), kept in one file of fixed records, read on
  demand into one RAM area, or to any place and length (data lent and
  put back).
* Debug port writes (`DBGA` / `DBGB`, emulator only, dropped from
  release builds) and an on-screen CPU meter (`METER`).
* Build-time checks for direct-page, BSS, low and main segment overflow.
* A second memory layout (`MEM_20K`) for an unmodified MC-10 with
  Tandy's 16K pack, loaded from cassette (used by the split-screen demo).

### Background and foreground sound

The MC-10's speaker is one bit, on or off.  The engine's `sound.asm` is
**background** sound: one square-wave (or noise) voice toggled by the
timer interrupt, two interrupts per period, so its cost grows with the
pitch and the game keeps running while it plays.

**Foreground** sound takes the whole CPU with interrupts off and can only
run when nothing else has to happen (a title screen, a level's end, a
game over): music.

| Technique | Voices | How | Where |
|---|---|---|---|
| Sine music | 1 or 2 | Bit loops computed ahead of time (1-bit sigma-delta, noise shaped), played at about 80,000 bits a second | **engine**: `sdmusic.asm`, `tools/sdmusic.py` (see [Sine music](#sine-music-sdmusicasm)); first made for MCPHREAK's telephone tones ([proj-mcphreak](https://github.com/phiber1/proj-mcphreak)) |
| Two-voice square | 2 | Two 16-bit phase accumulators; the speaker takes the top bit of each in turn; a 58-cycle loop (about 15,400 updates a second) | a game's code, not the engine: `tone2` in Geode Runner's `src/title.inc` ([proj-geoderunner](https://github.com/phiber1/proj-geoderunner)) |

For sine the cost is set by the output bit rate, not by the number of
voices, so one sine voice takes the CPU as fully as two; its price is
memory, not time.

## Requirements

* **An MC-10 with the internal 8K RAM mod and an MCX32-SD** (the default
  layout).  The 8K mod lets the VDG show a full 6K screen
  (`$4000-$57FF`); the MCX32-SD loads the programs, moves the timer
  interrupt's RAM hook out of the screen (`$0206`), and provides the low
  segment at `$0400-$1FFF` and the SD card.
* With `MEM_20K`: an unmodified MC-10 with Tandy's 16K RAM pack, from
  cassette (see [Memory layout](#memory-layout)).
* **To build:** [ASL](http://john.ccac.rwth-aachen.de:8000/as/) (`asl`
  and `p2bin`), a C compiler (for cpp and the tools), make and Python 3.
* **To run on a PC:** the [VMC10 for Linux](https://github.com/phiber1/vmc10-linux)
  emulator, checked out next to this repository (or set `VMC10=`).
  `make run-NAME` runs it with `--mcx32sd --8k`.

## Building a program

A source goes through three steps (see the Makefile):

1. **cpp**: `cc -E -P -w -x assembler-with-cpp -Iengine -Ibuild -DDEBUG=$(DEBUG) $(CPPDEFS)`.
   `#include`, `#define` and `#if` work as in C; `/* */` comments are
   removed.  Engine files and generated sprite files (`build/`) are
   found by name.
2. **ASL**: `asl -q -L -U NAME.s` (case-sensitive symbols, a listing in
   `build/NAME.lst`).  `layout.inc` selects `cpu 6801` (the 6803 is a
   ROM-less 6801).
3. **p2decb**: `build/p2decb NAME.p NAME.bin 6000 0400-1FFF 6000-ADFF`
   writes a DECB binary, one segment per contiguous block, and fails if
   any byte lies outside the low or main segment.  The exec address is
   `$6000`, so **a program's entry point must be the first byte at
   `CODE`**.

`make` builds every `bench/*.asm`; `make DEBUG=0` is a release build;
`CPPDEFS="-DNAME=value ..."` passes extra defines.  To use the engine in
a game's own repository, add it as a submodule and copy these rules
(StarFall, Geode Runner, BUMPER JUMPER and HI-RISE SPIES do this).

Run: `make run-NAME` copies `build/NAME.bin` to `build/sd` (the
emulator's SD card) and types `LOADM"NAME"` and `EXEC`.  On real
hardware copy the `.BIN` to the SD card and type `RUNM"NAME"`.

## Memory layout

`layout.inc` defines the layout.  The default (8K mod + MCX32-SD):

| Address | Symbol | Use |
|---|---|---|
| `$0080-$00D4` | | engine direct-page variables (6803 internal RAM) |
| `$00D5-$00F7` | `PROG_DP` | free for the program's direct-page variables (35 bytes) |
| `$00F8-$00FF` | `ht_al` ... | `hit_test` scratch |
| `$0200-$03FF` | | MCX BASIC's hooks and variables (`LOADM` needs them; the timer hook is at `$0206`) |
| `$0400-$1FFF` | `LOW` .. `LOW_END` | low segment, 7K (MCX32-SD SRAM): sprites, tables, code |
| `$2000-$3FFF` | `MCX_BIOS` | MCX32-SD flash (BIOS); `$3C00-$3FFF` doubles as the top sprite gutter |
| `$4000-$57FF` | `SCREEN` .. `SCREEN_END` | the screen: 32 bytes x 192 rows |
| `$5800-$5BFF` | | bottom sprite gutter (hidden rows 192-223): nothing else may use it |
| `$5C00-$5EFF` | `BSS` .. `BSS_END` | ordinary variables, 768 bytes (`org BSS`, `rmb`) |
| `$5F00-$5FFF` | `STACK_TOP` = `$5FFF` | the stack (grows down) |
| `$6000-$ADFF` | `CODE` .. `CODE_END` | main segment, 19,968 bytes; the entry point is at `$6000` |

Above `$ADFF` BASIC's stack and strings are in use while `LOADM` runs,
which is why nothing may load there.  Neither the direct page nor BSS is
cleared at load: initialize every variable the program relies on.

**`#define MEM_20K 1`** (an unmodified MC-10 with Tandy's 16K pack,
loaded with `CLOADM` from a `.C10` image):

| Address | Symbol | Use |
|---|---|---|
| `$0080-$00FF` | | direct page, as above |
| `$4000-$4FFF` | `SCREEN` .. `SCREEN_4K_END` | the internal 4K, all of it visible to the VDG; `$4206-$4208` is the stock ROM's timer hook (`VEC_HOOK`): a program using the timer interrupt keeps its `JMP` there |
| `$5000-$8BFF` | `CODE` .. `CODE_END` | code, 15K (`LOW` = `LOW_END` = `CODE`: no low segment) |
| `$8C00-$8EFF` | `BSS` .. `BSS_END` | variables |
| `$8F00-$8FFF` | `STACK_TOP` = `$8FFF` | the stack |

With `MEM_20K` the VDG sees only 4K, so the full-screen 6K modes are not
available and the modules that assume the 6K screen do not apply:
`gfx_cls` clears `$4000-$57FF` (which overlaps `CODE` there), and the
sprite gutters at `$5800-$5BFF` are code.  The split-screen demo
(`bench/split.asm`) is the example of this layout.  Build with
`make build/NAME20k.c10`, run with `make run-NAME20k`.

### Engine direct-page variables

These are in `layout.inc`.  The ones a program reads or sets:

| Variable | Size | Module | Meaning |
|---|---|---|---|
| `frame_count` | 1 | frame | incremented by every frame tick |
| `vdg_shadow` | 1 | frame, gfx | the last value written to the VDG latch (`$BFFF`); the sound interrupt writes it back with the speaker bit |
| `obj_first`, `obj_end` | 2, 2 | sprman | the object table: first object, and the address just past the last |
| `sm_band`, `sm_dirty` | 1, 1 | sprman | status band height in rows (0 = none) and its "touched" counter |
| `ht_a`, `ht_b` | 2, 2 | sprman | the two objects for `hit_test` |
| `joy` | 1 | input | `J_*` bits from `kbd_read` |
| `snd_pri` | 1 | sound | priority of the playing effect (0 when silent) |
| `fl_event` | 1 | flight | set by `P_EVENT`, cleared by every `fl_step` |
| `fl_tx`, `fl_ty` | 1, 1 | flight | target for `P_AIM` / `fl_aim` |
| `st_seed` | 2 | stars | random seed: must be non-zero before `stars_init` |
| `st_behind` | 1 | stars | non-zero: stars pass behind what's on the screen |
| `txt_col` | 1 | text | color mask for text |
| `tx_n` | 1 | text | byte count for `txt_bcd` |

Everything else there is module scratch.  `$00F8-$00FF` is `hit_test`
scratch; end a program's own direct-page block with `DP_CHECK`.

## A program's skeleton

```
#define GFX_MODE GFX_CG6        ; optional: see Compile-time options
#define GFX_BG CG_BLUE
#include "layout.inc"           ; first: CPU, layout, hw.inc, macros, notes

                org     PROG_DP
myflag          rmb     1               ; fast variables
                DP_CHECK

                org     BSS
score           rmb     3               ; ordinary variables
objs            rmb     8*OBJ_SIZE      ; the sprite manager's table
objs_end:
                BSS_CHECK

                org     CODE            ; $6000: the entry point
start:          sei
                lds     #STACK_TOP
                jsr     gfx_init        ; the mode (and vdg_shadow), screen cleared
                clr     sm_band         ; no status band
                ldx     #objs           ; clear the table: all slots free
-               clr     0,x
                inx
                cpx     #objs_end
                bne     -
                ldx     #objs
                stx     obj_first
                ldx     #objs_end
                stx     obj_end
                jsr     frame_init      ; the tick and sound (interrupts on)
loop:           jsr     frame_wait      ; once per 60 Hz frame
                jsr     snd_frame
                jsr     kbd_read
                ...                     ; game logic
                jsr     spr_update_all  ; move and draw every object
                bra     loop

#include "gfx.asm"
#include "frame.asm"
#include "sound.asm"
#include "input.asm"
#include "text.asm"                     ; (includes font.asm)
#include "sprite.asm"
#include "sprman.asm"
#include "mygame_spr.inc"               ; from sprites/mygame.spr
                CODE_CHECK
```

Include order that works (the demos use it): `frame.asm` before
`sound.asm`; `sprite.asm` and `sprman.asm` before `flight.asm`,
`colswap.asm` and the sprite files; `flight.asm` needs `sintab.asm`.
Several engine routines patch their own code (a `JMP` or `JSR` target),
so the engine must run from RAM (it always does when loaded) and its
routines must not be called from an interrupt.

`bench/cg6demo.asm` is a complete small program in this shape.

## Compile-time options

Set with `#define` **before** `#include "layout.inc"` (or with
`CPPDEFS="-DNAME=value"` on the make line).

| Define | Default | Effect |
|---|---|---|
| `GFX_MODE` | `GFX_ARTIFACT` | `GFX_MONO`, `GFX_ARTIFACT` or `GFX_CG6` (see below) |
| `GFX_CSS` | 1 (0 for CG6) | the VDG's color set |
| `GFX_BG` | 0 | background color as a pixel value (`CG_*` in CG6) |
| `DEBUG` | 1 (the Makefile passes `DEBUG=$(DEBUG)`) | `DBGA` / `DBGB` write to the debug port; 0 removes them |
| `METER` | 0 | 1 assembles `METER_ON` / `METER_OFF` |
| `DEBUG_TICK` | 0 | 1: the frame interrupt writes `frame_count` to the debug port every tick |
| `MEM_20K` | 0 | 1: the stock 16K-pack layout |
| `OBJ_EXTRA` | 0 | game bytes per sprite manager object (from `O_USER`) |
| `AN_BASE` | 0 | offset within the game bytes of the 3 animation bytes |
| `FL_HALFX` | 0 | 1: flight paths move half as fast across (for the 4-color modes) |
| `STAR_TOP` | 0 | first screen row of the star field |
| `SND_PW` | 0 | 1: pulse-width tones in `sound.asm` (`SND_PWM`: a width, stepped every frame: decays, swells, quieter notes, for low notes); 0 leaves them out (they take 172 bytes of code, 8 of direct page) |
| `SPR_ART_ONLY` | undefined | defined: `sprite.asm` leaves out `spr_mono` and `spr_mono_d` (an artifact game never calls them; 18 bytes) |
| `TXT_NO_STR2` | undefined | defined: `text.asm` leaves out `txt_str2` (`txt_char2` stays; 22 bytes) |
| `TXT_NO_TALL` | undefined | defined: `text.asm` leaves out both tall routines, `txt_char2` and `txt_str2` (52 bytes) |
| `SND_MIX` | 0 | 1: noise with a tone in it (`SND_MIXT` on a noise segment: see [Effect format](#effect-format)); 0 leaves it out |
| `SND_CLOCK` | 0 | n: `snd_frame` steps the effect by the clock, once every n frames (`frame_count`), as many steps as are due: a slow update (a full scroll) no longer stretches an effect's segments, slides and decays.  Set n to the game's frames an update (2 at 30 a second) and call `snd_frame` once an update; effects stay written in updates.  0: one step a call, as always (about 40 bytes of code more, 1 of direct page) |

## Graphics modes (gfx.asm)

| `GFX_MODE` | Screen | Colors | Sprite x |
|---|---|---|---|
| `GFX_MONO` | RG6, 256x192 | 2: black and green (`GFX_CSS` 0) or black and buff (1) | 0-255 |
| `GFX_ARTIFACT` (default) | RG6 with CSS=1, 128x192 | black, orange, blue, white: **NTSC only** (the colors are artifacts of the NTSC signal; PAL shows stripes) | 0-127 |
| `GFX_CG6` | CG6, 128x192 | green, yellow, blue, red (`GFX_CSS` 0) or buff, cyan, magenta, orange (1): NTSC and PAL alike; **no black** | 0-127 |

Pixel values: in the 4-color modes each byte holds four 2-bit pixels,
the leftmost in bits 7-6.  CG6 values are named `CG_GREEN` (0),
`CG_YELLOW` (1), `CG_BLUE` (2), `CG_RED` (3) and, for CSS=1, `CG_BUFF`,
`CG_CYAN`, `CG_MAGENTA`, `CG_ORANGE` (0-3).  In artifact mode, at the
usual color phase, `10` is orange, `01` blue, `11` white.  In CG6 the
border around the picture is always green (CSS=0) or buff (CSS=1).

`layout.inc` then defines:

| Symbol | Meaning |
|---|---|
| `GFX_VDG` | the VDG latch byte for the mode |
| `GFX_FILL` | a byte of background pixels (`GFX_BG * $55` in the 4-color modes, `* $FF` in mono) |
| `GFX_2BPP` | 1 in the 4-color modes (sprite x 0-127), 0 in mono |
| `COLOR_BYTE(c)` | a byte of four pixels of color `c` (`c * $55`): for `txt_col` and fills |
| `TXT_AT(row, col)` | screen address of pixel row `row`, byte column `col` (0-31) |

Calls:

| Call | In | Does | Uses |
|---|---|---|---|
| `gfx_init` | | write `GFX_VDG` to `vdg_shadow` and the VDG, then `gfx_cls` | A, B, X |
| `gfx_cls` | | fill `$4000-$57FF` with `GFX_FILL`: about 44,500 cycles (counted: 29 cycles per 4 bytes) | A, B, X |
| `gfx_css` | A = 0 or non-zero | set the VDG's color set (CSS) to 0 or 1, keeping the mode and the speaker bit; B and the interrupt mask are preserved | A |

**Always change the VDG through `vdg_shadow`** (`gfx_css`, the
`VDG_SET` macro): while a sound plays, the interrupt writes
`vdg_shadow` (with the speaker bit) to the VDG latch hundreds of times
a frame, undoing any direct write.

**Background colors.**  Halo sprites (with spritec's `bg` option), their
erase routines, self-erasing store routines, text and `gfx_cls` all use
the background color, so a plain background of any color costs no extra
time.  These assume a background of 0: spritec's OR, XOR and delta
routines, the star field, and the artifact color swap.

## The frame tick (frame.asm)

One output-compare interrupt drives both the 60 Hz frame tick and the
sound.

| Call | In / out | Does | Uses |
|---|---|---|---|
| `frame_init` | | install the interrupt, silence the sound, start the tick; returns with interrupts **on** | A, B, X |
| `frame_wait` | | wait until `frame_count` changes (the next tick) | A |

* `frame_count` (direct page) is incremented every tick, wrapping at 256.
* A frame is `FRAME_CYCLES` = 14,934 cycles (262 lines of 57 cycles;
  59.92 Hz).
* `frame_init` reads the ROM's output-compare vector (`$FFF4`), which
  points at a RAM hook (`$0206` with MCX BASIC, `$4206` with the stock
  ROM), and writes `JMP frame_isr` there.  Set `vdg_shadow` before
  calling it (`gfx_init` does), or right after.
* **How it keeps time.**  The interrupt keeps two countdowns, to the next
  speaker event (`snd_tt`) and to the next tick (`snd_facc`), and sets
  the output compare register for whichever is nearer, adding to it
  rather than reading the counter, so nothing drifts.  Ticks are exactly
  14,934 cycles apart whatever sound is playing.  An event due within
  `FI_LEAD` (40) cycles is handled at once.
* **No catch-up.**  `frame_wait` waits for the *next* tick after it is
  called.  If a frame's work runs past a tick, that tick is missed and
  the game slows down for that frame; it never runs extra frames to
  catch up.
* **No beam sync.**  The MC-10 doesn't connect the VDG's field sync to
  the CPU, so the tick's phase against the picture is unknown on real
  hardware.  The engine never races the beam; halo sprites never vanish
  between erase and redraw, which is what makes flicker and tearing
  invisible.
* When silent, the interrupt still runs about twice a frame (a tick and
  an empty speaker event every 14,934 cycles).

## Sound (sound.asm)

`sound.asm` steps sound effects once a frame; the speaker is driven by
the interrupt in `frame.asm`, so the game keeps running while a sound
plays.  Include `frame.asm` too.

| Call | In | Does | Uses |
|---|---|---|---|
| `snd_play` | X = effect, A = priority | start the effect at the next `snd_frame`, unless the playing effect's priority is higher than A | A, X (documented as A, B, X) |
| `snd_frame` | | call once per frame, after `frame_wait`: advance the effect (with `SND_CLOCK`: once an update, the steps due by the clock) | A, B, X |
| `snd_stop` | | silence; the priority drops to 0 | A, B, X |

### Effect format

An effect is a list of 6-byte segments ended by a 0 byte:

```
fx_name:        fcb     FRAMES, MODE    ; FRAMES 1-255; MODE below
                fdb     HALF, SWEEP     ; half-period (cycles); signed per-frame change
                ...                     ; more segments
                fcb     0               ; the end
```

| Field | Meaning |
|---|---|
| `FRAMES` | the segment's length.  0 ends the effect, so a segment is 1-255 |
| `MODE` | `SND_TONE` (1): square wave; `SND_NOISE` ($80): random bits; `SND_REST` (0): silence |
| `HALF` | tone: the half-period in E cycles, frequency = 447,443 / HALF Hz.  Noise: a new random speaker bit every HALF cycles (lower HALF = brighter noise).  Rest: ignored |
| `SWEEP` | signed 16-bit, added to HALF every frame of the segment after its first: positive slides the pitch **down**, negative **up** |

Exactly how `snd_frame` runs a segment:

1. On the frame a segment is loaded, HALF is set as given (unclamped)
   and the mode is switched; SWEEP is not applied on this frame.
2. On each of the next FRAMES frames, SWEEP is added to the current
   half-period.  The result is clamped to `SND_MIN_HALF` (150) if it is
   below 150, **or if it is $8000 or more** (it is tested as a signed
   number).  This test runs even when SWEEP is 0.
3. On the frame after that, the next segment is loaded (or, at the 0
   byte, the sound stops and the priority drops to 0).

**Noise with a tone in it (`SND_MIX`).**  Assembled with `SND_MIX` 1, a
noise segment can carry a tone: two voices on the one speaker.

```
                fcb     FRAMES, SND_NOISE|SND_MIXT
                fdb     HALF, SWEEP
                fcb     K, 0                    ; K: the tone's half-period in speaker events (1-255)
```

The tone's frequency is 447,443 / (HALF x K) Hz.  The speaker events
take turns, one the tone's level and the next a random bit, each held
HALF cycles, so each voice is heard at about half its strength: a buzz
with a pitch in it.  (Not the two XORed: a random bit XOR anything is
still just noise.)  SWEEP slides both, the tone keeping its place in
the noise.  It costs what noise at the same HALF costs.  Such a segment
is 8 bytes, not 6.

So **a segment sounds for FRAMES + 1 frames**, with FRAMES sweep steps,
and its final half-period is HALF + FRAMES x SWEEP (clamped as above).
Keep HALF and every swept value between 150 and 32,767.  The lowest
tone is therefore about 14 Hz.

**Starting from silence.**  When nothing is playing, the interrupt's
speaker event recurs once a frame, and a new sound's first toggle waits
for that pending event, so a sound started from silence begins up to
one frame late (the emulator shows a 60-frame tone segment started from
silence sounding for 60 frames rather than 61).  A sound started while
another plays switches within one of the old half-periods.

### A background line (sndbg.asm)

Music under the play on the one square-wave voice: a line of notes
(effects) played in time, each only when no effect is playing.

| Call | Does | Uses |
|---|---|---|
| `bg_start` | X = a line, D = a wait before its first note (16ths of a frame; 0: at once): play it from its start, round and round | A, X |
| `bg_stop` | stop it (a note of it playing: silenced) | A, B, X |
| `bg_frame` | once an update, after `snd_frame`: starts its notes when they're due | A, B, X |
| `bg_rate` | (a byte) the tempo: 16 as written, 24 half as fast again, 8 half the speed; set any time | |

```
line:           fcb     36              ; frames till the next note (1-127)
                fdb     fx_d2           ; the note: an effect (or 0: a rest)
                ...
                fcb     0               ; round again
```

Its notes are played at priority 0, so any effect (priority 1 or more)
takes the speaker from them; a note falling due while an effect plays is
skipped, and the line comes back on its next note, so the beat never
shifts.  It keeps time by `frame_count`, not by the calls: a slow update
doesn't slow it.  After a long gap (sine music restarts the frame count;
a scene that doesn't call `bg_frame`) it picks up at the note it was on.
Short plucked notes (pulse-width decays, below) suit it best: a pluck
cut off by a shot sounds like phrasing, where a held square would sound
broken.  Its code and variables are together (about 90 bytes), so a game
can load it anywhere in RAM.  HI-RISE SPIES plays a bass line with it,
in D minor, plucked, under the play.

### Loudness and pulse-width tones (SND_PW)

The speaker is one bit: a square wave swings it fully, and there is no
volume to turn down.  What can change is how long it's on.  Holding the
period (the pitch) but narrowing the on time takes loudness out of the
fundamental: at a width of W 256ths of the period it is sin(pi x W /
256) of a square's, while the overtones stay, so the note also thins.

| Width | Fundamental | |
|---|---|---|
| 128 | 1 (0 dB) | a square: the loudest |
| 64 | 0.71 (-3 dB) | |
| 32 | 0.38 (-8 dB) | |
| 16 | 0.20 (-14 dB) | |
| 8 | 0.10 (-20 dB) | |

Measured in the emulator at D4: 23, 16, 10 and 4.5 for 128, 64, 32 and
16 (predicted 23, 16, 9, 4.6).  Stepping the width every frame makes an
envelope from a square-wave voice: falling, a decay (a plucked string, a
bell); rising, a swell.  The period never changes, so it costs what a
square costs: the same two interrupts a period (a few cycles more in
each).

Assemble with `SND_PW` 1 (`#define SND_PW 1` before `layout.inc`).  A
segment then may be a pulse-width tone: mode `SND_TONE|SND_PWM`, with
two more bytes:

```
fx_pluck:       fcb     16, SND_TONE|SND_PWM
                fdb     N_D3, 0         ; HALF, SWEEP as a tone's
                fcb     96, -6          ; WIDTH (1-128), WSTEP (signed, a frame)
                fcb     0
```

The width is kept within 1 .. 128 as it steps; the on time is kept to
`SND_PW_MIN` (400 cycles) at least, and a decay that reaches that floor
falls silent for the rest of its segment.  **It's for low notes.** A
speaker event can land up to about 170 cycles late (the interrupt's own
time, a frame tick beside it); a square hides that, but a short pulse
doesn't, and shorter on times crackle.  So the floor is where a decay
must end, and how far a note can fall before it depends on its pitch:

| Note | Narrowest width | Fundamental there |
|---|---|---|
| D2 | 8 | -20 dB |
| A3 | 25 | -10 dB |
| C5 | 60 | -3.5 dB |
| E5 | 75 | -2 dB |

A bass plucks and fades beautifully; a middle note thins and fades a
little; a high note barely decays at all (it plays, then stops at the
floor: held there, it would only ring on thin, a tail that isn't part
of the sound).  Use plain squares, and their lengths, for high sounds.  Segments of other modes are as before (6 bytes) and may be
mixed with these in an effect.  `bench/pwm.asm` (`make run-pwm`) plays a
square, a decay, a swell, the widths held in turn, a plucked motif and a
high bell.

Sine music's loudness is set in its tune instead (`vol`, `solo`: see
[Sine music](#sine-music-sdmusicasm)); at its clean maximum it is about
half a square's loudness (two voices), so match the two: `vol 2` for the
music, or narrower widths for the effects.

**Priorities.**  `snd_play` compares A with `snd_pri` (unsigned): if A is
lower, the call is ignored; if equal or higher, the new effect replaces
the old one (from the next `snd_frame`).  `snd_pri` is 0 when nothing
plays, so any effect starts then.  Equal priority restarts: an effect of
priority 1 replaces another of priority 1.

**Noise.**  A 16-bit Galois LFSR (taps `$B400`, seeded `$ACE1` by
`frame_init`, period 65,535); each speaker event shifts it once and
outputs its low bit.

### Notes and music

`notes.inc` (generated by `tools/mknotes.py`) names half-periods for
equal temperament with A4 = 440 Hz, from `N_C3` (3420, 130.8 Hz) to
`N_E6` (339, 1318.5 Hz).  Sharps are `S`: `N_C3 N_CS3 N_D3 N_DS3 N_E3
N_F3 N_FS3 N_G3 N_GS3 N_A3 N_AS3 N_B3`, the same for octaves 4 and 5, and
`N_C6` to `N_E6` in octave 6.

`macros.inc` has two music macros:

```
NOTE    pitch, frames   ; fcb frames-2, SND_TONE / fdb pitch, 0
                        ; fcb 2, SND_REST / fdb 0, 0
REST    frames          ; fcb frames, SND_REST / fdb 0, 0
```

Because each segment lasts FRAMES + 1 frames, `NOTE p, n` takes n + 2
frames (n - 1 sounding, 3 silent) and `REST n` takes n + 1.  `NOTE`
needs n of at least 3.

### Examples

From `bench/shooter.asm` and `bench/waves.asm`:

```
fx_zap:         fcb     8, SND_TONE     ; ~1 kHz sliding down to ~450 Hz
                fdb     450, 70
                fcb     0
fx_boom:        fcb     4, SND_NOISE    ; a crack, then a deepening rumble
                fdb     400, 0
                fcb     24, SND_NOISE
                fdb     600, 30
                fcb     0
```

A rising siren and a short tune:

```
fx_siren:       fcb     30, SND_TONE    ; up from ~300 Hz to ~1.2 kHz
                fdb     1500, -38
                fcb     30, SND_TONE    ; and back down
                fdb     360, 38
                fcb     0
tune:           NOTE    N_C5, 10
                NOTE    N_E5, 10
                NOTE    N_G5, 20
                REST    10
                fcb     0
```

```
                ldx     #fx_zap
                ldaa    #1              ; priority
                jsr     snd_play
```

### CPU cost

Every half-period is one interrupt.  Counted from `frame.asm` with 6803
cycle counts, for a tone half-period that isn't also a frame tick:

| Part | Cycles |
|---|---|
| interrupt entry (stack the registers, fetch the vector) | 12 |
| `JMP frame_isr` in the RAM hook | 3 |
| `frame_isr` / `fi_due`: `LDAA TCSR`, `LDD`, `SUBD`, `BGT`, `ADDD`, `STD`, `JMP` (`fi_disp`) | 27 |
| `fi_tone`: `LDAA`, `EORA`, `STAA` (shadow), `STAA VDG`, `BRA` | 15 |
| `fi_count` (tick not due): `LDD`, `SUBD`, `BGT` | 12 |
| `fi_nf`: `STD`, `LDD`, `SUBD`, `BCS` (taken), `LDD`: the next speaker event is nearer than the tick | 20 |
| `fi_f2`: `STD`, `LDD OCR`, `ADDD`, `STD OCR`, `SUBD FRC`, `SUBD #`, `BMI` | 29 |
| `RTI` | 10 |
| **total** | **128** (131 when the tick is nearer: `BCS` not taken, `LDD`, `BRA`) |

A noise event replaces `fi_tone`'s 15 cycles with 34-41 (`fi_noise`), so
about 147-154 cycles.  The interrupt that is also a frame tick costs 10
more (`ADDD #`, `INC frame_count`).

Measured in the emulator with `bench/sndtest.asm` (idle-loop iterations
of 9 cycles per frame: 1,632 silent): a 1 kHz tone (HALF 447, 33.4
interrupts a frame) left about 1,158, a drop of about 4,270 cycles a
frame, 128 per interrupt; noise at HALF 500 dropped about 4,450, 149 per
interrupt.  The count and the measurement agree.

So a sound takes about **128 / HALF of the CPU** (noise about 149 /
HALF):

| Pitch | HALF | CPU |
|---|---|---|
| C4, 262 Hz | 1710 | 7.5% |
| C5, 523 Hz | 855 | 15% |
| 1 kHz | 447 | 29% |
| C6, 1047 Hz | 428 | 30% |
| 1.5 kHz | 300 | 43% |
| `SND_MIN_HALF` | 150 | 85% |

High pitches are expensive: keep sounds that play during heavy frames
low or short.  Below about 170 cycles the interrupt can't finish before
the next event is due (`FI_LEAD`), and the game all but stops.

## Sine music (sdmusic.asm)

Music in one or two true sine voices, for the moments a game can stop
for it.  `sdm_play` takes the whole CPU with interrupts off while it
plays: no frame ticks, no sound effects, nothing drawn.

| Call | Does | Uses |
|---|---|---|
| `sdm_play` | X = a tune: play it to its end, or until a key is pressed (the note playing finishes its time round its loop and fades out, so no click).  Returns carry set if a key stopped it. | A, B, X; returns with interrupts **on** |

* It needs `frame.asm` and `sound.asm`: it stops any sound effect first
  (`snd_stop`) and restarts the frame tick after (`frame_init`), so
  `frame_count` starts again from 0; a game that times its updates from
  `frame_count` must start its count again.
* The screen keeps its mode: every speaker write carries the mode bits
  from `vdg_shadow` (read when the tune starts), at no cost in speed.
* A key held when the tune starts doesn't stop it; a key pressed after
  does.  The keyboard's columns are left all strobed (`P1DAT` = 0).
* Its variables are in its own code, not the direct page (the timing
  depends on it).

**How it sounds like a sine.**  The speaker is one bit.  The player
sends it a bit about every 10 cycles (about 80,000 a second; a bit held
10 to 45 cycles, depending on where it falls in the player's loop), and
each bit was chosen ahead of time by `tools/sdopt.c` so that the sound
below a few kHz is as near as it can be to the notes: noise shaping, the
way a 1-bit DAC works, computed for the player's exact timing.  The
noise that remains is pushed up in pitch, where a TV and the ear hear it
least; a faint hiss can remain.

**A tune** is a text file, a note a line:

```
# fanfare.tun
C5 E5   200         two pitches together, 200 ms (fades included)
G4      150         one pitch
-       50          a rest
vol 0.8             the notes after this, at 0.8 of full loudness
solo 1.4            one-pitch notes after this at 1.4 instead (default: vol)
carry               keep the beat (see below)
tol 12              loops tuned to within 12 cents (default 5): smaller data
mark tune_b         the list ends here; a second list, tune_b, goes on from it
```

**Two lists, one set of loops (`mark`).**  `mark NAME` ends the tune's
list (`fdb 0`) and starts another labelled NAME, the beat carried on
from the first: play the first, do something brief (redraw a screen in
a rest), play the second.  Their notes share one set of loops.

**Its records in two places (`--split=BYTES`).**  With
`tools/sdmusic.py ... --split=N` the first N bytes (the lists, then the
note records that fill the room best, largest first) come before a line
`SDM_SPLIT`, the other records after it; define it as a macro that moves
on to another free area (`org`): a tune bigger than any one free stretch
of memory.  Each record stays whole.

**Loudness.**  `vol 1` is the loudest a note gets cleanly (its sines'
peaks summed to 0.88 of the speaker's swing).  Past 1 the peaks clip
where the voices line up: louder, and edgier: a sense of intensity or
urgency that can suit the music.  Measured in the emulator, two voices
at `vol 1` are about half as loud (RMS) as a square-wave sound; `vol
1.3` +2.5 dB, `vol 1.6` +3.5 dB, `vol 2` +4.5 dB, near a square's.  A
game whose sound effects are square waves should match them (players
turn the volume to the effects; the music then comes out faint):
HI-RISE SPIES plays all its music at `vol 2`.  `vol` scales the sum of
a note's sines, so a one-pitch note at `vol 2` clips almost to a square;
`solo` sets one-pitch notes apart (about 1.4 matches two voices at
`vol 2`).  Loudness doesn't change a tune's size.  Clipping also mixes the two
voices into beat tones: an octave up they turn into an audible wobble
between the notes, where `vol 1` stays clean.

**Keeping the beat (`carry`).**  Each note lasts a whole number of its
loop (its fades added), so each is a few ms off its written length,
more for dyads with long loops (80-120 ms).  Rounded alone, a run of
notes off the same way adds up: 60-80 ms over 40 notes, heard as a
drag or a rush.  `carry` anywhere in the tune carries each note's
rounding into the next's, so the tune keeps its beat to within one
loop; without it each note is rounded alone, as tunes made before it.

Pitches use `notes.inc`'s names (`C3` .. `E6`, sharps `CS`, `DS` ...) or
a frequency in Hz.  `tools/sdmusic.py` turns it into data:

```
python3 tools/sdmusic.py build/sdopt tunes/fanfare.tun tune_fanfare > build/fanfare_tun.inc
python3 tools/sdmusic.py build/sdopt tunes/fanfare.tun x --report    (sizes, tuning)
```

The engine's Makefile does this for every `tunes/NAME.tun`
(`build/NAME_tun.inc`, the tune labelled `tune_NAME`).  Include the file
and play it:

```
#include "sdmusic.asm"
#include "fanfare_tun.inc"
                ...
                ldx     #tune_fanfare
                jsr     sdm_play
```

**Each note** (a pitch, or two together) is a loop of bits repeated, with
a fade in before it and a fade out after it (20 groups of 4 bytes each,
about 7.8 ms), the fades chosen together with the loop's bits so the
joins are seamless.  Notes and rests meet at silence, so a tune's notes
are slightly articulated, never clicking.  The loop's length is chosen so
each pitch fits a whole number of cycles into it, to within 5 cents (too
little to hear in a note), and so that every length the tune gives that
note comes out in whole times round to within 8 ms where it can: the
loop repeats in tune and the rhythm stays even.  Loops last about 6 to
110 ms (two pitches far from a simple ratio need longer ones); one entry
holds at most 255 times round.

**Memory.**  Each *different* note or pair costs its loop plus 160 bytes
of fades: about 300 bytes for one pitch, 350 to 700 for a pair, and is
shared by every use in the tune.  A short fanfare of a handful of chords
comes to a few kilobytes: games can load tunes from the SD card as
overlays (see [The SD card](#the-sd-card-files-and-overlays-mcx32-sd-bios))
into memory they don't need while the music plays.

**Format** (what sdmusic.py writes; for reference):

```
TUNE:     fdb NOTE ; fcb TIMES        each entry: a note's record, its
          ...                         times round its loop (1-255)
          fdb 0                       the end
NOTE:     fdb FADEIN-1, FCNT           its fade in and first time round:
          fdb LOOP-1, CNT              ... start, groups of 4 bytes; the loop;
          fdb FADEOUT-1, TCNT          ... the fade out (just after the loop)
          fcb WBIT                     the bit written at each wrap ($80 or 0)
```

`tools/sdmusic.py` reads the player's timing from the `SDM_T` comments in
`engine/sdmusic.asm`; changing the player's loop means changing them.
`bench/music.asm` plays `tunes/demo.tun` (a melody over a bass line,
about 10 s, 11K) over an artifact-color picture; `tunes/test.tun` holds
single pitches and pairs for checking pitch.

## Sprites: files and spritec

`tools/spritec` compiles text-art sprites (`sprites/NAME.spr`) into
unrolled 6803 code (`build/NAME_spr.inc`).  The Makefile builds every
`sprites/*.spr` this way; `build/NAME_equ.inc` (`spritec -e`) has only
the constants.

### File format

```
# Lines outside a sprite are ignored (comments).
sprite NAME MODE [options]
<rows of art, one line per pixel row>
end
```

| `MODE` | Art characters | Pixels a byte |
|---|---|---|
| `mono` | `.` or space: transparent; **any other character**: a set pixel | 8 |
| `artifact` | `O` orange (10), `B` blue (01), `W` white (11); any other non-transparent character is opaque black (00) | 4 |
| `cg6` | `G` green, `Y` yellow, `B` blue, `R` red (CSS=0); `W` buff, `C` cyan, `M` magenta, `O` orange (CSS=1); values 0-3 by position.  Any other character is an error | 4 |

The width is the longest line; every line inside the block is a row
(an empty line is a transparent row).  Limits: 64 pixels wide and 192
rows, including padding.

Options, in any order after the mode:

| Option | Meaning |
|---|---|
| `halo N` / `halo X Y` | **the recommended kind.**  Pads the art by X pixels across and Y rows down (`halo N`: both N) and builds a halo: every pixel within X across and Y down of a sprite pixel.  The routine clears the halo to the background and draws the sprite in one read-modify-write pass (plain stores where a byte is all halo).  It erases the old position as long as the sprite moved at most X across and Y down, so no erase pass is needed and the sprite is never missing.  Later sprites cover earlier ones with a thin background outline.  0-16 |
| `pad N` | a blank border of N pixels stored with the sprite: the `_sr` store routine writes the whole padded box (background included), erasing the old position if it moved at most N.  Cheapest; overlapping sprites cut boxes out of each other.  0-16 |
| `delta` | also XOR delta routines (below).  Needs a background of 0; not with `shift` |
| `shift S` | compile only sub-byte position S (0-3 in the 4-color modes, 0-7 mono); every table entry points at it.  The program must keep `x & 3` (or `x & 7`) equal to S |
| `bg C` | the background color, as one of the mode's letters (`mono`: any non-transparent letter means 1).  Halo, erase and store routines fill with it.  Default 0 |
| `noerase` | halo sprites only: leave out the erase routines; the descriptor's erase entry is 0 |

`halo 0` with `noerase` makes a plain masked sprite: only its own
pixels are written (about half the code).  With a halo, `pad` is
ignored (the halo sets the padding).

### What spritec emits

For a sprite NAME, with `s` the sub-byte shift (0-3 or 0-7):

| Label | When | What |
|---|---|---|
| `NAME_W`, `NAME_H` | always | size in pixels **including** the padding |
| `NAME_SHIFTS` | always | 4 or 8 |
| `NAME_PADX`, `NAME_PADY` (`NAME_PAD` = `NAME_PADX`) | always | padding across and down |
| `NAME_hr` -> `NAME_hr<s>` | halo | table of halo routines |
| `NAME_er` -> `NAME_er<s>` | not `noerase` | erase: clears to the background every byte holding a sprite pixel (whole bytes) |
| `NAME_dsc` | halo | sprite manager descriptor |
| `NAME_or`, `NAME_xr` | not halo | OR and XOR routines (XOR twice to erase) |
| `NAME_sr` | `pad`, not halo | store routines |
| `NAME_dt` -> `NAME_dt<d>` -> `NAME_d<d>s<s>` | `delta` | 9 direction tables (d = (dy+1)x3 + (dx+1); d = 4, no move, points at `NAME_dnop`) of one routine per shift |

Every routine takes X = the screen address of the padded box's top-left
byte and returns with X changed.  OR and XOR routines use A; halo, store
and erase routines use A and B; rows past the eighth are reached with
`LDAB #n` / `ABX`, so B is always destroyed.  Each routine ends with
spritec's own cycle count as a comment (`rts ; 330 cycles + rts`): look
in `build/NAME_spr.inc` to budget a frame.

`spritec -e` emits only the constants, for code assembled separately
from the sprites (an overlay loaded later).

A descriptor, written by spritec for every halo sprite (or by hand):

```
NAME_dsc:       fdb     NAME_hr, NAME_er, spr_art   ; draw table, erase table (0: none),
                                                    ; spr_art (4-color) or spr_mono
                fcb     PADX, PADY, VW, VH          ; padding, visible width and height
```

To look at a sprite file without writing a program: `make run-view
VIEW=sprites/NAME.spr`.

### Speed

Measured in the emulator, erasing, moving and redrawing every sprite each
frame on a black background:

| Sprite | Method | Cycles each | Per 60 Hz frame |
|---|---|---|---|
| 16x16 mono | OR draw, clear erase | ~760 | 18 |
| 8x16 4-color | OR draw, clear erase | ~730 | 20 |
| 16x16 mono, `pad 3` | self-erasing store | ~463 | 32 |
| 8x16 4-color, `pad 3` | self-erasing store | ~507 | 29 |
| 16x16 mono, `halo 1` | halo, via the sprite manager, with simple game logic | ~690 | 16 use 74% of a frame |

A non-zero `bg` adds at most 2 cycles to a few bytes per halo sprite.

## Drawing sprites (sprite.asm)

| Call | In | Does |
|---|---|---|
| `spr_mono` | A = x (0-255), B = y, X = a mono routine table | call the routine for `x & 7` at the screen address of (x, y) |
| `spr_art` | A = x (0-127), B = y, X = a 4-color routine table | the same for `x & 3`; used for artifact **and** CG6 |
| `spr_mono_d` | A = **old** x, B = **old** y, X = `NAME_dt<d>` | XOR delta move by one pixel in direction d |
| `spr_art_d` | the same, 4-color | |

All use A, B and X (plus whatever the routine uses).  `spr_mono` and
`spr_art` take about 63 cycles plus the routine (counted; the source says
"about 60").  They patch the routine's address into a `JMP`.

To pick a delta table: `ldx #NAME_dt`, add 2 x d, `ldx 0,x`.  Draw the
sprite once with `NAME_xr` first; the delta routines then move it.

**The y byte and the gutters.**  `rowtab` (512 bytes) maps every y byte
to a row address:

| y | Address | |
|---|---|---|
| 0-191 | `$4000-$57FF` | the screen |
| 192-223 | `$5800-$5BFF` | hidden memory below the screen |
| 224-255 (= -32..-1) | `$3C00-$3FFF` | the MCX32-SD's flash, which ignores these writes |

So a sprite can slide off the bottom or in from the top whole, as long as
it stays within 32 rows of the screen.  Nothing else may use
`$5800-$5BFF`.  (The flash only programs after an unlock sequence at chip
offsets `$5555` and `$2AAA`, which this window can't address.)  There is
no horizontal clipping: a sprite whose box runs past the right edge
draws into the start of the next row.

## The sprite manager (sprman.asm)

The program provides a table of objects (`obj_first` .. `obj_end`, an
address just past the last).  **Table order is priority:** each object
is drawn in front of the ones before it.

An object (`OBJ_SIZE` = 10 + `OBJ_EXTRA` bytes):

| Offset | Name | Meaning |
|---|---|---|
| 0, 1 | `O_X`, `O_XF` | x: pixel, fraction (8.8) |
| 2, 3 | `O_Y`, `O_YF` | y: pixel (the `rowtab` y byte), fraction |
| 4 | `O_DX` | dx, signed 8.8 (2 bytes) |
| 6 | `O_DY` | dy, signed 8.8 (2 bytes) |
| 8 | `O_SPR` | descriptor address; 0 = a free slot |
| 10 | `O_USER` | first of the `OBJ_EXTRA` game bytes |

The position is the padded box's top-left; the visible art starts
`PADX`, `PADY` further in.  Descriptor offsets: `D_DRAW` 0, `D_ERASE` 2,
`D_CALL` 4, `D_PADX` 6, `D_PADY` 7, `D_VW` 8, `D_VH` 9.

| Call | In | Out | Does | Uses |
|---|---|---|---|---|
| `spr_update_all` | | | for every object with `O_SPR` non-zero: add dx to x and dy to y, then draw it with its descriptor's draw table | A, B, X |
| `obj_erase` | X = object | | erase its image at its current position with the descriptor's erase table (nothing if `O_SPR` is 0) | A, B, X |
| `hit_test` | `ht_a`, `ht_b` = objects | carry set: hit | do their visible boxes overlap? | A, B, X, `$F8-$FF` |
| `obj_anim_start` | X = object, D = frame list | | erase its image, start the list | A, B, X |
| `obj_anim_step` | X = object | carry set: the list ended | count down; on a frame change erase and switch sprite | A, B, X |

Details:

* **Speed limits with halo sprites:** keep `|dx|` at most the halo's
  width across and `|dy|` at most its height down (`$0100` = 1 pixel a
  frame).  For a bigger jump, `obj_erase` first.
* **Removing an object:** `obj_erase` it, then clear `O_SPR` (both
  bytes).  Don't `obj_erase` a `noerase` sprite (its erase table is 0).
* **Cost:** about 170 cycles per object plus its draw routine (counted
  from the source, including `spr_art`/`spr_mono`); about 35 more when
  its descriptor differs from the previous object's (keep objects of one
  type together).  A free slot costs about 30.
* **Status band:** if `sm_band` is non-zero, `spr_update_all` increments
  `sm_dirty` for every object whose y (after moving) is less than
  `sm_band` or 224 and over (coming in from above), and `obj_erase` does
  the same.  After `spr_update_all`, if `sm_dirty` is non-zero, redraw
  the band (it then covers the sprites) and clear `sm_dirty`.  Set
  `sm_band` to 0 if there's no band.
* **hit_test:** each box is (`O_X` + `PADX`, `O_Y` + `PADY`, `VW`,
  `VH`); the boxes overlap when, on each axis, `(a_left - b_left + a_w -
  1) < (a_w + b_w - 1)` as unsigned bytes.  Both objects need a
  descriptor with sizes.

### Animation

A frame list, played on an object:

```
explode:        fdb     boom1_dsc       ; descriptor for this frame
                fcb     4               ; frames to show it (1-255)
                fdb     boom2_dsc
                fcb     4
                fdb     0               ; the end: the object is erased and freed
```

Its state takes 3 of the object's game bytes, at `AN_BASE`:
`AN_PTR` (`O_USER+AN_BASE`, 2 bytes, the current entry) and `AN_CNT`
(`O_USER+AN_BASE+2`).  `#define AN_BASE n` and an `OBJ_EXTRA` that
covers it (`bench/waves.asm`: `OBJ_EXTRA 10`, flight's 7 bytes then
`AN_BASE 7`).

`obj_anim_start` sets `AN_PTR`, erases the current image and loads the
first entry (`O_SPR` and `AN_CNT`).  Call `obj_anim_step` once a frame;
it does not check `AN_PTR` itself, so only call it for animating objects
(the program can test `AN_PTR` for 0, which `an_end` stores).  At the
end it erases the object and sets `O_SPR` and `AN_PTR` to 0 and returns
with carry set.  The object keeps moving by its velocity while it
animates.

## Flight paths (flight.asm, sintab.asm)

An object flies by heading, turn rate and speed: each frame its heading
changes by the turn rate and its velocity (`O_DX`, `O_DY`) is set from
the heading and speed; `spr_update_all` then moves it.  A short byte
script drives the turn rate, so a swooping path is a few bytes, and
every object running the same script flies the same path.

**Headings** are 0-255: 0 right, 64 down, 128 left, 192 up.  **Speeds**
(`F_SPD`): 0 = 2 pixels a frame, 1 = 1, 2 = 0.5 (values above 2 act as
2).  The velocity is `2 sin` from `sintab` (8.8), halved once or twice.
`#define FL_HALFX 1` halves the horizontal component, for the 4-color
modes, where a pixel is two screen pixels wide: paths keep their shapes.
At speed 0 an object moves up to 2 pixels a frame (1 across with
`FL_HALFX`), so give its sprite a halo that covers that (`halo 1 2` in
`sprites/waves.spr`).

Object fields (game bytes; `OBJ_EXTRA` must be at least `FL_BYTES` = 7,
which the assembly checks):

| Field | Offset | Meaning |
|---|---|---|
| `F_ANG` | `O_USER` | heading |
| `F_TURN` | `O_USER+1` | heading change per frame (signed) |
| `F_CNT` | `O_USER+2` | frames left in the current `P_FLY` |
| `F_SPD` | `O_USER+3` | speed 0-2 |
| `F_PC` | `O_USER+4` | 2 bytes: the next script byte |
| `F_FLAGS` | `O_USER+6` | `FF_WRAP` ($01) set by `P_WRAP` |

Calls:

| Call | In | Does | Uses |
|---|---|---|---|
| `fl_start` | X = object, D = script | set `F_PC`, clear `F_CNT`, `F_TURN`, `F_FLAGS`.  `F_ANG` and `F_SPD` are left as they are: set them, or begin the script with `P_HEAD` and `P_SPEED` | (none) |
| `fl_step` | X = object | once per frame, before `spr_update_all`: clear `fl_event`; if the current `P_FLY` is done, run commands up to the next `P_FLY`; then turn and set the velocity | A, B, X |
| `fl_velocity` | X = object | set `O_DX`, `O_DY` from `F_ANG` and `F_SPD` | A, B, X |
| `fl_aim` | X = object | `F_ANG` = heading from the object's (`O_X`, `O_Y`) to (`fl_tx`, `fl_ty`), to within a couple of degrees | A, B, X |

After `fl_step`, test `fl_event` (0 = none) for the game's events.

### Script commands

| Bytes | Command | Effect |
|---|---|---|
| `P_FLY, n, t` | 0 | fly n frames (1-255; 0 means 256) turning by t (signed) each frame, starting this frame.  The velocity is recomputed every frame while turning, and on the first frame of every `P_FLY` |
| `P_HEAD, h` | 1 | heading = h |
| `P_SPEED, s` | 2 | speed = s (0-2) |
| `P_GOTO` / `fdb addr` | 3 | continue at addr (loops) |
| `P_AIM` | 4 | heading = toward (`fl_tx`, `fl_ty`) now (1 byte) |
| `P_EVENT, n` | 5 | `fl_event` = n for the game this frame |
| `P_TURNBY, n` | 6 | heading += n at once (128 = an instant U-turn) |
| `P_WRAP, f` | 7 | `F_FLAGS` = f: 1 lets the object fly through the sides; the **game** must test `FF_WRAP` and wrap it (the engine only stores the flag) |

Commands other than `P_FLY` take no time: `fl_step` runs them all until a
`P_FLY`.  Two `P_EVENT`s before one `P_FLY` leave only the second.  A
loop with no `P_FLY` in it hangs `fl_step`.  Codes above 7 act as
`P_EVENT`.

Example (adapted from `bench/waves.asm`): fly down, loop, jink, signal
the game to drop a bomb, and repeat.

```
path_loopL:     fcb     P_SPEED, 0      ; 2 pixels a frame
                fcb     P_HEAD, 64      ; heading down
pl_rep:         fcb     P_FLY, 40, 0    ; straight down for 40 frames
                fcb     P_EVENT, 1      ; the game drops a bomb
                fcb     P_FLY, 64, 4    ; a full circle: 64 frames x 4
                fcb     P_EVENT, 1
                fcb     P_TURNBY, -48   ; jink
                fcb     P_FLY, 12, 0
                fcb     P_TURNBY, 48
                fcb     P_FLY, 16, -2
                fcb     P_FLY, 60, 0
                fcb     P_HEAD, 64
                fcb     P_GOTO
                fdb     pl_rep
```

```
                ldx     #obj
                ldd     #path_loopL
                jsr     fl_start
                ...
                ldx     #obj            ; every frame
                jsr     fl_step
                ldaa    fl_event
                cmpa    #1
                beq     drop_bomb
```

`sintab.asm`: `sintab`, 256 `fdb` entries of `int(512 sin(i x 2pi/256))`,
that is 2 sin(angle) in 8.8; angle 64 points down the screen.  Flight
uses it; programs may too.

## The star field (stars.asm)

Single-pixel stars fall at a few speeds (parallax).  A star is touched
only on the frames it completes a whole row: erase the old pixel, move
down a row, plot the new one.  Stars are ORed onto the screen, so the
background must be 0.

The program provides the table `star_tab` .. `star_end`: an **even**
number of stars of `STAR_SIZE` (5) bytes:

| Offset | Name | Meaning |
|---|---|---|
| 0 | `S_ADDR` | screen address of the pixel's byte (bit 15 set: not drawn) |
| 2 | `S_MASK` | the pixel's bits |
| 3 | `S_FRAC` | row fraction |
| 4 | `S_SPD` | speed: rows per update x 256, at most `$FF`.  `$C0` and above: a 2-bit-wide star (white in artifact color); below: 1 bit (an orange or blue speck) |

Fill in `S_SPD`; `stars_init` sets the rest.

| Call | Does | Uses |
|---|---|---|
| `stars_init` | place every star at a random row (from `STAR_TOP` down), column and bit, and plot it | A, B, X |
| `stars_update` | once per frame: update half the stars (odd and even alternately), so each star moves `S_SPD`/256 rows per **two** frames.  About 20 cycles per star updated, 75 when it moves (source figures) | A, B, X |

* Set `st_seed` (2 bytes) to any non-zero value first.
* `#define STAR_TOP n`: stars stay at row n and below (under a status
  bar); a star leaving the bottom re-enters at row `STAR_TOP` at a
  random column.
* `st_behind` non-zero: a star is plotted only into an empty (zero) byte,
  so stars pass behind a title's text; zero for the game.
* Call `stars_update` **before** `spr_update_all`: sprites drawn after
  cover the stars and repair any sprite pixel a star's erase touched.

## Text (text.asm, font.asm)

A 3x5 font, one byte across (three 2-bit pixels and a gap) by 5 rows, so
a line holds 32 characters.  Made for the 4-color modes; in mono each
font pixel is two pixels wide.  Text is drawn with plain stores: it
replaces what is under it, with the background color around the letters.

| Call | In | Out | Does |
|---|---|---|---|
| `txt_char` | A = character, X = screen address | X = next cell | draw one character, 5 rows |
| `txt_str` | X = screen address, D = string (0-terminated) | X = next cell | draw a string |
| `txt_char2` | as `txt_char` | X = next cell | double height (10 rows) |
| `txt_str2` | as `txt_str` | X = next cell | double height |
| `txt_bcd` | X = screen address, D = first BCD byte, `tx_n` = byte count (1-255) | X = next cell | two digits per byte, high digit first; leading zeros are drawn |

All use A, B and X.  `txt_char` is about 130 cycles with a background of
0 (source figure, confirmed by count); a non-zero `GFX_FILL` adds about
130 more (a 5-byte loop that puts the background around the letters).

* **Position:** `TXT_AT(row, col)` = `SCREEN + row x 32 + col`, with row
  in pixel rows (0-191) and col 0-31.  "Next cell" is X + 1: text does
  not wrap to the next text line (past column 31 it continues one pixel
  row down at the left).
* **Color:** `txt_col` masks the white font.  CG6: `COLOR_BYTE(c)`
  (`COLOR_BYTE(CG_RED)`).  Artifact: `TXT_WHITE` ($FF), `TXT_ORANGE`
  ($AA), `TXT_BLUE` ($55) at the usual color phase (after `col_swap`,
  use the other one).  Mono: $FF.  Set `txt_col` before drawing.
* **Characters:** ASCII 32-90: space, `! ' , - . / 0-9 : = ? A-Z`.  The
  others in that range (`" # $ % & ( ) * + ; < > @`) are blank.  No
  lower case; codes outside 32-90 draw garbage.
* `font.asm` (295 bytes) is generated by `tools/mkfont.py` from the
  glyph art in that script; `text.asm` includes it.

## Input (input.asm)

| Call | Does | Uses |
|---|---|---|
| `kbd_read` | read the keys and Multiport joysticks into `joy` | A, B |

`joy` bits: `J_UP` $01 (W), `J_DOWN` $02 (Z), `J_LEFT` $04 (A),
`J_RIGHT` $08 (S), `J_FIRE` $10 (SPACE).

* The keys are read from the matrix (port 1 selects a column, `$BFFF`
  returns the rows, 0 = pressed); all columns are deselected at the end.
* Then each Alice/Extension Multiport joystick port (`MP_LEFT` = `$BF34`,
  `MP_RIGHT` = `$BF30`; bit 0 up, 1 down, 2 left, 3 right, 4 fire, set
  while pressed) is ORed in, unless it reads up+down or left+right at
  once, which no stick can do.  Without a Multiport those addresses read
  the keyboard's rows, all ones, so they're ignored.  A one-player game
  thus takes whichever stick is plugged in.
* The emulator maps the arrow keys to W A S Z; a PiKey-10 presents its
  joystick as these keys.
* Cost: about 110 cycles (source figure); counting the code gives about
  120 without Multiport sticks and up to about 160 with them.

## Artifact color swap (colswap.asm)

Which artifact color a bit pair shows (10 or 01) depends on the VDG's
color phase, which on real NTSC machines can differ between power-ups.
`col_swap` walks compiled halo routines and swaps the two bits of every
pixel in every data byte, so orange becomes blue and blue orange.
Running it again swaps back.

| Call | In | Uses |
|---|---|---|
| `col_swap` | X = a list of descriptors, `fdb a_dsc, b_dsc, ..., 0` | A, B, X |

* It patches the routines in each descriptor's **draw** table (4
  routines, one per shift).  Erase routines need no change for a
  background of 0.
* It decodes only the instructions spritec generates (`LDAA`/`ORAA`/
  `EORA #`, `LDAB #` unless followed by `ABX`, `LDD #`, `ANDA #`, `LDAA`/
  `STAA`/`STD n,X`, `CLRA`, `CLRB`, `ABX`, `RTS`).
* Sprites compiled with `shift S` have all four table entries pointing at
  one routine, so it would be swapped four times (no change): don't use
  `shift` on sprites that need swapping.
* The program must also swap its own colors (text: `TXT_ORANGE` and
  `TXT_BLUE`) and offer the player a way to choose (StarFall does).

## Hardware definitions (hw.inc)

| Symbol | Value | Meaning |
|---|---|---|
| `P1DDR`, `P2DDR` | `$00`, `$01` | port data direction |
| `P1DAT` | `$02` | port 1: keyboard column strobes |
| `P2DAT` | `$03` | port 2 (bit 1: keyboard row 6: SHIFT and others) |
| `TCSR` | `$08` | timer control/status |
| `FRC` | `$09` | free-running counter (16 bits) |
| `OCR` | `$0B` | output compare register (16 bits) |
| `TCSR_EOCI`, `TCSR_OCF` | `$08`, `$40` | enable output-compare interrupt; its flag |
| `VDG`, `KBD` | `$BFFF` | write: VDG mode and speaker; read: keyboard rows |
| `VDG_SND`, `VDG_CSS`, `VDG_AG` | `$80`, `$40`, `$20` | latch bits: speaker, color set, graphics |
| `VDG_GM0`, `VDG_GM1`, `VDG_GM2` | `$10`, `$08`, `$04` | latch bits: graphics mode |
| `VDG_RG6` | `$3C` | AG + GM2 + GM1 + GM0 |
| `VEC_OCF` | `$FFF4` | the output-compare vector (points at the RAM hook) |
| `SCREEN`, `SCREEN_END`, `ROW_BYTES` | `$4000`, `$5800`, 32 | the screen |
| `FRAME_CYCLES` | 14934 | cycles per video frame |
| `DBGPORT` | `$BE00` | the emulator's debug port |
| `MCX_BIOS`, `BIOS_*`, `PB_*` | | the MCX32-SD BIOS: see below |

## Macros (macros.inc)

| Macro | Does | Clobbers |
|---|---|---|
| `DBGA`, `DBGB` | `STAA` / `STAB DBGPORT`, only if `DEBUG` | |
| `METER_ON`, `METER_OFF` | only if `METER`: clear / set the VDG's CSS bit through `vdg_shadow` | A; **enables interrupts** (`SEI` ... `CLI`) |
| `VDG_SET` | write A to the VDG latch through `vdg_shadow`, keeping the speaker bit | A, X; **enables interrupts** |
| `NOTE pitch, frames`, `REST frames` | sound segments (see [Sound](#notes-and-music)) | |
| `DP_CHECK` | after `org PROG_DP` variables: fail if they reach `$F8` | |
| `BSS_CHECK` | after BSS variables: fail if they pass `BSS_END` | |
| `LOW_CHECK` | at the end of the low segment: fail past `LOW_END` | |
| `CODE_CHECK` | at the end of the main segment: fail past `CODE_END` (prints the end address) | |

## The SD card: files and overlays (MCX32-SD BIOS)

`hw.inc` defines the MCX32-SD BIOS interface.  The calls below are the
ones the engine names, as used by StarFall (boss overlays, high score),
Geode Runner (level file, high score) and BUMPER JUMPER (high score).
The BIOS protocol is documented in the VMC10 repository's
`docs/MCX32-SD_protocol.md`.

**Calling.**  `JSR MCX_BIOS` (`$2000`) with A = device (0 = the SD
card), B = function, X = a parameter block.  It returns **carry clear
and B = 0** on success, **carry set and B = an error code** on failure.
StarFall calls it with interrupts on, so the frame tick (and sound)
keep running during a load.

| Function | B | Parameter block |
|---|---|---|
| `BIOS_LOAD` | 22 | `PB_NAME`, `PB_NLEN`, `PB_MODE` = `PB_LOADM` (2: a DECB binary), `PB_BUF` = load offset (0: its own addresses), `PB_CALLBACK` = 0 |
| `BIOS_OPEN` | `$42` | `PB_NAME`, `PB_NLEN`, `PB_MODE` = `PB_IN` ($40) or `PB_OUT` ($80) ORed with the file number |
| `BIOS_READ` | 6 | `PB_MODE` = file number, `PB_BUF` = buffer, `PB_LEN` = bytes (< $8000) |
| `BIOS_WRITE` | 12 | the same, from the buffer |
| `BIOS_CLOSE` | 0 | `PB_MODE` = the file number, with bit 7 set (`PB_OUT`) for a file that was written |

The parameter block is `PB_SIZE` (18) bytes; **clear it all**, then set
the fields: `PB_NAME` (+4, address of the name), `PB_MODE` (+10),
`PB_NLEN` (+11, the name's length), `PB_BUF` (+12), `PB_LEN` (+14),
`PB_CALLBACK` (+16).  The BIOS writes into other bytes of the block.
After a read or write, `PB_LEN` holds the bytes actually transferred and
`PB_BUF` has advanced: set both again before the next call.

* **Names:** the name is not 0-terminated (its length is in `PB_NLEN`).
  For `BIOS_LOAD` the card adds `.BIN` if there is no extension
  ("SFBOSS1" loads `SFBOSS1.BIN`); data files take the name as given,
  extension included ("STARFALL.HI"), and the card adds `.DAT` when
  there is none.
* **File numbers:** 1 or 2 on the SD card.
* **Opening:** do as BASIC does: first `BIOS_CLOSE` the file number with
  `PB_MODE` = the bare number (errors ignored), then `BIOS_OPEN`.
  Opening for output creates the file if it is new.  Whether writing
  fewer bytes than an existing file holds truncates it is not
  documented: write fixed-size records.
* **Reading past the end:** a short read returns carry set with error
  `$30` (48, IE) and `PB_LEN` = the bytes read.
* **Error codes** (decimal): 8 FC, 34 IO, 36 FM, 38 DN, 40 NE, 42 WP,
  44 FN, 46 FS, 48 IE, 50 FD, 52 AO, 54 NO, 56 DS, 58 AE, 60 DF, 62 CR.
  A missing file on open is an error (carry set): treat it as "no
  saved data".
* **Seeking:** `BIOS_SEEK` (8, 'P') sets the file position: 32 bits,
  the high word in `PB_BUF` and the low word in `PB_LEN`, `PB_MODE` =
  the file number.  Geode Runner reads one record of its level file
  this way; `overlay.asm` one overlay of its file.
* **LOADM does no range checks:** a loaded file overwrites whatever is at
  its addresses.

### Example: reading and writing a small file

From StarFall's high score (`STARFALL.HI`: 6 bytes):

```
HI_FILE         equ     1
HI_SIZE         equ     6
                org     BSS
pb              rmb     PB_SIZE
hi_buf          rmb     HI_SIZE

                org     CODE ...
hi_pb:                                  ; clear the block; A = PB_MODE
                ldx     #pb
                ldab    #PB_SIZE
-               clr     0,x
                inx
                decb
                bne     -
                staa    pb+PB_MODE
                ldd     #s_hifile
                std     pb+PB_NAME
                ldaa    #S_HIFILE_LEN
                staa    pb+PB_NLEN
                ldd     #hi_buf
                std     pb+PB_BUF
                ldd     #HI_SIZE
                std     pb+PB_LEN
                rts
hi_bios:                                ; B = function
                clra                    ; the SD card
                ldx     #pb
                jmp     MCX_BIOS

hi_load:        ldaa    #HI_FILE        ; close the handle first (errors ignored)
                jsr     hi_pb
                ldab    #BIOS_CLOSE
                jsr     hi_bios
                ldaa    #PB_IN|HI_FILE
                jsr     hi_pb
                ldab    #BIOS_OPEN
                jsr     hi_bios
                bcs     hl_r            ; no file yet
                ldab    #BIOS_READ
                jsr     hi_bios         ; (a short read: check the data)
                ldaa    #HI_FILE        ; close an input file
                staa    pb+PB_MODE
                ldab    #BIOS_CLOSE
                jsr     hi_bios
                ...                     ; check hi_buf before using it
hl_r:           rts

hi_save:        ...                     ; fill hi_buf
                ldaa    #HI_FILE
                jsr     hi_pb
                ldab    #BIOS_CLOSE
                jsr     hi_bios
                ldaa    #PB_OUT|HI_FILE ; created if new
                jsr     hi_pb
                ldab    #BIOS_OPEN
                jsr     hi_bios
                bcs     hs_r
                ldab    #BIOS_WRITE
                jsr     hi_bios
                ldaa    #PB_OUT|HI_FILE ; close a written file
                staa    pb+PB_MODE
                ldab    #BIOS_CLOSE
                jsr     hi_bios
hs_r:           rts

s_hifile:       fcc     "STARFALL.HI"
S_HIFILE_LEN    equ     *-s_hifile
```

StarFall stores a signature and a checksum in the file and ignores it if
they don't match.

### Example: loading an overlay

An overlay is a separately assembled DECB binary for a fixed address
range the main program leaves free.  StarFall keeps one boss at a time
at `OVL_BASE` (`$A200-$ADFF`): each overlay starts with a header of
descriptor addresses (`fdb hull_dsc, envoy_dsc, 0`), assembled with
`spritec` output and the main program's `spr_art` address (taken from
its listing), and built with `p2decb ... A200 A200-ADFF`.  The main
program uses `spritec -e` constants for the sizes.

```
ovl_load:       ldx     #pb             ; all zero: offset 0, no callback
                ldab    #PB_SIZE
-               clr     0,x
                inx
                decb
                bne     -
                ldd     #ovl_name
                std     pb+PB_NAME
                ldaa    #7
                staa    pb+PB_NLEN
                ldaa    #PB_LOADM
                staa    pb+PB_MODE
                clra                    ; the SD card
                ldab    #BIOS_LOAD
                ldx     #pb
                jsr     MCX_BIOS
                bcs     ovl_err         ; B = the error code
                ldd     OVL_BASE        ; the first descriptor in the header
                ...
ovl_name:       fcc     "SFBOSS1"       ; SFBOSS1.BIN
```

### The overlay module (overlay.asm)

StarFall's overlays above are separate programs, each in its own file.
`overlay.asm` is the general form: the overlays are assembled **with the
game** (sharing all its labels: an overlay calls any resident routine
and uses any variable, no addresses copied from listings), and all of
them go into **one file** of fixed-size records, read on demand into one
RAM area (as on the PDP-11 under RSTS/E: a program bigger than its
memory, its rarely used parts taking turns in one place).

The game defines, before `#include "overlay.asm"`:

| Name | Meaning |
|---|---|
| `OVL_BASE` | the area: any RAM the game doesn't need while an overlay runs (e.g. a buffer it fills afresh afterwards: the area then costs nothing) |
| `OVL_SIZE` | the area's size and each overlay's record in the file (a multiple of 256) |
| `OVL_PHYS` | where the overlays are assembled: an address no program loads (`$C000`: ROM) |
| `OVL_FILE` | the BIOS file number (1 or 2) |
| `s_ovl`, `S_OVL_LEN` | the file's name (e.g. `"AMOS.OVL"`) and its length |

Each overlay sits between `OVL_BEGIN N` and `OVL_END` (`macros.inc`),
after the main segment's `CODE_CHECK`: it's placed at `OVL_PHYS + N *
OVL_SIZE` but assembled to run at `OVL_BASE` (ASL's `phase`);
`OVL_END` fails the build if it's bigger than `OVL_SIZE`.  Its entry is
at `OVL_BASE` (or put a table of jumps there).

**An overlay somewhere else.**  `OVL_BEGIN_AT N, BASE` assembles
overlay N to run at BASE instead of `OVL_BASE`, for `ovl_load_to` below.
`OVL_END` checks each overlay's size from the place it runs.

`p2decb IN.p OUT.bin EXEC -o FILE LO-HI [LIMITS]` writes the bytes from
`LO` to `HI` (the overlays: e.g. `C000-FFFF`) to `FILE` instead of the
`.BIN`; copy it to the card with the program.

* `ovl_load`: A = an overlay: read in unless it's the one there.  Carry
  set if it can't be read (B = the BIOS's error).  The file is opened,
  sought, read and closed each time (the last record may be short: its
  "end of file" error is fine).
* `ovl_load_to`: A = an overlay, X = where, `ovl_len` = its length in
  bytes (set it first): read there, always.  For an overlay assembled
  with `OVL_BEGIN_AT` for that place, or for data: a table lent to an
  overlay and put back as it was.  Carry as `ovl_load`.  The next
  `ovl_load` reads its overlay again (the area's contents are no longer
  known for sure).
* `ovl_drop`: the area is about to be used for something else: the next
  `ovl_load` reads again.
* Rules: an overlay may call anything resident; resident code calls
  only into the overlay loaded; an overlay never loads another over
  itself (return to resident code first).
* A load takes the BIOS's time: for moments that can wait (a game's
  start, its end, a title), not mid-play, until measured on the card.

AMOS keeps its new game's setup (the object placements: 32 plays proven
solvable) in overlay 0, read into the room's cell buffer: the first room
is then drawn whole.

## Debugging and measuring

* **Debug port:** with `DEBUG=1` (the default build), `DBGA` / `DBGB`
  write a register to `$BE00`, which the emulator logs
  (`--debug-port BE00,FILE`, or `make run-NAME DBGLOG=FILE`).  Each log
  line has the frame, beam line, cycle total, the cycles since the last
  write (`dt`) and the value, so bracketing work with two writes
  measures it.  `make DEBUG=0` leaves them out.
* **`make log-NAME`** runs a program headless (`FRAMES=n` frames, default
  10) and prints the log.  It loads `build/NAME.raw` (the main segment
  only) at `$6000`, so it doesn't suit programs with a low segment.
* **`make shot-NAME`** runs headless and saves the screen as
  `build/NAME.ppm`.
* **CPU meter:** build with `METER=1` and bracket the frame's work with
  `METER_ON` / `METER_OFF`: the color set flips while working (the RG6
  border and picture go green, or the other CG6 palette), showing how
  much of each frame is used.  `METER_OFF` always sets CSS to 1, so in a
  CSS=0 CG6 game the idle part shows in the other palette.
* **Tick check:** `DEBUG_TICK=1` logs every tick from the interrupt
  (`bench/tick.asm`: `dt` should be 14934).

## Tools

| Tool | Command line | Does | Used by the Makefile |
|---|---|---|---|
| `spritec` (C) | `spritec [-e] IN.spr > OUT.inc` | compile sprites (see above); `-e`: constants only | yes: `build/%_spr.inc`, `build/%_equ.inc` |
| `p2decb` (C) | `p2decb IN.p OUT.bin EXEC [-o FILE LO-HI] [LO-HI ...]` | ASL object file to a DECB `.BIN`, one segment per contiguous block (at most `$FF00` bytes each); EXEC and the ranges in hex; fails if any byte is outside every range; prints the segments.  `-o FILE LO-HI`: those bytes to FILE instead, raw, at their offset from LO (the overlay file: see [The overlay module](#the-overlay-module-overlayasm)) | yes: every `build/NAME.bin` |
| `mkc10` (C) | `mkc10 IN.raw OUT.c10\|OUT.bin NAME LOAD EXEC` | wrap a raw binary as an MC-10 cassette image (`.C10`, for `CLOADM`; NAME up to 8 characters) or, if OUT ends in `.bin`, a single-load DECB binary | yes: `build/%.c10`, `build/%20k.c10` |
| `ppm2png` (C) | `ppm2png IN.ppm OUT.png` | binary PPM (P6) to an uncompressed PNG, no libraries | no: build it with `cc` (for `make shot-NAME` pictures) |
| `mkfont.py` | `python3 tools/mkfont.py` | regenerate `engine/font.asm` from the glyph art in the script | no |
| `mknotes.py` | `python3 tools/mknotes.py` | regenerate `engine/notes.inc` | no |
| `nameless.py` | `python3 tools/nameless.py FILE.asm > NEW.asm` | replace ASL's nameless labels (`+`, `-`) with named ones (`label_f1`, `label_b1`), assembling to the same code | no |
| `pathsim.py` | `python3 tools/pathsim.py SCRIPT.py` | simulate flight paths with flight.asm's integer maths; SCRIPT.py is run with `run()` available | no |
| `sdopt` (C) | `sdopt < JOB` | choose the bits of a loop or a fade for sine music (a trellis search and a polish, the error weighed as heard); run by `sdmusic.py` | yes: `build/sdopt` |
| `sdmusic.py` | `python3 tools/sdmusic.py SDOPT TUNE.tun LABEL [--report] [--split=BYTES] > OUT.inc` | a tune file to data for `sdmusic.asm` (see [Sine music](#sine-music-sdmusicasm)); `--report`: each note's loop, size and tuning; `--split`: the records in two places (the first BYTES filled best) | yes: `build/%_tun.inc` from `tunes/%.tun` |
| `rg6view.py` | `rg6view.py SCREEN.bin OUT.png [--lut TABLE.json] [--glow G] [--both]` | an RG6 screen (6,144 bytes) as a display would show its artifact colors: crisp (pair colors: like VMC10, and digital adapters such as CoCoVGA and HDMI), or soft (each dot's color from its phase and two dots each side, from a table measured off a picture of `bench/testcard.asm` on a display or a CRT-simulating emulator, plus an approximate glow); `--both` side by side: for judging art in both | no |
| `sprview.py` | `sprview.py NAME.spr build/view_spr.inc > build/view_list.inc`; `sprview.py --defs NAME.spr` | lay out every sprite of a file for `bench/view.asm`; `--defs` prints the cpp flags for the file's mode | yes: `make run-view` |

**pathsim.** `run(script, x0, y0, box_w, box_h, frames, head0=64,
speed0=0, halfx=False, xmax=256)` returns lists `(xs, ys, wraps, events,
side_hits)`.  A script is a list of tuples: `('fly', n, turn)`,
`('head', a)`, `('speed', s)`, `('goto', index)`, `('event', n)`,
`('turnby', n)`, `('wrap', 0/1)` (no `aim`).  It also models one game's
edge handling, which is not engine behavior: at a side edge a path is
mirrored (or wrapped through, with `wrap`), and leaving the bottom
re-enters at the top.

## Demo programs (bench/)

Each `bench/NAME.asm` builds `build/NAME.bin` with `make`.

| Program | Demonstrates | Make targets |
|---|---|---|
| `cg6demo` | CG6 on a blue background: halo sprites with `bg B` bounce under text; SPACE switches the color set | `run-cg6demo` |
| `shooter` | a playable sprite-engine test (mono): halo sprites through the sprite manager, curving aliens, shots, collisions, zap and explosion sounds (`NALIEN=n`) | `run-shooter`, `run-shooterk` (CPU meter) |
| `smdemo` | sprite manager benchmark: `NSPR` halo sprites at mixed fixed-point speeds (`ART=0` mono ball, `ART=1` artifact orb) | `make smdemo`, then `run-sm_m`, `run-sm_a`, `run-sm_mk`, `run-sm_ak` (meter); `log-smdemo` |
| `music` | the sine music player: `tunes/demo.tun` (a melody over a bass line, eight bars) over an artifact-color picture that stays on screen; SPACE plays it again; debug port $01 at the start, $02 at the end ($03: a key stopped it) | `run-music`, `log-music FRAMES=400` |
| `sndtest` | sound engine test: a tone, noise and two effects, logging the idle CPU left each frame | `log-sndtest FRAMES=300` |
| `split` | changing the VDG's mode mid-picture by the timer on machines without the 8K mod: a CG6 band over CG3, CG2, RG1 or text | `run-split4k` (stock 4K + MCX32-SD), `run-split20k` (16K pack, cassette) |
| `sprites` | sprite throughput: OR, XOR, self-erasing, delta and halo kinds (`ART`, `MODE`, `NSPR`, `SLOW`, `TRACE`) | `make variants`, then `run-sp_m0` ... `run-sp_a5` and `run-spk_*` (meter); `log-sprites` |
| `pwm` | pulse-width tones (`SND_PW`): a square, a decay, a swell, widths held in turn, a plucked motif, a high bell | `run-pwm` |
| `testcard` | an RG6 artifact-color test card: 48 labelled swatches of byte patterns (dithers, stripes, checkerboards, alternate lines) for photos on real displays; SPACE switches the color set ([docs/TESTCARD.md](TESTCARD.md)) | `run-testcard` |
| `tick` | the frame tick: inverts a screen byte every tick; with `DEBUG_TICK` logs it | `run-tick`, `log-tick` |
| `view` | a still display of every sprite in a sprite file, named | `run-view VIEW=sprites/NAME.spr` (default `sprites/waves.spr`) |
| `waves` | attack waves on scripted flight paths in artifact color, with bombs (`P_EVENT`), animated explosions, a star field and sounds | `run-waves`, `run-wavesk` (meter) |

## Licence

Public domain, under the [Unlicense](../LICENSE).
