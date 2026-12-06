; road.asm: a road scrolling down the screen in CG6, redrawing only the
; bytes that change.
;
; The MC-10's VDG always shows the screen from $4000: no scroll register,
; no second page to flip to, and moving a whole 6K screen takes about
; 30,000 cycles, two frames.  But a road is mostly flat color: a green
; road on blue water.  Moved down a scanline, almost every byte of it is
; what it was; only the bytes at its edges (where it bends), its lane
; dashes and the ends of a water drop-out change.
;
; The world: a ring of 256 road rows, made ahead of the view as it climbs:
; long straights joined by diagonals where the edges move a pixel a row
; to a new place and width (rnd), a dashed center line (DASH_LEN rows on,
; as many off), and now and then a drop-out on a straight, a stretch
; where the water crosses the road.  Each row is kept as an 8-byte record
; of the bytes that draw it:
;   +0 its left edge's byte (0-23), +1 that byte (blue, then green),
;   +2 its right edge's byte, +3 that byte (green, then blue),
;   +4 its dash's byte (DASH_NONE: none; DASH_WATER: a water row),
;   +6 its signature: its look in 16 bits (see signature)
; The records run backward through the ring (row n at RING + 8 x (255 -
; n mod 256)), so the line below on the screen (the row below) is the
; next record on, and the row a line showed before the view moved d lines
; is 8 x d bytes further on: the same index register reaches both, the
; offset patched in (the PATCH sites) when the speed changes.  (The
; ring's first screenful of records is mirrored past its end, so the
; scroll never wraps.)  A line whose signature matches its old row's
; costs ~28 cycles; one that differs writes only what changed: an edge
; byte each side (two when an edge crosses into the next byte), the
; dash's byte, or the whole line where the water comes or goes.
;
; Measured (VMC10, speed 2): about 24,000 cycles an update, of the 29,868
; in two frames: the straights cost little, but every line of a diagonal
; and each dash end changes, ~150-200 cycles each.  EDGE_Q (1, 2 or 4)
; sets the edges' step in pixels.
;
; The playfield is 96 pixels (24 bytes) across, the full 192 lines; the 8
; bytes right of it are a status column, never scrolled.  30 frames a
; second: the view moves every second frame tick, rd_spd lines at a time
; (W faster, Z slower: 0 to 6).  A test build logs each update's cost to
; the debug port: $FE, then the cycles (high byte, low byte).
;
;   make run-road

#define GFX_MODE GFX_CG6
#define GFX_BG CG_BLUE
#include "layout.inc"

PF_BYTES        equ     24              ; the playfield: 96 pixels across
LINES           equ     192
REC             equ     8               ; a row's record
RING_RECS       equ     256
MAXSPD          equ     6
#ifndef EDGE_Q
#define EDGE_Q 1                        /* the edges' step: 1, 2 or 4 pixels */
#endif
DASH_LEN        equ     16              ; the dashes' length (a power of 2)
DASH_NONE       equ     $FF             ; a record's dash byte: none,
DASH_WATER      equ     $FE             ; ... a water row
WATER_EVERY     equ     192             ; a drop-out every so many rows,
WATER_ROWS      equ     10              ; ... so many rows long
PATCH           macro   lab,fld         ; a patch site (set_spd): the old
                                        ; ... row's field fld
lab             equ     *+1
                endm
BLUE            equ     $AA             ; four pixels of each
GREEN           equ     $00
DASH            equ     $14             ; green, yellow, yellow, green

                org     LOW             ; (no data: filled at start)
ring            rmb     RING_RECS*REC
ring_end        rmb     (LINES+MAXSPD)*REC      ; (the first records
                                        ; ... mirrored: a screenful and the
                                        ; ... reach back, so the scroll never
                                        ; ... wraps)

                org     PROG_DP         ; (the direct page: faster)
rd_base         rmb     2               ; the row at the screen's bottom
rd_gen          rmb     2               ; the last row made
rd_spd          rmb     1               ; lines a move
rd_key          rmb     1               ; joy last time (for presses)
rd_n            rmb     1               ; lines left to compare
rd_s            rmb     2               ; the line's screen address
rd_x            rmb     2               ; its row's record
rd_o            rmb     1               ; the reach to its old row (8 x speed)
rd_t            rmb     2
rd_c            rmb     1               ; gen_row: the center,
rd_h            rmb     1               ; ... the half width
rd_l            rmb     1               ; ... first and last road pixel
rd_r            rmb     1
rd_t0           rmb     2               ; the update's start (FRC)
rd_dif          rmb     2               ; do_line: what changed
rd_v            rmb     1               ; ... an edge byte's contents
rd_cl           rmb     1               ; gen_row: the edges now (pixels),
rd_cr           rmb     1
rd_tl           rmb     1               ; ... where they're going,
rd_tr           rmb     1
rd_w            rmb     1               ; ... the new width,
rd_run          rmb     1               ; ... rows of straight left
rd_seed         rmb     2               ; rnd's shift register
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
                ldaa    #28             ; the road at the start: straight
                staa    rd_cl
                staa    rd_tl
                ldaa    #67
                staa    rd_cr
                staa    rd_tr
                ldaa    #60
                staa    rd_run
                clr     rd_key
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

; set_spd: the speed A (lines a move): the compares' reach patched, the
; speed shown
set_spd:
                staa    rd_spd
                ldab    #REC
                mul                     ; (B: 8 x speed)
                stab    rd_o            ; (8 x speed: added to each patch
                ldx     #patches        ; ... site's field)
ss_b1:          stx     rd_t
                ldaa    2,x             ; (the field)
                adda    rd_o
                ldx     0,x             ; (the site)
                staa    0,x
                ldx     rd_t
                ldab    #3
                abx
                cpx     #patches_end
                bne     ss_b1
                ldaa    #COLOR_BYTE(CG_YELLOW)
                staa    txt_col
                ldaa    rd_spd
                adda    #'0'
                ldx     #TXT_AT(16,PF_BYTES+3)
                jmp     txt_char

; rec_of: X = row D's record
rec_of:
                comb                    ; (255 - n mod 256)
                clra
                asld
                asld
                asld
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

; gen_row: row rd_gen's record.  The road runs straight for a while,
; then moves its edges a pixel a row toward a new place and width, the
; way roads go in this kind of game: long straights, short diagonals.
gen_row:
                ldaa    rd_cl           ; straight (at its place)?
                cmpa    rd_tl
                bne     gr_mv
                ldaa    rd_cr
                cmpa    rd_tr
                bne     gr_mv
                tst     rd_run          ; (yes: rows of it left?)
                beq     gr_new
                dec     rd_run
                bra     gr_set
gr_new:         jsr     rnd             ; a new place: width 28-58 pixels,
                andb    #15             ; ... anywhere on the playfield
                aslb
                addb    #28
                stab    rd_w
                jsr     rnd
                andb    #63
                addb    #2
                tba                     ; (A: the first pixel)
                adda    rd_w
                cmpa    #PF_BYTES*4-2   ; (kept on the playfield)
                bls     gr_f5
                ldaa    #PF_BYTES*4-2
gr_f5:          deca
                staa    rd_tr
                suba    rd_w
                inca
                staa    rd_tl
                jsr     rnd             ; then straight 32-95 rows
                andb    #63
                addb    #32
                stab    rd_run
gr_mv:          ldaa    rd_cl           ; the edges a pixel toward their
                cmpa    rd_tl           ; ... places
                beq     gr_f6
                bcs     gr_f7
                deca
                deca
gr_f7:          inca
                staa    rd_cl
gr_f6:          ldaa    rd_cr
                cmpa    rd_tr
                beq     gr_set
                bcs     gr_f8
                deca
                deca
gr_f8:          inca
                staa    rd_cr
gr_set:         ldaa    rd_cl
                staa    rd_l
                ldaa    rd_cr
gr_f2:          oraa    #EDGE_Q-1       ; (the edges in steps of EDGE_Q)
                staa    rd_r
                ldaa    rd_l
                anda    #~(EDGE_Q-1)&$FF
                staa    rd_l
                ldd     rd_gen
                jsr     rec_of          ; (X: its record)
                ldaa    rd_l            ; the left edge
                tab
                lsra
                lsra
                staa    0,x
                andb    #3
                pshx
                ldx     #edge_l
                abx
                ldab    0,x
                pulx
                stab    1,x
                ldaa    rd_r            ; the right edge
                tab
                lsra
                lsra
                staa    2,x
                andb    #3
                pshx
                ldx     #edge_r
                abx
                ldab    0,x
                pulx
                stab    3,x
                ldaa    #DASH_NONE      ; the dash: DASH_LEN rows on, as many
                ldab    rd_gen+1        ; ... off, in the middle
                bitb    #DASH_LEN
                beq     gr_f3
                ldaa    rd_l
                adda    rd_r
                rora
                lsra
                lsra
gr_f3:          staa    4,x
                ldaa    rd_cl           ; (the water: rows 100-109 of every
                cmpa    rd_tl           ; ... WATER_EVERY, on a straight)
                bne     gr_f4
                ldaa    rd_cr
                cmpa    rd_tr
                bne     gr_f4
                ldd     rd_gen
                jsr     water_at
                bcc     gr_f4
                ldaa    #DASH_WATER
                staa    4,x
                clr     0,x             ; (no edges: water rows compare
                clr     1,x             ; ... equal)
                clr     2,x
                clr     3,x
gr_f4:          jsr     signature
                ldd     rd_gen          ; (the ring's first records mirrored
                comb                    ; ... past its end)
                cmpb    #LINES+MAXSPD
                bcc     gr_r
                stx     rd_t            ; (X + the ring's length: its mirror)
                ldd     rd_t
                addd    #RING_RECS*REC
                std     rd_x
                ldab    #REC            ; (its 8 bytes)
gr_b9:          ldaa    0,x
                inx
                stx     rd_t
                ldx     rd_x
                staa    0,x
                inx
                stx     rd_x
                ldx     rd_t
                decb
                bne     gr_b9
gr_r:           rts

; signature: record X's look in 16 bits (+6): its left edge's byte (5
; bits), its right's (5), the pixel each edge falls on in its byte (2 and
; 2), the dash on, the water: two rows look alike if their signatures do
signature:
                ldaa    4,x
                cmpa    #DASH_WATER
                bne     sg_road
                ldd     #1
                std     6,x
                rts
sg_road:        ldaa    0,x             ; lb << 11 | rb << 6
                asla
                asla
                asla
                clrb
                std     rd_t
                ldab    2,x
                clra
                asld
                asld
                asld
                asld
                asld
                asld
                addd    rd_t
                std     rd_t
                ldaa    1,x             ; (the left edge's pixel: from its
                ldab    #4              ; ... contents: 0-3)
                cmpa    #$00
                beq     sg_l
                decb
                cmpa    #$80
                beq     sg_l
                decb
                cmpa    #$A0
                beq     sg_l
                decb
sg_l:           andb    #3
                aslb
                aslb
                aslb
                aslb
                orab    rd_t+1
                stab    rd_t+1
                ldaa    3,x             ; (the right edge's)
                clrb
                cmpa    #$2A
                beq     sg_r
                incb
                cmpa    #$0A
                beq     sg_r
                incb
                cmpa    #$02
                beq     sg_r
                incb
sg_r:           aslb
                aslb
                orab    rd_t+1
                ldaa    4,x             ; (the dash on: 2)
                cmpa    #DASH_NONE
                beq     sg_d
                orab    #2
sg_d:           stab    rd_t+1
                ldd     rd_t
                std     6,x
                rts

; rnd: the next pseudo-random number in D (a 16-bit shift register)
rnd:
                ldd     rd_seed
                lsrd
                bcc     rn_f1
                eora    #$B4
rn_f1:          std     rd_seed
                rts

; water_at: carry set if row D is in a drop-out (rows 100 to 100 +
; WATER_ROWS - 1 of every WATER_EVERY; none before the first lap)
water_at:
                subd    #WATER_EVERY
                bcs     wa_no           ; (the first stretch: dry)
wa_b1:          subd    #WATER_EVERY
                bcc     wa_b1
                addd    #WATER_EVERY    ; (D = row mod WATER_EVERY)
                subd    #100
                bcs     wa_no
                subd    #WATER_ROWS
                bcc     wa_no
                sec
                rts
wa_no:          clc
                rts

; scroll: each screen line's row compared with the row it showed (8 x
; speed bytes on: the reach patched into sc_o1) by their signatures; a
; line that changed redrawn where it differs.  ~28 cycles a line that
; didn't.
scroll:
                ldd     rd_base         ; line 0 shows row base + 191
                addd    #LINES-1
                jsr     rec_of
                ldaa    #LINES
                staa    rd_n
sc_b1:          ldd     6,x             ; the signatures
sc_o1:          subd    6,x             ; (patched: 8 x speed + 6)
                bne     sc_chg
sc_nx:          ldab    #REC            ; the next line: the next record
                abx                     ; (the mirror: no wrapping)
                dec     rd_n
                bne     sc_b1
                rts
sc_chg:         ldab    #LINES          ; (the line's screen address)
                subb    rd_n
                ldaa    #ROW_BYTES
                mul
                addd    #SCREEN
                std     rd_s
                ldd     6,x             ; what changed: new ^ old signature
                PATCH   po_s0,6
                eora    6,x
                PATCH   po_s1,7
                eorb    7,x
                std     rd_dif
                bne     sc_f2           ; (only the dash, on or off: just
                cmpb    #2              ; ... its byte)
                bne     sc_f2
                jsr     do_dash
                bra     sc_nx
sc_f2:          jsr     do_line
                bra     sc_nx

; do_line: the line at rd_s from its old row to its row (X, kept).  The
; old row's record is 8 x speed bytes on: its fields read through offsets
; patched by set_spd (the PATCH sites).  The signatures' difference says
; what changed: the water (the whole line), the left edge, the right edge,
; the dash.
do_line:
                ldd     rd_dif          ; (what changed: from sc_chg)
                bitb    #1              ; the water came or went
                bne     dn_all
                anda    #$F8            ; the left edge: its byte (15-11),
                bne     dn_left         ; ... its pixel (5-4)
                bitb    #$30
                beq     dn_n1
dn_left:        jsr     do_left
dn_n1:          ldd     rd_dif          ; the right edge: its byte (10-6),
                anda    #$07            ; ... its pixel (3-2)
                bne     dn_right
                bitb    #$CC
                beq     dn_n2
dn_right:       jsr     do_right
dn_n2:          ldaa    4,x             ; the dash: its byte changed?
                PATCH   po_d0,4
                cmpa    4,x
                beq     dn_r
                jmp     do_dash
dn_all:         jmp     draw_line
dn_r:           rts

; do_left: the left edge moved or changed: A = its new byte, B = its old
do_left:
                ldaa    0,x
                PATCH   po_l0,0
                ldab    0,x
                cba
                bne     dl_mv
                ldaa    1,x             ; (the same byte: its new contents)
                ldab    0,x
                stx     rd_x
                ldx     rd_s
                abx
                staa    0,x
                ldx     rd_x
                rts
dl_mv:          stx     rd_x
                bhi     dl_right        ; (new > old: the road went right)
                stab    rd_c            ; the road went left: the new edge,
                ldab    1,x             ; ... then green to the old edge
                stab    rd_v
                ldx     rd_s
                tab
                abx
                ldaa    rd_v
                staa    0,x
                ldaa    #GREEN
dl_b1:          inx
                incb
                staa    0,x
                cmpb    rd_c
                bcs     dl_b1
                ldx     rd_x
                rts
dl_right:       staa    rd_c            ; the road went right: blue from the
                ldaa    1,x             ; ... old edge, then the new edge
                staa    rd_v
                ldx     rd_s
                abx
                ldaa    #BLUE
dl_b2:          staa    0,x
                inx
                incb
                cmpb    rd_c
                bcs     dl_b2
                ldaa    rd_v
                staa    0,x
                ldx     rd_x
                rts

; do_right: the right edge moved or changed (the mirror of do_left)
do_right:
                ldaa    2,x
                PATCH   po_r0,2
                ldab    2,x
                cba
                bne     dr_mv
                ldaa    3,x             ; (the same byte: its new contents)
                ldab    2,x
                stx     rd_x
                ldx     rd_s
                abx
                staa    0,x
                ldx     rd_x
                rts
dr_mv:          stx     rd_x
                bcs     dr_left         ; (new < old: the road went left)
                staa    rd_c            ; the road went right: green from the
                ldaa    3,x             ; ... old edge, then the new edge
                staa    rd_v
                ldx     rd_s
                abx
                ldaa    #GREEN
dr_b1:          staa    0,x
                inx
                incb
                cmpb    rd_c
                bcs     dr_b1
                ldaa    rd_v
                staa    0,x
                ldx     rd_x
                rts
dr_left:        stab    rd_c            ; the road went left: the new edge,
                ldab    3,x             ; ... then blue to the old
                stab    rd_v
                ldx     rd_s
                tab
                abx
                ldaa    rd_v
                staa    0,x
                ldaa    #BLUE
dr_b2:          inx
                incb
                staa    0,x
                cmpb    rd_c
                bcs     dr_b2
                ldx     rd_x
                rts

; do_dash: the dash's byte changed: the old one green again (if it's still
; on the road, between the new edges), the new one drawn
do_dash:
                PATCH   po_d1,4
                ldab    4,x             ; (B: the old dash's byte)
                cmpb    #DASH_WATER
                bcc     dd_new          ; (none)
                cmpb    0,x
                bls     dd_new          ; (off the road now: the edges have
                cmpb    2,x             ; ... it)
                bcc     dd_new
                stx     rd_x
                ldx     rd_s
                abx
                ldaa    #GREEN
                staa    0,x
                ldx     rd_x
dd_new:         ldab    4,x             ; the new
                cmpb    #DASH_WATER
                bcc     dd_r
                stx     rd_x
                ldx     rd_s
                abx
                ldaa    #DASH
                staa    0,x
                ldx     rd_x
dd_r:           rts

; the patch sites, each with its field: set_spd adds 8 x speed
patches:        fdb     po_s0
                fcb     6
                fdb     po_s1
                fcb     7
                fdb     po_d0
                fcb     4
                fdb     po_l0
                fcb     0
                fdb     po_r0
                fcb     2
                fdb     po_d1
                fcb     4
                fdb     sc_o1+1
                fcb     6
patches_end:

; draw_line: the line at rd_s drawn whole from record X (kept)
draw_line:
                stx     rd_x
                ldaa    4,x
                cmpa    #DASH_WATER
                bne     dw_road
                ldaa    #PF_BYTES/2     ; (water: all blue)
                staa    rd_l
                ldx     rd_s
                ldd     #BLUE*$101
dw_bw:          std     0,x
                inx
                inx
                dec     rd_l
                bne     dw_bw
                bra     dw_rx
dw_road:        ldaa    0,x             ; (the record's bytes, to compare
                staa    rd_l            ; ... with)
                ldaa    1,x
                staa    rd_c
                ldaa    2,x
                staa    rd_r
                ldaa    3,x
                staa    rd_h
                ldaa    4,x
                staa    rd_t
                ldx     rd_s
                clrb
dw_b1:          ldaa    #BLUE           ; each byte: blue left of the road,
                cmpb    rd_l
                bcs     dw_st
                ldaa    rd_c            ; ... its left edge,
                cmpb    rd_l
                beq     dw_st
                ldaa    rd_h            ; ... its right edge,
                cmpb    rd_r
                beq     dw_st
                ldaa    #BLUE           ; ... blue right of it,
                bhi     dw_st
                ldaa    #DASH           ; ... the dash,
                cmpb    rd_t
                beq     dw_st
                ldaa    #GREEN          ; ... else green
dw_st:          staa    0,x
                inx
                incb
                cmpb    #PF_BYTES
                bne     dw_b1
dw_rx:          ldx     rd_x
                rts

; edge bytes: the left edge's first road pixel 0-3 in its byte (blue
; before it, green from it), the right edge's last (green to it, blue after)
edge_l:         fcb     $00,$80,$A0,$A8
edge_r:         fcb     $2A,$0A,$02,$00

; draw_all: every line drawn whole from its row
draw_all:
                ldd     rd_base
                addd    #LINES-1
                jsr     rec_of
                ldd     #SCREEN
                std     rd_s
                ldaa    #LINES
                staa    rd_n
da_b1:          jsr     draw_line
                ldab    #REC
                abx
                cpx     #ring_end
                bcs     da_f1
                ldx     #ring
da_f1:          ldd     rd_s
                addd    #ROW_BYTES
                std     rd_s
                dec     rd_n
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

#include "gfx.asm"
#include "frame.asm"
#include "input.asm"
#include "text.asm"
