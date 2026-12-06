; road.asm: a road scrolling down the screen in CG6 at 30 frames a second,
; redrawing only the lines that change.
;
; The MC-10's VDG always shows the screen from $4000: no scroll register,
; no second page to flip to, and moving a whole 6K screen takes about
; 30,000 cycles, two frames.  But in this kind of game the road's edges
; are straight, up the screen: a wide road for a long stretch, then
; narrow paths over the water, a chasm to jump, a path whose bridge is
; out.  So the road is made of SECTIONS, each a run of rows that all look
; alike: one 24-byte line pattern (pat_*), and lane dashes on it (16 rows
; on, 16 off).  Moved down d lines, a line shows a different row but
; looks just the same unless a boundary passed it: a section's start (the
; line gets the new pattern: copied, 24 bytes) or a dash's end (its dash
; bytes stored or cleared).  So an update touches only the d lines past
; each boundary on the screen.  The sections' first rows are queued as
; they're made (bq), so finding them costs nothing; the dashes' ends are
; at every DASH_LEN rows.
;
; Measured (VMC10, the update's own cycles of the 29,868 in two frames):
; speed 2 (60 lines a second), ~8,500 (9,800 at most); speed 6, ~18,400
; (25,500 at most: each dash end moves 6 lines).  In the game the road
; goes by at one constant speed, so its cost is known ahead.
;
; The world: a ring of 256 rows, made ahead of the view as it climbs, one
; byte each: the row's pattern (row n at ring + 255 - n mod 256: the row
; above is the byte before, and the row a line showed before the view
; moved d lines is d bytes on; a screenful is mirrored past the ring's
; end, so that reach never wraps).  The layout
; (gen_row): a season: a long wide road with now and then a chasm across
; it, then the narrow paths, some broken, then the wide road again.
;
; The playfield is 96 pixels (24 bytes) across, the full 192 lines; the 8
; bytes right of it are a status column, never scrolled.  The view moves
; every second frame tick, rd_spd lines at a time (W faster, Z slower: 0
; to 6).  A test build logs each update's cost to the debug port: $FE,
; then the cycles (high byte, low byte).
;
;   make run-road

#define GFX_MODE GFX_CG6
#define GFX_BG CG_BLUE
#include "layout.inc"

PF_BYTES        equ     24              ; the playfield: 96 pixels across
LINES           equ     192
MAXSPD          equ     6
DASH_LEN        equ     16              ; the dashes' length (a power of 2)
B               equ     $AA             ; four pixels of each: blue,
G               equ     $00             ; ... green,
DASH            equ     $14             ; ... a dash (green, yellow, yellow,
                                        ; ... green)

BQ_LEN          equ     16              ; boundaries queued (sections are
                                        ; ... 12 rows or more: 16 cover the
                                        ; ... screen)
                org     LOW             ; (no data: filled at start)
bq              rmb     BQ_LEN*2        ; sections' first rows (a ring)
ring            rmb     256             ; each row's pattern
ring_end        rmb     LINES+MAXSPD    ; (the first screenful mirrored)

                org     PROG_DP         ; (the direct page: faster)
rd_base         rmb     2               ; the row at the screen's bottom
rd_gen          rmb     2               ; the last row made
rd_spd          rmb     1               ; lines a move
rd_key          rmb     1               ; joy last time (for presses)
rd_n            rmb     1               ; lines left to scan
rd_s            rmb     2               ; a line's screen address
rd_x            rmb     2               ; its row's byte in the ring
rd_t            rmb     2
rd_p            rmb     1               ; a pattern
rd_r            rmb     2               ; a line's row
rd_b            rmb     2               ; dashes: a dash row
rd_q            rmb     1               ; scroll: a queue entry
rd_y            rmb     1               ; dashes: a line
rd_v            rmb     1               ; ... the byte (a dash or road)
rd_bq           rmb     1               ; the boundary queue's next entry
rd_sec          rmb     1               ; gen_row: the section's pattern,
rd_left         rmb     2               ; ... its rows left,
rd_phase        rmb     1               ; ... where in the season
rd_seed         rmb     2               ; rnd's shift register
rd_sp           rmb     2               ; draw_line: the stack, kept
rd_t0           rmb     2               ; the update's start (FRC)
                DP_CHECK

                org     CODE
start:
                sei
                lds     #STACK_TOP
                jsr     gfx_init        ; CG6, all blue
                jsr     status_init
                ldd     #0
                std     rd_base
                ldd     #-1
                std     rd_gen
                ldd     #$ACE1          ; (the layout's random numbers)
                std     rd_seed
                clr     rd_phase
                clr     rd_left
                clr     rd_left+1
                clr     rd_key
                clr     rd_bq
                ldx     #bq             ; (the queue: rows far below)
                ldd     #$C000
bq_b0:          std     0,x
                inx
                inx
                cpx     #bq+BQ_LEN*2
                bne     bq_b0
                ldaa    #2
                jsr     set_spd
                jsr     gen_ahead       ; the first screenful of road
                jsr     draw_all
                jsr     frame_init
loop:
                jsr     frame_wait      ; (30 frames a second)
                jsr     frame_wait
                if      DEBUG
                ldd     FRC
                std     rd_t0
                endif
                ldd     rd_base         ; the view climbs
                addb    rd_spd
                adca    #0
                std     rd_base
                jsr     gen_ahead
                tst     rd_spd
                beq     lp_f1
                jsr     scroll
lp_f1:
                if      DEBUG
                ldd     FRC             ; (its cost, to the debug log)
                subd    rd_t0
                std     rd_t
                ldaa    #$FE
                DBGA
                ldaa    rd_t
                DBGA
                ldaa    rd_t+1
                DBGA
                endif
                jsr     keys
                bra     loop

; keys: W faster, Z slower (on the press)
keys:
                jsr     kbd_read
                ldaa    joy
                tab
                eora    rd_key
                stab    rd_key
                anda    rd_key          ; (just pressed)
                bita    #J_UP
                beq     ky_f1
                ldab    rd_spd
                cmpb    #MAXSPD
                bcc     ky_r
                incb
                tba
                bra     set_spd
ky_f1:          bita    #J_DOWN
                beq     ky_r
                ldaa    rd_spd
                beq     ky_r
                deca
                bra     set_spd
ky_r:           rts

; set_spd: the speed A (lines a move): the scan's reach patched, the speed
; shown
set_spd:
                staa    rd_spd
                ldaa    #COLOR_BYTE(CG_YELLOW)
                staa    txt_col
                ldaa    rd_spd
                adda    #'0'
                ldx     #TXT_AT(16,PF_BYTES+3)
                jmp     txt_char

; ring_at: X = row D's byte in the ring
ring_at:
                comb                    ; (255 - n mod 256)
                clra
                addd    #ring
                std     rd_t
                ldx     rd_t
                rts

; gen_ahead: make rows up to rd_base + LINES - 1 (the screen's top)
gen_ahead:
ga_b1:          ldd     rd_base
                addd    #LINES-1
                subd    rd_gen
                beq     ga_r
                bmi     ga_r
                ldd     rd_gen
                addd    #1
                std     rd_gen
                jsr     gen_row
                bra     ga_b1
ga_r:           rts

; gen_row: row rd_gen's pattern.  A season: the wide road (with a chasm
; across it now and then), the narrow paths (some broken), the wide road
; again; then the next season.
gen_row:
                ldd     rd_left         ; the section's rows used up?
                bne     gr_on
                jsr     next_section
                ldab    rd_bq           ; (its first row: a boundary, queued)
                ldx     #bq
                abx
                ldd     rd_gen
                std     0,x
                ldab    rd_bq
                addb    #2
                andb    #BQ_LEN*2-1
                stab    rd_bq
gr_on:          ldd     rd_left
                subd    #1
                std     rd_left
                ldd     rd_gen          ; into the ring
                jsr     ring_at
                ldaa    rd_sec
                staa    0,x
                ldd     rd_gen          ; (and its mirror past the end: the
                comb                    ; ... first screenful)
                cmpb    #LINES+MAXSPD
                bcc     gr_r
                ldab    #255            ; (X + 256)
                abx
                inx
                ldaa    rd_sec
                staa    0,x
gr_r:           rts

; next_section: the next section's pattern and length (rd_sec, rd_left),
; by where we are in the season (rd_phase):
;   0-7    the wide road: 7 stretches of 64-127 rows, a chasm (12 rows)
;          after each odd one
;   8-15   the narrow paths: 8 stretches of 48-111 rows, a broken one (14
;          rows) between them
;   16     the wide road to the season's end, 160 rows
next_section:
                ldaa    rd_phase
                cmpa    #16
                bls     ns_f0
                clr     rd_phase        ; (the next season)
                clra
ns_f0:          inc     rd_phase
                cmpa    #16
                beq     ns_end
                cmpa    #8
                bcc     ns_narrow
                anda    #1              ; the wide road: a stretch, or a chasm
                beq     ns_wide         ; ... after an odd one
                ldaa    #P_CHASM
                ldab    #12
                bra     ns_set
ns_wide:        jsr     rnd
                andb    #63
                addb    #64
                ldaa    #P_WIDE
                bra     ns_set
ns_narrow:      anda    #1              ; the paths: a stretch, or a broken
                beq     ns_paths        ; ... one
                jsr     rnd             ; (which paths are out: one of the
                andb    #3              ; ... broken patterns)
                addb    #P_BROKEN
                tba
                ldab    #14
                bra     ns_set
ns_paths:       jsr     rnd
                andb    #63
                addb    #48
                ldaa    #P_PATHS
                bra     ns_set
ns_end:         ldaa    #P_WIDE
                ldab    #160
ns_set:         staa    rd_sec
                clra
                std     rd_left
                rts

; rnd: the next pseudo-random number in D (a 16-bit shift register)
rnd:
                ldd     rd_seed
                lsrd
                bcc     rn_f1
                eora    #$B4
rn_f1:          std     rd_seed
                rts

; scroll: the lines that changed.  First the dashes' ends, then the
; sections' starts (a line drawn anew has its dashes as its row has them,
; so a section's start overrides a dash's end on the same line).
scroll:
                jsr     dashes
; sections: a section's first row b: rows b to b + d - 1 now show its
; pattern where they showed the last section's: those lines drawn anew
; (unless the two patterns are alike).  The work: the boundaries on the
; screen, d lines each.
                clr     rd_q            ; each queued boundary
sc_b1:          ldab    rd_q
                ldx     #bq
                abx
                ldd     0,x             ; (on the screen: b - base <= 191,
                std     rd_r            ; ... and its rows reach it: b - base
                subd    rd_base         ; ... + d > 0)
                std     rd_t
                subd    #LINES
                bge     sc_nq           ; (above it)
                ldd     rd_t            ; (b - base >= 0: on it; below it,
                bpl     sc_on           ; ... its rows reach it if b - base
                ldab    rd_spd          ; ... + d > 0)
                clra
                addd    rd_t
                ble     sc_nq
sc_on:
                ldaa    rd_spd
                staa    rd_n
sc_b2:          ldd     rd_r            ; (row r on the screen?)
                subd    rd_base
                bcs     sc_nx
                subd    #LINES
                bcc     sc_nq           ; (above it: the rest are too)
                ldd     rd_r            ; its pattern, and the one its line
                jsr     ring_at         ; ... showed (d bytes on)
                ldaa    0,x
                staa    rd_p
                ldab    rd_spd
                abx
                cmpa    0,x
                beq     sc_nx
                ldd     rd_base         ; (a new pattern: the line whole)
                addd    #LINES-1
                subd    rd_r
                jsr     line_at
                jsr     draw_line
sc_nx:          ldd     rd_r
                addd    #1
                std     rd_r
                dec     rd_n
                bne     sc_b2
sc_nq:          ldab    rd_q
                addb    #2
                stab    rd_q
                cmpb    #BQ_LEN*2
                bne     sc_b1
                rts

; dashes: where a dash turned on or off within the move.  Dashes turn on
; or off at rows that are multiples of DASH_LEN; for each such row b,
; rows b to b + d - 1 (all with b's dash state: d < DASH_LEN) now show
; another dash state than the rows they replaced: those on the screen,
; one line above another, get their dash bytes or plain road.  (b may be
; just below the screen, its rows still on it.)
dashes:
                ldd     rd_base         ; the lowest b whose rows reach the
                subb    rd_spd          ; ... screen: base - d + 1, rounded
                sbca    #0              ; ... up
                addd    #DASH_LEN
                andb    #~(DASH_LEN-1)&$FF
                std     rd_b
ds_b1:          ldd     rd_b            ; (past the screen's top: done)
                subd    rd_base
                bcc     ds_f0
                ldd     #0              ; (b below the screen: rows from the
ds_f0:          subd    #LINES          ; ... bottom one)
                bcc     ds_r
                ldaa    #G              ; b's dash state: the byte to store
                ldab    rd_b+1
                andb    #DASH_LEN
                beq     ds_f1
                ldaa    #DASH
ds_f1:          staa    rd_v
                ldd     rd_b            ; the rows: from b, or the screen's
                std     rd_r            ; ... bottom row if b is below it,
                ldab    rd_spd          ; ... to b + d - 1
                stab    rd_n
ds_b0:          ldd     rd_r
                subd    rd_base
                bcc     ds_f2
                ldd     rd_r            ; (below: the next row)
                addd    #1
                std     rd_r
                dec     rd_n
                bne     ds_b0
                bra     ds_nb
ds_f2:          ldd     rd_base         ; the first row's line: base + 191
                addd    #LINES-1        ; ... - r
                subd    rd_r
                stab    rd_y
                jsr     line_at
                ldd     rd_r
                jsr     ring_at         ; (X: its pattern in the ring)
ds_b2:          ldab    0,x             ; each row: its pattern's dash
                aslb                    ; ... columns ($FF: none)
                stx     rd_x
                ldx     #pat_dash
                abx
                ldd     0,x
                std     rd_t
                ldaa    rd_v
                ldab    rd_t
                cmpb    #$FF
                beq     ds_nx
                ldx     rd_s
                abx
                staa    0,x
                ldab    rd_t+1
                cmpb    #$FF
                beq     ds_nx
                ldx     rd_s
                abx
                staa    0,x
ds_nx:          ldx     rd_x
                tst     rd_y            ; (the screen's top line: done)
                beq     ds_nb
                dec     rd_y            ; the row above, the line above
                dex
                ldd     rd_s
                subd    #ROW_BYTES
                std     rd_s
                dec     rd_n
                bne     ds_b2
ds_nb:          ldd     rd_b            ; the next dash row up
                addd    #DASH_LEN
                std     rd_b
                jmp     ds_b1
ds_r:           rts

; row_line: line B: rd_s its screen address, rd_r its row (base + 191 - B)
row_line:
                pshb
                jsr     line_at
                pulb
                stab    rd_t+1
                clr     rd_t
                ldd     rd_base
                addd    #LINES-1
                subd    rd_t
                std     rd_r
                rts

; line_at: rd_s = line B's screen address
line_at:
                ldaa    #ROW_BYTES
                mul
                addd    #SCREEN
                std     rd_s
                rts

; draw_line: the line at rd_s drawn whole: pattern rd_p's 24 bytes, its
; dashes if its row (rd_r) has them on.  The
; bytes are pulled with the stack (interrupts held for its ~170 cycles).
draw_line:
                ldab    rd_p
                ldaa    #PF_BYTES
                mul
                addd    #pat_all-1      ; (the stack pulls from SP + 1)
                sei
                sts     rd_sp
                std     rd_t
                lds     rd_t
                ldx     rd_s
                pula
                pulb
                std     0,x
i               set     2
                rept    PF_BYTES/2-1
                pula
                pulb
                std     i,x
i               set     i+2
                endm
                lds     rd_sp
                cli
; put_dash: the dash bytes on the line at rd_s for pattern rd_p: dashes
; if its row (rd_r) has them on (the second DASH_LEN of every 2 x
; DASH_LEN rows), else plain road
put_dash:
                ldab    rd_r+1
                andb    #DASH_LEN
                beq     pd_off
                ldaa    #DASH
                bra     pd_put
pd_off:         ldaa    #G
pd_put:         ldab    rd_p            ; its dash columns ($FF: the end)
                aslb
                ldx     #pat_dash
                abx
                ldab    0,x
                cmpb    #$FF
                beq     pd_r
                stx     rd_t
                ldx     rd_s
                abx
                staa    0,x
                ldx     rd_t
                ldab    1,x
                cmpb    #$FF
                beq     pd_r
                ldx     rd_s
                abx
                staa    0,x
pd_r:           rts

; draw_all: every line drawn whole
draw_all:
                ldd     rd_base
                addd    #LINES-1
                jsr     ring_at
                clr     rd_n
da_b1:          ldaa    0,x
                staa    rd_p
                stx     rd_x
                ldab    rd_n
                jsr     row_line
                jsr     draw_line
                ldx     rd_x
                inx
                inc     rd_n
                ldaa    rd_n
                cmpa    #LINES
                bne     da_b1
                rts

; status_init: the status column (bytes 24-31): a yellow rule down its
; left, the speed's label
status_init:
                ldx     #SCREEN+PF_BYTES
                ldab    #LINES
si_b1:          ldaa    #$6A            ; (yellow, blue, blue, blue)
                staa    0,x
                pshb
                ldab    #ROW_BYTES
                abx
                pulb
                decb
                bne     si_b1
                ldaa    #COLOR_BYTE(CG_YELLOW)
                staa    txt_col
                ldx     #TXT_AT(8,PF_BYTES+2)
                ldd     #s_spd
                jmp     txt_str

s_spd:          fcc     "SPD"
                fcb     0

; the line patterns (24 bytes each) and their dash columns (two bytes:
; $FF none)
P_WIDE          equ     0               ; three lanes between the banks
P_CHASM         equ     1               ; water all across
P_PATHS         equ     2               ; three narrow paths over the water
P_BROKEN        equ     3               ; the paths, some out: 3-6
pat_all:
                fcb     B,B,B,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,B,B,B
                fcb     B,B,B,B,B,B,B,B,B,B,B,B,B,B,B,B,B,B,B,B,B,B,B,B
                fcb     B,B,G,G,G,G,B,B,B,G,G,G,G,G,B,B,B,G,G,G,G,B,B,B
                fcb     B,B,B,B,B,B,B,B,B,G,G,G,G,G,B,B,B,G,G,G,G,B,B,B
                fcb     B,B,G,G,G,G,B,B,B,B,B,B,B,B,B,B,B,G,G,G,G,B,B,B
                fcb     B,B,G,G,G,G,B,B,B,G,G,G,G,G,B,B,B,B,B,B,B,B,B,B
                fcb     B,B,B,B,B,B,B,B,B,G,G,G,G,G,B,B,B,B,B,B,B,B,B,B
pat_dash:
                fcb     9,15                    ; the wide road: two lanes'
                fcb     $FF,$FF                 ; ... dashes; the rest none
                fcb     $FF,$FF
                fcb     $FF,$FF
                fcb     $FF,$FF
                fcb     $FF,$FF
                fcb     $FF,$FF

#include "gfx.asm"
#include "frame.asm"
#include "input.asm"
#include "text.asm"
