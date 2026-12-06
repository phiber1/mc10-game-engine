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
; Measured (VMC10, the update's own cycles of the 29,868 in two frames,
; average and most): speed 2 (60 lines a second) 4,800 and 8,400; speed
; 3, 5,500 and 11,000; speed 4, 6,100 and 13,300; speed 6, 7,500 and
; 18,600.  The most: the narrow paths, several boundaries on the screen.
; In the game the road goes by at one constant speed (3 or 4).
;
; The car (see "the car"): drawn over the road keeping what it covers,
; taken off before the road scrolls, so the scroll always finds the road
; whole; it crashes over blue (the banks, the water).  With it, speed 4:
; ~8,800 cycles an update, 13,300 at most.
;
; The world: a ring of 256 rows, made ahead of the view as it climbs, one
; byte each: the row's pattern (row n at ring + 255 - n mod 256: the row
; above is the byte before, and the row a line showed before the view
; moved d lines is d bytes on; a screenful is mirrored past the ring's
; end, so that reach never wraps).  The layout
; (gen_row): a season, about a minute at speed 4: a long open road (one
; dashed line down its middle), then a long stretch of narrow paths with
; hazards (paths out, chasms across them all), then the wide road again.
;
; The playfield is 96 pixels (24 bytes) across, the full 192 lines; the 8
; bytes right of it are a status column, never scrolled.  The view moves
; every second frame tick, rd_spd lines at a time (W faster, Z slower: 0
; to 6).  A test build logs each update's cost to the debug port: $FE,
; then the cycles (high byte, low byte).
;
;   make run-road     (W A S Z: the car; 1-6: the road's speed)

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

                org     BSS
cr_x            rmb     1               ; the car: x (pixels), y (its top
cr_y            rmb     1               ; ... scanline)
cr_on           rmb     1               ; ... drawn ($FF), where:
cr_s            rmb     2               ; ... its top-left byte,
cr_sh           rmb     1               ; ... its shift
cr_crash        rmb     1               ; updates of a crash left
cr_safe         rmb     1               ; updates it can't crash (new car)
bss_car         equ     *               ; (car_save, at the end: its size
                                        ; ... comes from road_car.inc)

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
                jsr     car_new
                jsr     frame_init
loop:
                jsr     frame_wait      ; (30 frames a second)
                jsr     frame_wait
                if      DEBUG
                ldd     FRC
                std     rd_t0
                endif
                jsr     car_erase       ; (the car off: the road whole)
                ldd     rd_base         ; the view climbs
                addb    rd_spd
                adca    #0
                std     rd_base
                jsr     gen_ahead
                tst     rd_spd
                beq     lp_f1
                jsr     scroll
lp_f1:          jsr     car_move        ; the car moves, is drawn, and
                jsr     car_draw        ; ... crashes on the water
                jsr     car_crash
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

; keys: 1 to 6 set the road's speed
keys:
                ldaa    #'1'
ky_b1:          staa    rd_p
                jsr     keydn
                beq     ky_hit
                ldaa    rd_p
                inca
                cmpa    #'1'+MAXSPD
                bne     ky_b1
                rts
ky_hit:         ldaa    rd_p
                suba    #'0'
                cmpa    rd_spd
                beq     ky_r
                jmp     set_spd
ky_r:           rts

; keydn: Z set if key A ('0'-'?' or '@'-'_') is down
keydn:          psha
                anda    #7              ; (its column: that strobe low)
                tab
                ldaa    #$FE
kd_b1:          tstb
                beq     kd_f1
                sec
                rola
                decb
                bra     kd_b1
kd_f1:          staa    P1DAT
                pula
                lsra                    ; (its row: that bit: '@'-'_' rows
                lsra                    ; ... 0-3, '0'-'?' rows 4-5)
                lsra
                cmpa    #8
                bcc     kd_f3
                adda    #4+8-6
kd_f3:          suba    #8
                tab
                ldaa    #1
kd_b2:          tstb
                beq     kd_f2
                asla
                decb
                bra     kd_b2
kd_f2:          anda    KBD
                ldab    #$FF
                stab    P1DAT
                tsta
                rts

; ---------------------------------------------------------------- the car
; It moves relative to the road (W A S Z, diagonals with two): left and
; right within the playfield, from the bottom up to CAR_TOP.  Drawn over
; the road (car_d<shift>: what it covers kept in car_save), taken off
; before the road scrolls (car_e<shift>), so the scroll always finds the
; road whole.  Over blue (the banks, the water), it crashes: a second
; gone, then a new car at the bottom, safe for a second.
CAR_TOP         equ     64              ; the highest it goes (its top line)
CAR_DX          equ     2               ; pixels an update across,
CAR_DY          equ     3               ; ... scanlines up and down
CAR_XMAX        equ     PF_BYTES*4-CAR_W

car_new:        ldaa    #(PF_BYTES*4-CAR_W)/2   ; (the middle, at the bottom)
                anda    #$FE
                staa    cr_x
                ldaa    #LINES-CAR_H-4
                staa    cr_y
                clr     cr_on
                clr     cr_crash
                ldaa    #30
                staa    cr_safe
                rts

car_move:       tst     cr_crash        ; (crashed: none)
                bne     cm_r
                jsr     kbd_read
                ldab    joy
                ldaa    cr_x
                bitb    #J_LEFT
                beq     cm_f1
                suba    #CAR_DX
                bcc     cm_f1
                clra
cm_f1:          bitb    #J_RIGHT
                beq     cm_f2
                adda    #CAR_DX
                cmpa    #CAR_XMAX
                bls     cm_f2
                ldaa    #CAR_XMAX
cm_f2:          staa    cr_x
                ldaa    cr_y
                bitb    #J_UP
                beq     cm_f3
                suba    #CAR_DY
                cmpa    #CAR_TOP
                bcc     cm_f3
                ldaa    #CAR_TOP
cm_f3:          bitb    #J_DOWN
                beq     cm_f4
                adda    #CAR_DY
                cmpa    #LINES-CAR_H
                bls     cm_f4
                ldaa    #LINES-CAR_H
cm_f4:          staa    cr_y
cm_r:           rts

; car_draw: the car at cr_x, cr_y (unless crashed)
car_draw:       tst     cr_crash
                bne     cd_r
                ldaa    cr_y            ; (its top-left byte, its shift)
                ldab    #ROW_BYTES
                mul
                addd    #SCREEN
                std     cr_s
                ldab    cr_x
                lsrb
                lsrb
                clra
                addd    cr_s
                std     cr_s
                ldab    cr_x
                andb    #3
                stab    cr_sh
                ldx     #car_dt
                jsr     car_call
                ldaa    #$FF
                staa    cr_on
cd_r:           rts

; car_erase: the car off, if it's on
car_erase:      tst     cr_on
                beq     ce_r
                clr     cr_on
                ldab    cr_sh
                ldx     #car_et
                jmp     car_call
ce_r:           rts

; car_call: routine table X, shift cr_sh: call it with X = cr_s
car_call:       ldab    cr_sh
                aslb
                abx
                ldx     0,x
                stx     cc_j+1
                ldx     cr_s
cc_j:           jmp     cc_j            ; (patched)

; car_crash: blue under the car's body: a crash (the car gone a second,
; CRASH shown); the crash over, a new car
car_crash:      tst     cr_crash
                beq     cr_f1
                dec     cr_crash
                bne     cr_r
                jsr     car_new         ; (over: a new car, the word gone)
                ldx     #TXT_AT(40,PF_BYTES+1)
                ldd     #s_clear
                jmp     txt_str
cr_f1:          tst     cr_on
                beq     cr_r
                tst     cr_safe         ; (a new car: safe a while)
                beq     cr_f2
                dec     cr_safe
                rts
cr_f2:          ldx     #car_tt         ; the test (compiled: ~9 cycles a
                jsr     car_call        ; ... byte)
                bne     cr_hit
                rts
cr_hit:         jsr     car_erase       ; (crashed: the car off)
                ldaa    #30
                staa    cr_crash
                ldaa    #COLOR_BYTE(CG_RED)
                staa    txt_col
                ldx     #TXT_AT(40,PF_BYTES+1)
                ldd     #s_crash
                jmp     txt_str
cr_r:           rts

s_crash:        fcc     "CRASH"
                fcb     0
s_clear:        fcc     "     "
                fcb     0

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
; by where we are in the season (rd_phase).  About a minute at speed 4
; (120 lines a second: ~7,100 rows):
;   0      the open road: one long expanse, 3584-4607 rows
;   1 .. 2 x NARROW
;          the narrow paths: odd phases stretches of 96-223 rows, each
;          followed by a hazard (14 rows): a broken stretch, some paths
;          out; every fourth a chasm across them all (12 rows)
;   then   the wide road to the season's end, 320 rows
NARROW          equ     16              ; the narrow paths' stretches
next_section:
                ldaa    rd_phase
                cmpa    #2*NARROW+1
                bls     ns_f0
                clr     rd_phase        ; (the next season)
                clra
ns_f0:          inc     rd_phase
                cmpa    #2*NARROW+1
                beq     ns_end
                tsta
                bne     ns_narrow
                jsr     rnd             ; the open road: 14 x 256 + 0-1023
                anda    #3
                adda    #14
                staa    rd_left
                stab    rd_left+1
                ldaa    #P_WIDE
                staa    rd_sec
                rts
ns_narrow:      bita    #1              ; the paths: a stretch, or after one
                bne     ns_paths        ; ... a hazard
                bita    #6              ; (every fourth hazard: the chasm)
                bne     ns_brk
                ldaa    #P_CHASM
                ldab    #12
                bra     ns_set
ns_brk:         jsr     rnd             ; (which paths are out: one of the
                andb    #3              ; ... broken patterns)
                addb    #P_BROKEN
                tba
                ldab    #14
                bra     ns_set
ns_paths:       jsr     rnd             ; (96-223 rows)
                andb    #127
                addb    #96
                ldaa    #P_PATHS
                bra     ns_set
ns_end:         ldaa    #P_WIDE         ; (320 rows: 1 x 256 + 64)
                staa    rd_sec
                ldd     #320
                std     rd_left
                rts
ns_set:         staa    rd_sec          ; (A: the pattern, B: the length)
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
; another dash state than the rows they replaced: those on the screen get
; their dash bytes or plain road.  One pattern's dash columns serve them
; all: sections are longer than d, so at most one section starts among
; them, and the lines past it are drawn whole by the sections pass after
; this.  So the columns are patched into two stores, and each line is
; those stores and a step down the screen (~22 cycles).
dashes:
                ldd     rd_base         ; the lowest b whose rows reach the
                subb    rd_spd          ; ... screen: base - d + 1, rounded
                sbca    #0              ; ... up
                addd    #DASH_LEN
                andb    #~(DASH_LEN-1)&$FF
                std     rd_b
ds_b1:          ldd     rd_b            ; the first row on the screen: b, or
                subd    rd_base         ; ... the bottom row
                bcc     ds_f0
                ldd     rd_base
                bra     ds_f1
ds_f0:          subd    #LINES          ; (past the screen's top: done)
                bcc     ds_r
                ldd     rd_b
ds_f1:          std     rd_r            ; (rd_r: the first row)
                ldd     rd_b            ; the last: b + d - 1, or the top row
                addb    rd_spd
                adca    #0
                subd    #1
                std     rd_t
                ldd     rd_base
                addd    #LINES-1
                subd    rd_t
                bcc     ds_f2           ; (top row - last >= 0: on it)
                ldd     rd_base
                addd    #LINES-1
                std     rd_t
ds_f2:          ldd     rd_t            ; rows first .. last: how many
                subd    rd_r
                bcs     ds_nb           ; (none)
                incb
                stab    rd_n
                ldd     rd_base         ; the last row's line (the topmost):
                addd    #LINES-1        ; ... base + 191 - last
                subd    rd_t
                jsr     line_at
                ldd     rd_r            ; the first row's pattern: its dash
                jsr     ring_at         ; ... columns ($FF: none)
                ldab    0,x
                aslb
                ldx     #pat_dash
                abx
                ldd     0,x
                cmpa    #$FF
                beq     ds_nb
                staa    ds_c1           ; (patched into the stores)
                stab    ds_c2
                ldaa    #G              ; b's dash state: the byte to store
                ldab    rd_b+1
                andb    #DASH_LEN
                beq     ds_f3
                ldaa    #DASH
ds_f3:          ldx     rd_s
ds_b2:
ds_c1           equ     *+1
                staa    0,x             ; (the columns: patched)
ds_c2           equ     *+1
                staa    0,x
                ldab    #ROW_BYTES      ; (the line below)
                abx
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
P_WIDE          equ     0               ; the wide road between the banks
P_CHASM         equ     1               ; water all across
P_PATHS         equ     2               ; three narrow paths over the water
P_BROKEN        equ     3               ; the paths, some out: 3-6
pat_all:
                fcb     B,B,B,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,B,B,B,B
                fcb     B,B,B,B,B,B,B,B,B,B,B,B,B,B,B,B,B,B,B,B,B,B,B,B
                fcb     B,B,G,G,G,G,B,B,B,G,G,G,G,G,B,B,B,G,G,G,G,B,B,B
                fcb     B,B,B,B,B,B,B,B,B,G,G,G,G,G,B,B,B,G,G,G,G,B,B,B
                fcb     B,B,G,G,G,G,B,B,B,B,B,B,B,B,B,B,B,G,G,G,G,B,B,B
                fcb     B,B,G,G,G,G,B,B,B,G,G,G,G,G,B,B,B,B,B,B,B,B,B,B
                fcb     B,B,B,B,B,B,B,B,B,G,G,G,G,G,B,B,B,B,B,B,B,B,B,B
pat_dash:
                fcb     11,11                   ; the wide road: one dashed
                fcb     $FF,$FF                 ; ... line down its middle
                                                ; ... (both columns the
                                                ; ... same); the rest none
                fcb     $FF,$FF
                fcb     $FF,$FF
                fcb     $FF,$FF
                fcb     $FF,$FF
                fcb     $FF,$FF

#include "gfx.asm"
#include "frame.asm"
#include "input.asm"
#include "text.asm"
#include "road_car.inc"

                org     bss_car
car_save        rmb     CAR_SAVE        ; what the car covers
                if      * > STACK_TOP-$100
                error   "the variables run into the stack"
                endif
