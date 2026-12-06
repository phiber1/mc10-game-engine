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
; The cars (see "the cars"): the player's and four enemies (two light,
; two heavy) that keep with him and bump; painted over the road from the
; road's data after the scroll; a car over blue (the banks, the water)
; crashes.  Measured with all five, speed 4: ~18,900 cycles an update on
; average, 23,400 at the 90th percentile.  The updates are paced by the
; tick count (lp_w), so an update may take up to two frames.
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
;
; A test build logs each update to the debug port: $FE, its cycles (high,
; low), the lines rebuilt by comp.

#define GFX_MODE GFX_CG6
#define GFX_BG CG_BLUE
#include "layout.inc"

PF_BYTES        equ     24              ; the playfield: 96 pixels across
CF_CN           equ     42              ; car_fast's art rows (6 x CAR_ROWS)
BUF_SLOT        equ     7+CF_CN         ; a car's buffer at a shift: the
                                        ; ... road under it (6: the key),
                                        ; ... the crash test, the rows
NOBJ            equ     5               ; the cars: the player's, 4 more
OB_SIZE         equ     32              ; an object's bytes (see the cars)
YOFF            equ     16              ; cars' y: their top line + YOFF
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
obuf            rmb     NOBJ*4*BUF_SLOT ; the cars' fast-paint buffers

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
rd_next         rmb     1               ; the next update's tick
; the working copy of the car being painted (paint_one)
cr_x            rmb     1               ; x (pixels), y (its top scanline)
cr_y            rmb     1
cr_shp          rmb     2               ; ... its shape, its buffer
cr_buf          rmb     2
cp_l            rmb     1               ; ... the line, the last + 1,
cp_end          rmb     1
cp_p            rmb     2               ; ... the line's road pattern,
cp_dc           rmb     1               ; ... its dash's byte ($FF: none),
cp_shb          rmb     2               ; ... the shape at the car's shift,
cp_nc           rmb     1               ; ... its byte, the old place's
cp_oc           rmb     1
cp_hit          rmb     1               ; ... blue under the car's body
cp_t            rmb     1
cp_onb          rmb     1               ; ... the bytes it touched, will
cp_nnb          rmb     1               ; ... touch
cf_sub          rmb     1               ; ... the old within the new
er_oy           rmb     1               ; erase: the old top, the new,
er_y            rmb     1
er_vis          rmb     1               ; ... the new shown
cf_vj           rmb     3
cf_to           rmb     2               ; ... the store tables (dash off,
cf_tn           rmb     2               ; ... on)
cp_r            rmb     3               ; ... the road under the car
cf_r            rmb     2               ; car_fast: a line's row,
cf_l            rmb     1               ; ... the line,
cf_v            rmb     2
cf_k            rmb     1
cf_t            rmb     2
cf_d            rmb     2
cf_vo           rmb     1
cf_rn           rmb     6               ; ... the new place's road (off, on)
cf_slot         rmb     2               ; ... the buffer at its shift,
cf_hit          rmb     1               ; ... shift, and crash test
cs_sp           rmb     2               ; cs_run: the stack, kept; the
cs_s            rmb     2               ; ... buffer's
; comp: a group of cars painted together, line by line
cg_cnt          rmb     1               ; (test build: patch lines)
cg_tg           rmb     2               ; the car tested (0: none)
cg_mr           rmb     7*NOBJ          ; the cars in it: top line, byte,
cg_me           rmb     2               ; ... shape at its shift, object
cg_l0           rmb     1               ; its lines (+YOFF), bytes
cg_l1           rmb     1
cg_x0           rmb     1
cg_x1           rmb     1
cg_nb           rmb     1
cg_pp           rmb     1               ; the pattern, its dash's byte,
cg_dc           rmb     1
cg_rp           rmb     2               ; ... the ring's byte
cg_k            rmb     1
cg_src          rmb     2
cg_dst          rmb     2
cg_a            rmb     2
cg_d            rmb     2
cg_t            rmb     2
cg_w            rmb     1
cg_v            rmb     9
cg_lb           rmb     PF_BYTES+6      ; the line, built (2 bytes
                                        ; ... margin left, 4 right)
; the objects
ob_p            rmb     2               ; an object, another
ob_q            rmb     2
ob_i            rmb     1
r_l0            rmb     1               ; pair tests: the first's place
r_l1            rmb     1
r_b0            rmb     1
r_b1            rmb     1
r_g             rmb     1
ai_seed         rmb     2               ; the drivers' random numbers
gs_p            rmb     2               ; green_span: the pattern, the
gs_b            rmb     1               ; ... byte, the run's edges
gs_l            rmb     1
gs_r            rmb     1
cx_i            rmb     1               ; collide: the two cars' centers,
cx_j            rmb     1
cx_d            rmb     1               ; ... the gaps, the overlaps
cx_o            rmb     1
cy_o            rmb     1
cx_s            rmb     1               ; ... j's side of i (0 + / $FF -)
cx_c            rmb     2               ; ... the closing speed
fm_h            rmb     2
fm_p            rmb     2
fm_f            rmb     1
pl_jx           rmb     2               ; the player's own move (8.8)
pl_jy           rmb     2
bo_w            rmb     1
pl_bt           rmb     1               ; updates his stick's off (a bounce)
objs            rmb     NOBJ*OB_SIZE
objs_end
                BSS_CHECK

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
                ldaa    #4
                jsr     set_spd
                jsr     gen_ahead       ; the first screenful of road
                jsr     draw_all
                jsr     obj_init
                jsr     frame_init
                ldaa    frame_count     ; (the first update: now)
                staa    rd_next
loop:
lp_w:           ldaa    frame_count     ; 30 frames a second: each update
                suba    rd_next         ; ... two ticks after the last began
                bmi     lp_w            ; ... (however long its work took,
                ldaa    rd_next         ; ... up to two frames)
                adda    #2
                staa    rd_next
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
lp_f1:          jsr     pl_move         ; the cars move, bump, are
                jsr     en_move         ; ... painted, and crash on the
                jsr     collide         ; ... water and the banks
                jsr     paint_all
                jsr     crashes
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
                ldaa    cg_cnt          ; (and the patches' lines)
                DBGA
                clr     cg_cnt
                endif
lp_end:         jsr     keys            ; (the picture whole here)
                bra     loop

; keys: 1 to 6 set the road's speed
keys:
                ldaa    rd_next         ; (every 8th update)
                anda    #14
                beq     ky_go
                rts
ky_go:          ldaa    #'1'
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

; ---------------------------------------------------------------- the cars
; Objects (objs, OB_SIZE bytes each): the player's car (the first), then
; the enemies'.  Each has a place (x: pixels, 8.8; y: its top line plus
; YOFF, 8.8, so a car can be partly above the screen, coming in), a speed
; (8.8, signed), its shape, and a buffer for its fast paint.
;
; The paint: every car painted from the road's own data, not from the
; screen: what's under it is its lines' rows' patterns (and dashes), so
; it's drawn as that road AND its mask OR its pixels, and taken off by
; painting the road back.  After the scroll (see paint_all): the old
; places taken off where the new don't cover, then each car drawn,
; nearly always fast (car_fast: its rows over the road kept in a buffer
; a shift, written by straight-line code), touching only the bytes it
; covers; where it lands on an earlier car's bytes, that car's laid back
; over them.  A car partly above the screen (coming in), or over two
; patterns, is drawn line by line (comp).
;
; The player: W A S Z (8 ways) relative to the road, from the bottom up
; to CAR_TOP.  Over blue (the banks, the water) a car crashes: the
; player's gone a second, then a new car at the bottom, safe a second;
; an enemy's gone, and another comes in from the top a while later.
;
; The enemies keep with the player: each makes for a place near him
; (beside or above), and every so often lunges at him.  Bumps: two cars
; that meet push apart and trade speed by weight (light, the player,
; heavy), so a light car flies off and a heavy one hardly gives, the
; player bouncing back; a car's sideways speed fades a little each
; update, so a bumped car slides (into the bank, if it's near).
NOBJ_EN         equ     NOBJ-1
O_X             equ     0               ; x (8.8)
O_Y             equ     2               ; y + YOFF (8.8)
O_VX            equ     4               ; speeds (8.8, signed)
O_VY            equ     6
O_OX            equ     8               ; where it's drawn: x, y + YOFF,
O_OY            equ     9
O_ON            equ     10              ; ... drawn ($FF)
O_VIS           equ     11              ; shown at this paint ($FF)
O_TYPE          equ     12              ; T_PLAYER, T_LIGHT, T_HEAVY
O_ST            equ     13              ; ST_WAIT, ST_LIVE, ST_GONE
O_T             equ     14              ; a countdown (the state's)
O_SHP           equ     15              ; its shape (2)
O_BUF           equ     17              ; its buffer (2)
O_HIT           equ     19              ; blue under its body (the paint)
O_IX            equ     20              ; its number
O_W             equ     21              ; its width (pixels)
O_TX            equ     22              ; enemy: where it makes for: x off
O_TY            equ     23              ; ... the player, y off (signed),
O_LT            equ     24              ; ... updates to its next lunge,
O_LG            equ     25              ; ... lunging (updates left)
O_IN            equ     26              ; ... all on the screen yet
O_SAFE          equ     27              ; player: updates it can't crash
O_NB            equ     28              ; bytes it touches as drawn, as it
O_NN            equ     29              ; ... will be (its shift and width)
O_GL            equ     30              ; enemy: the green it's on (looked
O_GR            equ     31              ; ... at every 4th update)
T_PLAYER        equ     0
T_LIGHT         equ     1
T_HEAVY         equ     2
ST_WAIT         equ     0
ST_LIVE         equ     1
ST_GONE         equ     2
CAR_TOP         equ     24              ; the player's highest (top line)
CAR_DX          equ     2               ; his pixels an update across,
CAR_DY          equ     3               ; ... scanlines up and down
X_MAX           equ     4*(PF_BYTES-3)+3   ; (3 bytes from x/4: in the
                                        ; ... playfield)
Y_MAX           equ     YOFF+LINES-CAR_H   ; the lowest a car goes
Y_TOP           equ     YOFF+CAR_TOP
EN_WAIT         equ     45              ; updates before an enemy comes in

; obj_init: the cars: the player's, two light, two heavy (waiting)
obj_init:       ldx     #objs
                clrb
oi_b1:          stx     ob_p
                stab    ob_i
                ldaa    #OB_SIZE        ; (all clear)
oi_b2:          clr     0,x
                inx
                deca
                bne     oi_b2
                ldx     ob_p
                ldab    ob_i
                stab    O_IX,x
                aslb                    ; (its type and width, its shape)
                ldx     #ob_kind
                abx
                ldd     0,x
                ldx     ob_p
                staa    O_TYPE,x
                stab    O_W,x
                ldab    ob_i
                aslb
                ldx     #ob_shp
                abx
                ldd     0,x
                ldx     ob_p
                std     O_SHP,x
                ldab    ob_i            ; (its buffers, one a shift: none
                ldaa    #4*BUF_SLOT     ; ... made yet)
                mul
                addd    #obuf
                std     O_BUF,x
                pshx
                ldx     O_BUF,x
                ldaa    #$FF
                staa    0,x
                staa    BUF_SLOT,x
                staa    2*BUF_SLOT,x
                ldab    #BUF_SLOT*3
                abx
                staa    0,x
                pulx
                ldaa    ob_i            ; (enemies: in a while, one by one)
                asla
                asla
                asla
                asla
                adda    #EN_WAIT
                staa    O_T,x
                ldab    #OB_SIZE
                abx
                ldab    ob_i
                incb
                cmpb    #NOBJ
                bne     oi_b1
                ldd     #$1D2B
                std     ai_seed
                ldx     #objs
                jmp     pl_new
ob_kind:        fcb     T_PLAYER,W_PLAYER, T_LIGHT,W_LIGHT, T_HEAVY,W_HEAVY
                fcb     T_LIGHT,W_LIGHT, T_HEAVY,W_HEAVY
ob_shp:         fdb     shp_player, shp_light, shp_heavy, shp_light, shp_heavy

; pl_new: X = the player: a new car, the middle of the bottom, safe a while
pl_new:         clr     pl_bt
                ldaa    #(PF_BYTES*4-W_PLAYER)/2
                clrb
                std     O_X,x
                ldaa    #Y_MAX-4
                std     O_Y,x
                ldd     #0
                std     O_VX,x
                std     O_VY,x
                ldaa    #ST_LIVE
                staa    O_ST,x
                ldaa    #30
                staa    O_SAFE,x
                ldaa    #$FF
                staa    O_VIS,x
                rts

; rnd2: A = a random byte (the drivers' own: the road's layout stays)
rnd2:           ldd     ai_seed
                lsrd
                bcc     r2_f1
                eora    #$B4
r2_f1:          std     ai_seed
                eorb    ai_seed
                tba
                rts

; ---- moving
; pl_move: the player by the stick, and his bounce (O_VX, O_VY: fading)
pl_move:        ldx     #objs
                ldaa    O_ST,x
                cmpa    #ST_LIVE
                beq     pm_f0
                ldd     #0              ; (gone: no move of his own)
                std     pl_jx
                std     pl_jy
                rts
pm_f0:          jsr     kbd_read
                ldx     #objs
                ldd     #0
                std     pl_jx
                std     pl_jy
                ldab    joy
                tst     pl_bt           ; (bouncing: the stick off)
                beq     pm_f0a
                dec     pl_bt
                clrb
pm_f0a:
                bitb    #J_LEFT
                beq     pm_f1
                ldaa    #-CAR_DX
                staa    pl_jx
pm_f1:          bitb    #J_RIGHT
                beq     pm_f2
                ldaa    #CAR_DX
                staa    pl_jx
pm_f2:          bitb    #J_UP
                beq     pm_f3
                ldaa    #-CAR_DY
                staa    pl_jy
pm_f3:          bitb    #J_DOWN
                beq     pm_f4
                ldaa    #CAR_DY
                staa    pl_jy
pm_f4:          ldd     O_X,x           ; x += own move + bounce
                addd    pl_jx
                addd    O_VX,x
                jsr     clamp_x
                std     O_X,x
                ldd     O_Y,x
                addd    pl_jy
                addd    O_VY,x
                cmpa    #Y_TOP          ; (his top: CAR_TOP)
                bcc     pm_f5
                ldd     #Y_TOP*256
                bra     pm_f6
pm_f5:          jsr     clamp_yb
pm_f6:          std     O_Y,x
                ldd     O_VX,x          ; the bounce fades (a quarter an
                jsr     fade4           ; ... update)
                std     O_VX,x
                ldd     O_VY,x
                jsr     fade4
                std     O_VY,x
                tst     O_SAFE,x
                beq     pm_r
                dec     O_SAFE,x
pm_r:           rts

; clamp_x: D = x (8.8) within 0 to X_MAX (an overflow left: 0)
clamp_x:        tsta
                bpl     cx_f1
                ldd     #0
                rts
cx_f1:          cmpa    #X_MAX
                bls     cx_r
                ldd     #X_MAX*256
cx_r:           rts
; clamp_yb: D = y (8.8) no lower than Y_MAX
clamp_yb:       cmpa    #Y_MAX
                bls     cyb_r
                ldd     #Y_MAX*256
cyb_r:          rts
; fade4, fade8: D (signed 8.8) less a quarter, an eighth (toward 0)
fade4:          std     fm_p
                asra
                rorb
                asra
                rorb
                bra     fd_f1
fade8:          std     fm_p
                asra
                rorb
                asra
                rorb
                asra
                rorb
fd_f1:          std     fm_h
                ldd     fm_p
                subd    fm_h
                rts

; en_move: each enemy: waiting (then in from the top), driving, gone
en_move:        ldx     #objs+OB_SIZE
em_b1:          stx     ob_p
                ldaa    O_ST,x
                cmpa    #ST_LIVE
                beq     em_live
                dec     O_T,x           ; waiting, gone: its time
                bne     em_nx
                jsr     en_enter
                bra     em_nx
em_live:        jsr     en_drive
em_nx:          ldx     ob_p
                ldab    #OB_SIZE
                abx
                cpx     #objs_end
                bne     em_b1
                rts

; en_enter: X = an enemy: in from the top, unless the player's up there
; or another car is (then soon: tried again)
en_enter:       ldaa    #8
                staa    O_T,x
                ldaa    objs+O_Y
                cmpa    #YOFF+48
                bcs     ee_r
                stx     ob_q            ; (none of the others near the top)
                ldx     #objs+OB_SIZE
ee_b1:          cpx     ob_q
                beq     ee_n1
                ldaa    O_ST,x
                cmpa    #ST_LIVE
                bne     ee_n1
                ldaa    O_Y,x
                cmpa    #YOFF+CAR_H+4
                bcs     ee_r2
ee_n1:          ldab    #OB_SIZE
                abx
                cpx     #objs_end
                bne     ee_b1
                ldx     ob_q
                jsr     rnd2            ; (x: somewhere on the road: across
                anda    #63             ; ... the wide road's green)
                adda    #14
                clrb
                std     O_X,x
                ldaa    #YOFF-CAR_H+2   ; (nearly all above the top)
                std     O_Y,x
                ldd     #0
                std     O_VX,x
                ldd     #$0180          ; (coming down into view)
                std     O_VY,x
                clr     O_IN,x
                clr     O_LG,x
                ldab    O_IX,x          ; (where it keeps: its own station
                aslb                    ; ... by him, a little jittered)
                pshx
                ldx     #station-2
                abx
                ldd     0,x
                pulx
                staa    O_TX,x
                stab    O_TY,x
                jsr     rnd2
                anda    #7
                suba    #4
                adda    O_TY,x
                staa    O_TY,x
                jsr     rnd2
                anda    #63
                adda    #50
                staa    O_LT,x
                ldaa    #ST_LIVE
                staa    O_ST,x
                ldaa    #$FF
                staa    O_VIS,x
                clr     O_HIT,x
                rts
ee_r2:          ldx     ob_q
ee_r:           rts

; each enemy's station: its center across from his, its top from his
station:        fcb     -12,-2, 14,-6, 12,-40, -14,-46

; en_drive: X = a live enemy: steer for its place by the player (or at
; him, lunging), kept on the green; move; its speed fades
en_drive:       dec     O_LT,x          ; time to lunge? (if he's beside)
                bne     ed_f1
                jsr     rnd2
                anda    #63
                adda    #40
                staa    O_LT,x
                ldaa    #20
                staa    O_LG,x
ed_f1:          ldaa    objs+O_X        ; the target: x
                ldab    objs+O_W
                lsrb
                aba                     ; (his center)
                tst     O_LG,x
                beq     ed_f2
                dec     O_LG,x          ; (lunging: at him)
                bra     ed_f3
ed_f2:          adda    O_TX,x
ed_f3:          ldab    O_W,x           ; (its left for that center)
                lsrb
                sba
                bpl     ed_f3a
                clra
ed_f3a:         staa    cx_i
                ldaa    O_X,x           ; (kept on the green ahead: the
                ldab    O_W,x           ; ... run its center's on, a few
                lsrb                    ; ... lines up)
                aba
                ldab    rd_next         ; (looked at every 4th update)
                addb    O_IX,x
                andb    #3
                bne     ed_f4a
                ldab    O_Y,x
                subb    #YOFF+4
                bcc     ed_f4
                clrb
ed_f4:          jsr     green_span
                ldx     ob_p
                ldaa    gs_l
                staa    O_GL,x
                ldaa    gs_r
                staa    O_GR,x
ed_f4a:         ldaa    O_GR,x          ; (empty: over the water: no limit)
                cmpa    O_GL,x
                bls     ed_f6
                ldaa    O_GL,x
                inca
                cmpa    cx_i
                bls     ed_f5
                staa    cx_i
ed_f5:          ldaa    O_GR,x
                suba    O_W,x
                deca
                cmpa    cx_i
                bcc     ed_f6
                staa    cx_i
ed_f6:          ldaa    cx_i            ; steer across: speed toward it
                ldab    O_TYPE,x
                jsr     steer_x
                ldaa    objs+O_Y        ; the target: y
                adda    O_TY,x
                tst     O_LG,x
                beq     ed_f7
                ldaa    objs+O_Y
ed_f7:          cmpa    #YOFF           ; (on the screen)
                bcc     ed_f8
                ldaa    #YOFF
ed_f8:          cmpa    #Y_MAX
                bls     ed_f9
                ldaa    #Y_MAX
ed_f9:          jsr     steer_y
                ldd     O_X,x           ; move
                addd    O_VX,x
                jsr     clamp_x
                std     O_X,x
                ldd     O_Y,x
                addd    O_VY,x
                cmpa    #240            ; (pushed off the top coming in)
                bcs     ed_f9a
                ldd     #0
ed_f9a:         jsr     clamp_yb
                tst     O_IN,x          ; (in: never off the top again)
                bne     ed_f10
                cmpa    #YOFF
                bcs     ed_f11
                com     O_IN,x
                bra     ed_f11
ed_f10:         cmpa    #YOFF
                bcc     ed_f11
                ldd     #YOFF*256
ed_f11:         std     O_Y,x
                ldaa    O_TYPE,x        ; its speeds fade (an eighth; the
                cmpa    #T_HEAVY        ; ... heavy, a quarter: it slides
                beq     ed_f12          ; ... less)
                ldd     O_VX,x
                jsr     fade8
                std     O_VX,x
                ldd     O_VY,x
                jsr     fade8
                std     O_VY,x
                rts
ed_f12:         ldd     O_VX,x
                jsr     fade4
                std     O_VX,x
                ldd     O_VY,x
                jsr     fade4
                std     O_VY,x
                rts

; steer_x: X = an enemy, A = the x it makes for: its speed across eased
; toward that (by its type's acceleration, up to its most speed)
steer_x:        staa    cx_j
                ldab    O_TYPE,x
                aslb
                aslb
                stx     ob_q
                tst     O_LG,x          ; (lunging: harder)
                beq     sx_f0
                addb    #drive_l-drive_k
sx_f0:          ldx     #drive_k
                abx
                ldd     0,x             ; (acceleration /256, most: pixels)
                std     cx_c
                ldx     ob_q
                ldaa    cx_j
                suba    O_X,x
                beq     sx_r
                bmi     sx_l
                ldd     O_VX,x          ; (right: unless going its most)
                tsta
                bmi     sx_f1
                cmpa    cx_c+1
                bcc     sx_r
sx_f1:          ldab    cx_c
                clra
                addd    O_VX,x
                std     O_VX,x
                rts
sx_l:           ldd     O_VX,x          ; (left)
                jsr     neg_d
                tsta
                bmi     sx_f2
                cmpa    cx_c+1
                bcc     sx_r
sx_f2:          ldab    cx_c
                clra
                std     cx_c
                ldd     O_VX,x
                subd    cx_c
                std     O_VX,x
sx_r:           rts
; steer_y: the same up and down (A = the y it makes for)
steer_y:        staa    cx_j
                ldab    O_TYPE,x
                aslb
                aslb
                stx     ob_q
                tst     O_LG,x
                beq     sy_f0
                addb    #drive_l-drive_k
sy_f0:          ldx     #drive_k+2
                abx
                ldd     0,x
                std     cx_c
                ldx     ob_q
                ldaa    cx_j
                suba    O_Y,x
                beq     sy_r
                bcs     sy_u
                ldd     O_VY,x
                tsta
                bmi     sy_f1
                cmpa    cx_c+1
                bcc     sy_r
sy_f1:          ldab    cx_c
                clra
                addd    O_VY,x
                std     O_VY,x
                rts
sy_u:           ldd     O_VY,x
                jsr     neg_d
                tsta
                bmi     sy_f2
                cmpa    cx_c+1
                bcc     sy_r
sy_f2:          ldab    cx_c
                clra
                std     cx_c
                ldd     O_VY,x
                subd    cx_c
                std     O_VY,x
sy_r:           rts
; each type: acceleration across (/256 px), most speed across (px),
; then the same up and down
drive_k:        fcb     0,0,0,0
                fcb     $20,1, $28,2            ; light
                fcb     $10,1, $18,1            ; heavy
drive_l:        fcb     0,0,0,0                 ; ... lunging: harder
                fcb     $50,3, $50,3            ; light
                fcb     $40,3, $40,2            ; heavy

; green_span: A = a pixel, B = a line: gs_l, gs_r the green run there
; (its first pixel, its last + 1; empty if the pixel's on blue)
green_span:     staa    gs_b
                stab    cx_d
                ldd     rd_base
                addd    #LINES-1
                subb    cx_d
                sbca    #0
                jsr     ring_at
                ldab    0,x
                ldaa    #PF_BYTES
                mul
                addd    #pat_all
                std     gs_p
                ldaa    gs_b
                lsra
                lsra
                staa    gs_b
gs_b1:          ldx     gs_p            ; (left while green)
                tab
                abx
                tst     0,x
                bne     gs_f1
                deca
                bpl     gs_b1
gs_f1:          inca
                asla
                asla
                staa    gs_l
                ldaa    gs_b
gs_b2:          ldx     gs_p            ; (right while green)
                tab
                abx
                tst     0,x
                bne     gs_f2
                inca
                cmpa    #PF_BYTES
                bcs     gs_b2
gs_f2:          asla
                asla
                staa    gs_r
                rts

; ---- bumps
; collide: each pair of live cars that meet: pushed apart, trading speed
; along the way they met (across, or up and down: the lesser overlap)
collide:        ldx     #objs
cl_b1:          stx     ob_p
                ldaa    O_ST,x
                cmpa    #ST_LIVE
                bne     cl_n1
                stx     ob_q
cl_b2:          ldx     ob_q
                ldab    #OB_SIZE
                abx
                cpx     #objs_end
                beq     cl_n1
                stx     ob_q
                ldaa    O_ST,x
                cmpa    #ST_LIVE
                bne     cl_b2
                jsr     bump
                bra     cl_b2
cl_n1:          ldx     ob_p
                ldab    #OB_SIZE
                abx
                cpx     #objs_end
                bne     cl_b1
                rts

; bump: cars ob_p (i) and ob_q (j)
bump:           ldx     ob_p            ; centers across, the gap
                ldaa    O_W,x
                lsra
                adda    O_X,x
                staa    cx_i
                ldab    O_W,x
                ldx     ob_q
                addb    O_W,x
                lsrb
                stab    cx_o            ; (half the widths: touching)
                ldaa    O_W,x
                lsra
                adda    O_X,x
                staa    cx_j
                clr     cx_s
                suba    cx_i            ; (j's center - i's)
                bcc     bp_f1
                nega
                com     cx_s
bp_f1:          cmpa    cx_o
                bcc     bp_r            ; (apart across)
                nega
                adda    cx_o
                staa    cx_o            ; (the overlap across, pixels)
                clr     r_g             ; (r_g: j below i: 0, above: $FF;
                ldaa    O_Y,x           ; ... cleared first: CLR clears
                ldx     ob_p            ; ... the carry)
                suba    O_Y,x
                bcc     bp_f2
                nega
                com     r_g
bp_f2:          cmpa    #CAR_H
                bcc     bp_r
                nega
                adda    #CAR_H
                staa    cy_o            ; (the overlap, lines)
                lsra                    ; (a pixel's two lines wide: the
                cmpa    cx_o            ; ... lesser way)
                bcs     bp_vert
                jmp     bump_x
bp_vert:        jmp     bump_y
bp_r:           rts

; the weights' shares: for i of type a meeting j of type b, the share of
; the closing speed i takes back (/64) and j takes (/64): (1 + e) of
; the other's weight over both (e, the bounce: a half); weights: player
; 4, light 5, heavy 16
share:          fcb     48,48, 53,43, 77,19     ; player vs player/light/heavy
                fcb     43,53, 48,48, 73,23     ; light
                fcb     19,77, 23,73, 48,48     ; heavy

; bump_x: across: apart by the overlap (each half), speeds traded
bump_x:         ldaa    cx_o            ; apart: i away from j, j from i
                lsra
                adca    #0
                staa    cx_o
                ldx     ob_p
                ldaa    O_X,x
                tst     cx_s
                bne     bx_f1
                suba    cx_o            ; (j right of i: i left)
                bcc     bx_f2
                clra
                bra     bx_f2
bx_f1:          adda    cx_o
bx_f2:          ldab    O_X+1,x
                jsr     clamp_x
                std     O_X,x
                ldx     ob_q
                ldaa    O_X,x
                tst     cx_s
                bne     bx_f3
                adda    cx_o
                bra     bx_f4
bx_f3:          suba    cx_o
                bcc     bx_f4
                clra
bx_f4:          ldab    O_X+1,x
                jsr     clamp_x
                std     O_X,x
                ldx     ob_p            ; the closing speed: (vi - vj) toward
                jsr     vel_x           ; ... j's side (at least a pixel)
                std     cx_c
                ldx     ob_q
                jsr     vel_x
                std     fm_h
                ldd     cx_c
                subd    fm_h
                tst     cx_s
                beq     bx_f5
                jsr     neg_d
bx_f5:          jsr     at_least
                std     cx_c
                jsr     shares          ; (r_l0: i's share, r_l1: j's)
                ldaa    r_l0            ; i: back by its share
                jsr     cx_share
                ldx     ob_p
                tst     cx_s
                bne     bx_f6
                jsr     neg_d
bx_f6:          addd    O_VX,x
                std     O_VX,x
                tst     O_IX,x          ; (the player: bounced back, at
                bne     bx_f6a          ; ... least BOUNCE, the stick
                ldaa    cx_s            ; ... ignored a moment)
                staa    bo_w
                ldd     O_VX,x
                jsr     bounce
                std     O_VX,x
bx_f6a:
                ldaa    r_l1            ; j: on by its
                jsr     cx_share
                ldx     ob_q
                tst     cx_s
                beq     bx_f7
                jsr     neg_d
bx_f7:          addd    O_VX,x
                std     O_VX,x
                rts

; bump_y: up and down, the same
bump_y:         ldaa    cy_o
                lsra
                adca    #0
                staa    cy_o
                ldx     ob_p
                ldaa    O_Y,x
                tst     r_g
                bne     by_f1
                suba    cy_o            ; (j below: i up)
                bra     by_f2
by_f1:          adda    cy_o
by_f2:          ldab    O_Y+1,x
                jsr     clamp_y
                std     O_Y,x
                ldx     ob_q
                ldaa    O_Y,x
                tst     r_g
                bne     by_f3
                adda    cy_o
                bra     by_f4
by_f3:          suba    cy_o
by_f4:          ldab    O_Y+1,x
                jsr     clamp_y
                std     O_Y,x
                ldx     ob_p
                jsr     vel_y
                std     cx_c
                ldx     ob_q
                jsr     vel_y
                std     fm_h
                ldd     cx_c
                subd    fm_h
                tst     r_g
                beq     by_f5
                jsr     neg_d
by_f5:          jsr     at_least
                std     cx_c
                jsr     shares
                ldaa    r_l0
                jsr     cx_share
                ldx     ob_p
                tst     r_g
                bne     by_f6
                jsr     neg_d
by_f6:          addd    O_VY,x
                std     O_VY,x
                tst     O_IX,x
                bne     by_f6a
                ldaa    r_g
                staa    bo_w
                ldd     O_VY,x
                jsr     bounce
                std     O_VY,x
by_f6a:
                ldaa    r_l1
                jsr     cx_share
                ldx     ob_q
                tst     r_g
                beq     by_f7
                jsr     neg_d
by_f7:          addd    O_VY,x
                std     O_VY,x
                rts
; bounce: D = the player's speed, bo_w = $00 if he's pushed the minus
; way (left, up), $FF the plus: D at least BOUNCE that way; his stick
; off a moment
BOUNCE          equ     $0280           ; (pixels an update, 8.8)
BOUNCE_T        equ     6               ; (updates)
bounce:         pshb
                ldab    #BOUNCE_T
                stab    pl_bt
                pulb
                tst     bo_w
                bne     bo_p
                addd    #BOUNCE         ; (minus: D <= -BOUNCE?)
                bmi     bo_f1
                beq     bo_f1
                ldd     #-BOUNCE
                rts
bo_f1:          subd    #BOUNCE
                rts
bo_p:           subd    #BOUNCE         ; (plus: D >= BOUNCE?)
                bpl     bo_f2
                ldd     #BOUNCE
                rts
bo_f2:          addd    #BOUNCE
                rts

; clamp_y: D = y (8.8) between YOFF and Y_MAX (a car coming in: its own)
clamp_y:        cmpa    #YOFF
                bcc     cly_f1
                ldaa    O_Y,x           ; (above the top: where it was)
                ldab    O_Y+1,x
                rts
cly_f1:         jmp     clamp_yb

; vel_x, vel_y: D = car X's speed (the player's: his own move too)
vel_x:          ldd     O_VX,x
                tst     O_IX,x
                bne     vx_r
                addd    pl_jx
vx_r:           rts
vel_y:          ldd     O_VY,x
                tst     O_IX,x
                bne     vy_r
                addd    pl_jy
vy_r:           rts
neg_d:          coma
                comb
                addd    #1
                rts
; at_least: D (closing speed) no less than a pixel an update
at_least:       tsta
                bmi     al_f1
                cmpa    #1
                bcc     al_r
al_f1:          ldd     #$0100
al_r:           rts
; shares: r_l0, r_l1 = i's and j's shares (their types)
shares:         ldx     ob_p
                ldaa    O_TYPE,x
                ldab    #3
                mul
                ldx     ob_q
                addb    O_TYPE,x
                aslb
                ldx     #share
                abx
                ldd     0,x
                staa    r_l0
                stab    r_l1
                rts
; cx_share: D = cx_c * A / 64
cx_share:       staa    fm_f
                ldab    cx_c+1
                mul
                std     fm_p
                ldaa    cx_c
                ldab    fm_f
                mul
                addb    fm_p
                adca    #0
                aslb                    ; (/256 * 4)
                rola
                aslb
                rola
                rts

; ---- crashes
; crashes: blue under a car's body (the paint's test): the player's gone
; a second (CRASH), then a new car; an enemy's gone, another in later
crashes:        ldx     #objs
                ldaa    O_ST,x
                cmpa    #ST_GONE
                bne     cr_f1
                dec     O_T,x
                bne     cr_en
                jsr     pl_new
                ldx     #TXT_AT(40,PF_BYTES+1)
                ldd     #s_clear
                jsr     txt_str
                bra     cr_en
cr_f1:          tst     O_SAFE,x
                bne     cr_en
                tst     O_HIT,x
                beq     cr_en
                ldaa    #ST_GONE
                staa    O_ST,x
                clr     O_VIS,x
                ldaa    #30
                staa    O_T,x
                ldaa    #COLOR_BYTE(CG_RED)
                staa    txt_col
                ldx     #TXT_AT(40,PF_BYTES+1)
                ldd     #s_crash
                jsr     txt_str
cr_en:          ldx     #objs+OB_SIZE
cr_b1:          ldaa    O_ST,x
                cmpa    #ST_LIVE
                bne     cr_n1
                tst     O_HIT,x
                beq     cr_n1
                ldaa    #ST_GONE        ; (gone: another in a while)
                staa    O_ST,x
                clr     O_VIS,x
                ldaa    #EN_WAIT*2
                staa    O_T,x
cr_n1:          ldab    #OB_SIZE
                abx
                cpx     #objs_end
                bne     cr_b1
                rts

s_crash:        fcc     "CRASH"
                fcb     0
s_clear:        fcc     "     "
                fcb     0

; ---- painting
; paint_all: first each car's old place taken off where its new place
; isn't (erase: the road back, from its data), then each car drawn at its
; new place (draw_one: fast, from its buffer: road AND mask OR car), in
; order; where a car lands on bytes an earlier one was drawn in, the
; earlier one's laid back over them on the screen (relay: screen AND
; mask OR car).  So no car is ever off the screen while drawn, and none
; paints over another.
paint_all:      ldx     #objs           ; the bytes each will touch (its
pa_b1:          tst     O_VIS,x         ; ... shift and width)
                beq     pa_nx
                ldaa    O_X,x
                anda    #3
                adda    O_W,x
                adda    #3
                lsra
                lsra
                staa    O_NN,x
pa_nx:          ldab    #OB_SIZE
                abx
                cpx     #objs_end
                bne     pa_b1
                ldx     #objs           ; each old place off
pe_b1:          stx     ob_p
                tst     O_ON,x
                beq     pe_nx
                jsr     erase
pe_nx:          ldx     ob_p
                ldab    #OB_SIZE
                abx
                cpx     #objs_end
                bne     pe_b1
                ldx     #objs           ; each new place drawn, the earlier
pd_b1:          stx     ob_p            ; ... cars laid back where it lands
                tst     O_VIS,x         ; ... on them
                beq     pd_nx
                jsr     draw_one
                ldx     #objs
pd_b2:          cpx     ob_p
                beq     pd_nx
                stx     ob_q
                tst     O_VIS,x
                beq     pd_n2
                jsr     relay
pd_n2:          ldx     ob_q
                ldab    #OB_SIZE
                abx
                bra     pd_b2
pd_nx:          ldx     ob_p
                jsr     po_done
                ldab    #OB_SIZE
                abx
                cpx     #objs_end
                bne     pd_b1
                rts

; po_done: X = a car: drawn now where it is (if shown)
po_done:        ldaa    O_X,x
                staa    O_OX,x
                ldaa    O_Y,x
                staa    O_OY,x
                ldaa    O_NN,x
                staa    O_NB,x
                ldaa    O_VIS,x
                staa    O_ON,x
                rts

; erase: X = a car drawn: its old place's bytes the new place doesn't
; cover, the road painted back (line by line from the ring: any patterns)
erase:          ldaa    O_OX,x          ; (old: byte, bytes, top)
                lsra
                lsra
                staa    cp_oc
                ldaa    O_NB,x
                staa    cp_onb
                ldaa    O_OY,x
                staa    er_oy
                clr     er_vis
                tst     O_VIS,x
                beq     er_f0
                com     er_vis
                ldaa    O_X,x           ; (new: byte, bytes, top)
                lsra
                lsra
                staa    cp_nc
                ldaa    O_NN,x
                staa    cp_nnb
                ldaa    O_Y,x
                staa    er_y
er_f0:          clr     cf_vj           ; the old bytes the new hasn't (on
                clr     cf_vj+1         ; ... the lines both cover)
                clr     cf_vj+2
                clr     cf_sub
                tst     er_vis
                beq     er_f1
                clra
                ldab    cp_oc
                jsr     cf_vac
                staa    cf_vj
                ldaa    #1
                ldab    cp_oc
                incb
                jsr     cf_vac
                staa    cf_vj+1
                ldaa    #2
                ldab    cp_oc
                addb    #2
                jsr     cf_vac
                staa    cf_vj+2
                oraa    cf_vj+1
                oraa    cf_vj
                bne     er_f1
                com     cf_sub          ; (none: the old within the new)
er_f1:          ldaa    er_oy           ; the lines: all, or (the old bytes
                staa    cf_l            ; ... within the new's) those the
                ldaa    #CAR_H          ; ... new doesn't cover: the move's
                staa    cf_k
                tst     cf_sub
                beq     er_f4
                ldaa    er_y
                suba    er_oy
                bne     er_f2
                rts
er_f2:          bcs     er_up
                cmpa    #CAR_H          ; (down: from its old top)
                bls     er_f3
                ldaa    #CAR_H
er_f3:          staa    cf_k
                bra     er_f4
er_up:          ldaa    er_y            ; (up: below its new bottom)
                adda    #CAR_H
                cmpa    er_oy
                bhi     er_f3a
                ldaa    er_oy
er_f3a:         staa    cf_l
                ldaa    er_oy
                adda    #CAR_H
                suba    cf_l
                staa    cf_k
er_f4:          ldaa    cf_l            ; (the screen's lines only)
                cmpa    #YOFF
                bcc     er_f5
                ldab    #YOFF
                subb    cf_l
                ldaa    cf_k
                sba
                bhi     er_f4a
                rts
er_f4a:         staa    cf_k
                ldaa    #YOFF
                staa    cf_l
er_f5:          ldab    cf_l            ; the first line: screen, row, ring
                subb    #YOFF
                stab    cf_v
                jsr     line_at
                ldd     rd_s
                addb    cp_oc
                adca    #0
                std     rd_s
                ldd     rd_base
                addd    #LINES-1
                subb    cf_v
                sbca    #0
                std     cf_r
                jsr     ring_at
                stx     cg_rp
                ldaa    #$FF
                staa    cg_pp
er_b1:          ldx     cg_rp           ; each line: its pattern's bytes
                ldab    0,x             ; ... (worked out when it changes)
                cmpb    cg_pp
                beq     er_f6
                stab    cg_pp
                ldaa    #PF_BYTES
                mul
                addd    #pat_all
                addb    cp_oc
                adca    #0
                std     cg_src
                ldab    cg_pp
                aslb
                ldx     #pat_dash
                abx
                ldab    0,x
                subb    cp_oc
                stab    cg_dc
er_f6:          ldx     cg_src          ; (the road: dash on if the row has
                ldd     0,x             ; ... it, among them)
                std     cp_r
                ldaa    2,x
                staa    cp_r+2
                ldaa    cf_r+1
                anda    #DASH_LEN
                beq     er_f7
                ldab    cg_dc
                cmpb    #3
                bcc     er_f7
                ldx     #cp_r
                abx
                ldaa    #DASH
                staa    0,x
er_f7:          ldx     rd_s
                tst     er_vis          ; (the new place on this line?)
                beq     er_all
                ldaa    cf_l
                suba    er_y
                cmpa    #CAR_H
                bcc     er_all
                tst     cf_vj           ; (covered: the bytes it left)
                beq     er_f8
                ldaa    cp_r
                staa    0,x
er_f8:          tst     cf_vj+1
                beq     er_f9
                ldaa    cp_r+1
                staa    1,x
er_f9:          tst     cf_vj+2
                beq     er_nx
                ldaa    cp_r+2
                staa    2,x
                bra     er_nx
er_all:         ldaa    cp_r            ; (not covered: all it touched)
                staa    0,x
                ldab    cp_onb
                cmpb    #2
                bcs     er_nx
                ldaa    cp_r+1
                staa    1,x
                cmpb    #3
                bcs     er_nx
                ldaa    cp_r+2
                staa    2,x
er_nx:          ldd     rd_s            ; (the next line)
                addd    #ROW_BYTES
                std     rd_s
                ldd     cf_r
                subd    #1
                std     cf_r
                ldx     cg_rp
                inx
                stx     cg_rp
                inc     cf_l
                dec     cf_k
                beq     er_r
                jmp     er_b1
er_r:           rts
; cf_vac: A = $FF if old byte B (the A'th) is one the new place hasn't
cf_vac:         cmpa    cp_onb
                bcc     cv_no
                subb    cp_nc
                cmpb    cp_nnb
                bcs     cv_no
                ldaa    #$FF
                rts
cv_no:          clra
                rts

; relay: car ob_q (drawn before ob_p) laid back over the screen where
; ob_p's new place meets its own: screen AND mask OR car
relay:          ldx     ob_p            ; (ob_p's new place)
                ldaa    O_Y,x
                staa    r_l0
                ldaa    O_X,x
                lsra
                lsra
                staa    r_b0
                adda    O_NN,x
                staa    r_b1
                ldx     ob_q            ; the overlap: lines (+YOFF)
                ldaa    O_Y,x
                suba    r_l0            ; (|dy| < CAR_H)
                bcc     rl_f1
                nega
                cmpa    #CAR_H
                bcs     rl_f0
                rts
rl_f0:          ldab    r_l0            ; (q above: from p's top)
                stab    cf_l
                ldab    O_Y,x
                addb    #CAR_H
                stab    r_l1
                bra     rl_f2
rl_f1:          cmpa    #CAR_H          ; (q below: from its top)
                bcs     rl_f1a
                rts
rl_f1a:         ldab    O_Y,x
                stab    cf_l
                ldab    r_l0
                addb    #CAR_H
                stab    r_l1
rl_f2:          ldaa    O_X,x           ; bytes
                lsra
                lsra
                staa    r_g             ; (q's first)
                cmpa    r_b0
                bls     rl_f3
                staa    r_b0
rl_f3:          adda    O_NN,x
                cmpa    r_b1
                bcc     rl_f4
                staa    r_b1
rl_f4:          ldaa    r_b1
                suba    r_b0
                bhi     rl_f5
                rts
rl_f5:          staa    cg_k            ; (bytes: 1 to 3)
                ldaa    cf_l            ; (the screen's lines only)
                cmpa    #YOFF
                bcc     rl_f6
                ldaa    #YOFF
                staa    cf_l
rl_f6:          cmpa    r_l1
                bcs     rl_f7
                rts
rl_f7:          suba    O_Y,x           ; q's art row there, from the byte
                staa    cf_v            ; ... (cf_v: q's line)
                lsra
                ldab    #9
                mul
                stab    cg_w
                ldab    O_X,x
                andb    #3
                ldaa    #CAR_SH
                mul
                addb    cg_w
                adca    #0
                addd    O_SHP,x
                addb    r_b0
                adca    #0
                subb    r_g
                sbca    #0
                std     cg_a
                ldab    cf_l            ; the screen there
                subb    #YOFF
                jsr     line_at
                ldd     rd_s
                addb    r_b0
                adca    #0
                std     rd_s
rl_b1:          ldx     cg_a            ; each line: mask, car
                ldd     0,x
                std     cg_v
                ldaa    2,x
                staa    cg_v+2
                ldd     3,x
                std     cg_v+3
                ldaa    5,x
                staa    cg_v+5
                ldx     rd_s
                ldaa    0,x
                anda    cg_v
                oraa    cg_v+3
                staa    0,x
                ldab    cg_k
                cmpb    #2
                bcs     rl_f8
                ldaa    1,x
                anda    cg_v+1
                oraa    cg_v+4
                staa    1,x
                cmpb    #3
                bcs     rl_f8
                ldaa    2,x
                anda    cg_v+2
                oraa    cg_v+5
                staa    2,x
rl_f8:          ldd     rd_s            ; (the next line: its art row every
                addd    #ROW_BYTES      ; ... second)
                std     rd_s
                inc     cf_v
                ldaa    cf_v
                lsra
                bcs     rl_f9
                ldd     cg_a
                addd    #9
                std     cg_a
rl_f9:          inc     cf_l
                ldaa    cf_l
                cmpa    r_l1
                bcs     rl_b1
                rts

; draw_one: X = a car shown (ob_p): drawn fast if all of it's on the
; screen and one pattern lies under its lines, else its place built line
; by line (comp, the cars there laid in)
draw_one:       ldaa    O_Y,x
                cmpa    #YOFF
                bcs     do_slow
                ldaa    O_X,x
                staa    cr_x
                ldaa    O_Y,x
                suba    #YOFF
                staa    cr_y
                ldd     O_SHP,x
                std     cr_shp
                ldd     O_BUF,x
                std     cr_buf
                ldaa    O_NN,x
                staa    cp_nnb
                jsr     car_paint
                ldx     ob_p
                bcs     do_slow
                ldaa    cp_hit
                staa    O_HIT,x
                rts
do_slow:        stx     cg_tg           ; (its place, line by line)
                ldaa    O_Y,x
                staa    cg_l0
                adda    #CAR_H
                staa    cg_l1
                ldaa    O_X,x
                lsra
                lsra
                staa    cg_x0
                adda    O_NN,x
                staa    cg_x1
                jmp     comp

; car_paint: the working copy (cr_*) painted fast: carry set if it can't
; be (more than one pattern under it)
car_paint:      ldaa    cr_y            ; the lines: its new place's
                staa    cp_l
                adda    #CAR_H
                staa    cp_end
cp_f3:          clr     cp_hit
                ldaa    cr_x            ; (its byte, its shape at its shift)
                tab
                lsra
                lsra
                staa    cp_nc
                andb    #3
                ldaa    #CAR_SH
                mul
                addd    cr_shp
                std     cp_shb
                jmp     car_fast

; car_fast: the paint when the lines it covers all have one pattern (the
; sections are long: nearly always): carry set if not.  The road under
; the car is then the same on every line but for the dash (on or off by
; the row), so the car laid over it is too: its art rows over the road,
; dash off and on (its buffer), kept from one update to the next while
; the pattern, the car's byte and its shift stay (cf_key).  The car drawn
; first: its lines written by straight-line code (cs_run); then the road
; painted back where it was and isn't now.  The crash test from the
; dash-off road (the dash is yellow: never a crash).
car_fast:       ldd     rd_base         ; the top line's row, its pattern
                addd    #LINES-1
                subb    cp_l
                sbca    #0
                std     cf_r
                jsr     ring_at
                ldaa    0,x
                staa    rd_p
                ldab    cp_end          ; (the bottom line's: the same?)
                subb    cp_l
                decb
                abx
                cmpa    0,x
                beq     cf_f0
                sec
                rts
cf_f0:          ldab    #PF_BYTES       ; the pattern, its dash's byte
                mul
                addd    #pat_all
                std     cp_p
                ldab    rd_p
                aslb
                ldx     #pat_dash
                abx
                ldaa    0,x
                staa    cp_dc
cf_f1:          ldx     cp_p            ; the road under it: dash off,
                ldab    cp_nc           ; ... then on (the dash patched in,
                abx                     ; ... if among them)
                ldd     0,x
                std     cf_rn
                std     cf_rn+3
                ldaa    2,x
                staa    cf_rn+2
                staa    cf_rn+5
                ldab    cp_dc
                subb    cp_nc
                cmpb    #3
                bcc     cf_f1b
                ldx     #cf_rn+3
                abx
                ldaa    #DASH
                staa    0,x
cf_f1b:
                ldab    cr_x            ; the car over it: in its buffer
                andb    #3              ; ... at this shift already, if
                ldaa    #BUF_SLOT       ; ... made over the same road
                mul
                addd    cr_buf
                std     cf_slot
                addd    #7
                std     cr_buf          ; (from here: the rows)
                ldx     cf_slot
                ldd     0,x
                subd    cf_rn
                bne     cf_new
                ldd     2,x
                subd    cf_rn+2
                bne     cf_new
                ldd     4,x
                subd    cf_rn+4
                bne     cf_new
                ldaa    6,x
                staa    cf_hit
                jmp     cf_lines
cf_new:         ldd     cf_rn           ; (no: made now, and kept)
                std     0,x
                ldd     cf_rn+2
                std     2,x
                ldd     cf_rn+4
                std     4,x
                clr     cf_hit
                ldx     cp_shb          ; (each art row: mask, car, body x 3)
                stx     cf_t
                ldx     cr_buf
                stx     cf_d
                ldaa    #CAR_ROWS
                staa    cf_k
cf_b1:          ldx     cf_t
                ldaa    cf_rn           ; (the crash: road AND body)
                anda    6,x
                oraa    cf_hit
                staa    cf_hit
                ldaa    cf_rn+1
                anda    7,x
                oraa    cf_hit
                staa    cf_hit
                ldaa    cf_rn+2
                anda    8,x
                oraa    cf_hit
                staa    cf_hit
                ldaa    cf_rn           ; (dash off: road AND mask OR car)
                anda    0,x
                oraa    3,x
                staa    cp_r
                ldaa    cf_rn+1
                anda    1,x
                oraa    4,x
                staa    cp_r+1
                ldaa    cf_rn+2
                anda    2,x
                oraa    5,x
                staa    cp_r+2
                ldaa    cf_rn+3         ; (dash on)
                anda    0,x
                oraa    3,x
                staa    cf_v
                ldaa    cf_rn+4
                anda    1,x
                oraa    4,x
                staa    cf_v+1
                ldaa    cf_rn+5
                anda    2,x
                oraa    5,x
                ldx     cf_d
                staa    3*CAR_ROWS+2,x
                ldd     cf_v
                std     3*CAR_ROWS,x
                ldd     cp_r
                std     0,x
                ldaa    cp_r+2
                staa    2,x
                inx
                inx
                inx
                stx     cf_d
                ldx     cf_t
                ldab    #9
                abx
                stx     cf_t
                dec     cf_k
                beq     cf_f1a
                jmp     cf_b1
cf_f1a:         ldx     cf_slot
                ldaa    cf_hit
                staa    6,x
cf_lines:       ldd     rd_base         ; the new place's lines: all of
                addd    #LINES-1        ; ... them with the top line's dash
                subb    cr_y            ; ... (off or on); if it turns at a
                stab    cf_v            ; ... line below, from there with the
                ldaa    cr_y            ; ... other (its rows turn on or off
                ldab    #ROW_BYTES      ; ... at multiples of DASH_LEN: line
                mul                     ; ... (top row mod DASH_LEN) + 1)
                addd    #SCREEN
                addb    cp_nc
                adca    #0
                std     cf_t            ; (the car's top-left byte)
                ldab    cp_nnb          ; (the store code for the bytes it
                aslb                    ; ... touches: dash off, on)
                ldx     #cs_tt-2
                abx
                ldd     0,x
                std     cf_to
                ldd     6,x
                std     cf_tn
                ldab    cf_v
                andb    #DASH_LEN
                bne     cf_f2
                ldd     cr_buf          ; (the top: dash off)
                subd    #1
                std     cs_s
                ldx     cf_to
                ldx     0,x
                stx     cs_jmp+1
                ldx     cf_t
                jsr     cs_run
                ldx     cf_tn           ; (below the turn: on)
                ldaa    #3*CAR_ROWS
                bra     cf_f3
cf_f2:          ldd     cr_buf          ; (the top: on)
                addd    #3*CAR_ROWS-1
                std     cs_s
                ldx     cf_tn
                ldx     0,x
                stx     cs_jmp+1
                ldx     cf_t
                jsr     cs_run
                ldx     cf_to
                clra
cf_f3:          staa    cf_vo
                ldab    cp_dc           ; (the dash not among its bytes: the
                subb    cp_nc           ; ... same either way: done)
                cmpb    cp_nnb
                bcc     cf_f5
                ldab    cf_v            ; the turn: line (top row mod 16) + 1
                andb    #DASH_LEN-1
                incb
                cmpb    #CAR_H
                bcc     cf_f5           ; (below the car: none)
                stab    cf_k
                aslb                    ; (its entry)
                abx
                ldx     0,x
                stx     cs_jmp+1
                ldab    cf_k            ; (the buffer there: its art row)
                lsrb
                ldaa    #3
                mul
                addb    cf_vo
                addd    cr_buf
                subd    #1
                std     cs_s
                ldd     cf_t            ; (X there: the car's top-left, 7
                ldab    cf_k            ; ... rows on if it's line 8 or
                cmpb    #8              ; ... below)
                bcs     cf_f4
                ldd     cf_t
                addd    #7*ROW_BYTES
                std     cf_t
cf_f4:          ldx     cf_t
                jsr     cs_run
cf_f5:          ldaa    cf_hit
                staa    cp_hit
                clc
                rts
; cs_run: the store code (see tools/carspr.py) from the entry patched in
; at cs_jmp, the stack at cs_s (interrupts held while it pulls)
cs_run:         sts     cs_sp
                sei
                lds     cs_s
cs_jmp:         jmp     cs_run          ; (patched: the entry)

; comp: a patch of the screen rebuilt: lines cg_l0 to cg_l1 - 1 (+YOFF),
; bytes cg_x0 to cg_x1 - 1: each line built from the road (cg_lb), the
; shown cars that reach in laid over it, stored.  cg_tg: the car whose
; crash test this is (the patch its whole place), else 0
comp:           ldaa    cg_l0           ; (the screen's lines only)
                cmpa    #YOFF
                bcc     cg_f0
                ldaa    #YOFF
                staa    cg_l0
cg_f0:          cmpa    cg_l1
                bcs     cg_f0a
                rts
cg_f0a:         ldx     cg_tg
                beq     cg_f0b
                clr     O_HIT,x
cg_f0b:         ldx     #cg_mr          ; the cars that reach in: each one's
                stx     cg_d            ; ... top line, first byte in the
                ldx     #objs           ; ... patch, bytes there, its shape
cg_b1:          tst     O_VIS,x         ; ... from its first byte there (at
                beq     cg_n1           ; ... its shift), object
                ldaa    O_Y,x           ; (lines: Y to Y + CAR_H)
                cmpa    cg_l1
                bcc     cg_n1
                adda    #CAR_H
                cmpa    cg_l0
                bls     cg_n1
                ldaa    O_X,x           ; (bytes: X / 4 on, NN of them,
                lsra                    ; ... within the patch's)
                lsra
                staa    cg_w
                adda    O_NN,x
                cmpa    cg_x1
                bls     cg_f1
                ldaa    cg_x1
cg_f1:          staa    cg_pp           ; (the end)
                ldab    cg_w
                cmpb    cg_x0
                bcc     cg_f2
                ldab    cg_x0
cg_f2:          stab    cg_dc           ; (the start)
                cmpb    cg_pp
                bcc     cg_n1
                stx     cg_t
                ldx     cg_d
                ldaa    cg_pp
                sba
                staa    2,x             ; (bytes)
                subb    cg_x0
                stab    1,x             ; (first, in the patch)
                ldx     cg_t
                ldaa    O_Y,x
                ldab    cg_dc
                subb    cg_w
                stab    cg_w            ; (from its first byte)
                ldx     cg_d
                staa    0,x
                ldx     cg_t
                ldab    O_X,x
                andb    #3
                ldaa    #CAR_SH
                mul
                addb    cg_w
                adca    #0
                addd    O_SHP,x
                ldx     cg_d
                std     3,x
                ldd     cg_t
                std     5,x
                ldab    #7
                abx
                stx     cg_d
                ldx     cg_t
cg_n1:          ldab    #OB_SIZE
                abx
                cpx     #objs_end
                beq     cg_e1
                jmp     cg_b1
cg_e1:
                ldx     cg_d
                stx     cg_me           ; (the records' end)
                ldaa    cg_x1           ; the copies' entries: n bytes
                suba    cg_x0
                staa    cg_nb
                ldab    cg_nb
                ldaa    #5
                mul
                std     cg_t
                ldd     #cgf_end
                subd    cg_t
                std     cgf_go+1
                ldd     #cgs_end
                subd    cg_t
                std     cgs_go+1
                ldab    cg_l0           ; the first line: its screen
                subb    #YOFF           ; ... address, row, ring byte
                stab    cg_w
                jsr     line_at
                ldd     rd_s
                addb    cg_x0
                adca    #0
                std     cg_dst
                ldd     rd_base
                addd    #LINES-1
                subb    cg_w
                sbca    #0
                std     rd_r
                jsr     ring_at
                stx     cg_rp
                ldaa    #$FF
                staa    cg_pp
cg_line:        ldx     cg_rp           ; each line: its pattern (the
                ldab    0,x             ; ... road's bytes from it, its
                cmpb    cg_pp           ; ... dash's byte: worked out when
                beq     cg_f5           ; ... it changes)
                stab    cg_pp
                ldaa    #PF_BYTES
                mul
                addd    #pat_all
                addb    cg_x0
                adca    #0
                std     cg_src
                ldab    cg_pp
                aslb
                ldx     #pat_dash
                abx
                ldab    0,x
                subb    cg_x0
                stab    cg_dc
cg_f5:          ldx     cg_src          ; (the road's bytes, built)
                jsr     cgf_go
                ldaa    rd_r+1          ; (its dash, if on and among them)
                anda    #DASH_LEN
                beq     cg_f6
                ldab    cg_dc
                cmpb    cg_nb
                bcc     cg_f6
                ldx     #cg_lb+2
                abx
                ldaa    #DASH
                staa    0,x
cg_f6:          ldx     #cg_mr          ; the cars: each laid in
cg_b3:          cpx     cg_me
                bne     cg_f7
                jmp     cg_st
cg_f7:          ldaa    cg_l0           ; (on this line?)
                suba    0,x
                cmpa    #CAR_H
                bcs     cg_f7a
                jmp     cg_nx
cg_f7a:         stx     cg_d
                lsra                    ; (its art row there)
                ldab    #9
                mul
                addd    3,x
                std     cg_a
                ldab    1,x             ; (its first byte, bytes)
                stab    cg_w
                ldab    2,x
                stab    cg_k
                ldd     5,x
                cmpa    cg_tg           ; (the car tested?)
                bne     cg_f8
                cmpb    cg_tg+1
                bne     cg_f8
                ldx     cg_a            ; (the test: the road AND body)
                ldd     6,x
                std     cg_v+6
                ldaa    8,x
                staa    cg_v+8
                ldx     cg_src
                ldab    cg_w
                abx
                ldaa    0,x
                anda    cg_v+6
                staa    cg_t
                ldab    cg_k
                cmpb    #2
                bcs     cg_f7b
                ldaa    1,x
                anda    cg_v+7
                oraa    cg_t
                staa    cg_t
                cmpb    #3
                bcs     cg_f7b
                ldaa    2,x
                anda    cg_v+8
                oraa    cg_t
                staa    cg_t
cg_f7b:         ldaa    cg_t
                ldx     cg_tg
                oraa    O_HIT,x
                staa    O_HIT,x
cg_f8:          ldx     cg_a            ; (laid in: AND mask OR car)
                ldd     0,x
                std     cg_v
                ldaa    2,x
                staa    cg_v+2
                ldd     3,x
                std     cg_v+3
                ldaa    5,x
                staa    cg_v+5
                ldx     #cg_lb+2
                ldab    cg_w
                abx
                ldaa    0,x
                anda    cg_v
                oraa    cg_v+3
                staa    0,x
                ldab    cg_k
                cmpb    #2
                bcs     cg_f8a
                ldaa    1,x
                anda    cg_v+1
                oraa    cg_v+4
                staa    1,x
                cmpb    #3
                bcs     cg_f8a
                ldaa    2,x
                anda    cg_v+2
                oraa    cg_v+5
                staa    2,x
cg_f8a:         ldx     cg_d
cg_nx:          ldab    #7
                abx
                jmp     cg_b3
cg_st:          if      DEBUG
                inc     cg_cnt
                endif
                ldx     cg_dst          ; (stored)
                jsr     cgs_go
                ldd     cg_dst          ; the next line
                addd    #ROW_BYTES
                std     cg_dst
                ldd     rd_r
                subd    #1
                std     rd_r
                ldx     cg_rp
                inx
                stx     cg_rp
                inc     cg_l0
                ldaa    cg_l0
                cmpa    cg_l1
                bcc     cg_r
                jmp     cg_line
cg_r:           rts
; cgf_go: cg_lb = cg_nb bytes from X; cgs_go: cg_lb's to X (entries
; patched: 5 bytes of code a byte, the last byte first)
cgf_go:         jmp     cgf_end
i               set     PF_BYTES-1
                rept    PF_BYTES
                ldaa    i,x
                staa    cg_lb+2+i
i               set     i-1
                endm
cgf_end:        rts
cgs_go:         jmp     cgs_end
i               set     PF_BYTES-1
                rept    PF_BYTES
                ldaa    cg_lb+2+i
                staa    i,x
i               set     i-1
                endm
cgs_end:        rts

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
                if      (6*CAR_ROWS <> CF_CN)
                error   "the cars' buffers don't fit them (CF_CN)"
                endif
