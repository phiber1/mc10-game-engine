# The RG6 artifact-color test card

`bench/testcard.asm` (`build/testcard.bin`) shows 48 swatches of byte
patterns in the MC6847's RG6 mode (256x192, artifact color).  Its
purpose: to learn, from photographs on real displays, how each display
shows dithering and fine patterns, so games can use them with
confidence.

The MC-10 and the TRS-80 Color Computer share the VDG, so the same
patterns behave the same way on both.

## Why

In RG6 the VDG puts out 256 dots a line.  On an NTSC TV or composite
monitor the color comes from how the TV decodes those dots: pairs give
the four familiar artifact colors (black, blue, orange, white), and
patterns finer or coarser than a pair give other shades, grays and
tints; neighboring dots blend.  Digital adapters (CoCoVGA, HDMI
cartridges) read the dots and turn them into colors by their own rules,
usually sharper, perhaps differently.  The photos tell us which
patterns hold up where.

## Running it

Copy `testcard.bin` to the SD card, then `LOADM"TESTCARD"` and `EXEC`
(it also runs from a stock ROM, loaded by other means).  It needs the
8K RAM mod or more (it loads at $6000).

* **SPACE** switches the VDG's color set (the title shows `CSS 1` or
  `CSS 0`).  Please photograph both.
* On an MC-10 or CoCo the artifact colors can come up swapped (blue for
  orange) from one power-on to the next.  If the `55` swatch (top row)
  is orange rather than blue, note it.

## The swatches

Each swatch is labelled with its bytes in hex: `AA` means every line is
the byte AA; `1144` means the even lines are 11 and the odd lines 44.
A byte holds 8 dots (4 pairs); in the familiar 4-color reading, a pair 00
is black, 01 blue, 10 orange, 11 white.

| Row | Swatches | What it tests |
|---|---|---|
| 1 | `00 55 AA FF 1B E4 F0 0F` | solids; a byte holding all four colors, both ways; wide stripes (4 dots on, 4 off) |
| 2 | `11 44 22 88 33 CC 66 99` | two colors alternating along a line, both phases |
| 3 | `77 DD BB EE 3C C3 1E E1` | the same with white; 2-dot stripes; mixed |
| 4 | `1144 2288 33CC 6699 77DD BBEE F00F 3CC3` | checkerboards (the lines alternate) |
| 5 | `0055 00AA 00FF 55AA 55FF AAFF 8844 1122` | lines alternating between two solids; diagonals |
| 6 | `01 02 03 56 57 AB FD FE` | one pair in four different (25% mixes) |

## What to send back

* The display: TV, composite monitor, CoCoVGA, HDMI cartridge (and its
  model and settings, e.g. an artifact-color option).
* A photo of the whole card in each color set, square on, in focus,
  without flash; and if you can, close-ups of rows 2 to 5.
* A few words on what each swatch looks like to the eye at a normal
  distance: a solid color (which?), a visible pattern, a gray, shimmer
  or crawl.
