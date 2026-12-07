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
;   make run-road     (W A S Z: the car; SPACE: jump; 1-6: the road's
;                     speed)
;
; A test build logs each update to the debug port: $FE, its cycles (high,
; low), the lines rebuilt by comp.

#define GFX_MODE GFX_CG6
#define GFX_BG CG_YELLOW
#include "layout.inc"

PF_BYTES        equ     24              ; the playfield: 96 pixels across
CF_CN           equ     42              ; car_fast's art rows (6 x CAR_ROWS)
BUF_SLOT        equ     7+CF_CN         ; a car's buffer at a shift: the
                                        ; ... road under it (6: the key),
                                        ; ... the crash test, the rows
NCARS           equ     5               ; the cars: the player's, 4 more;
NOBJ            equ     NCARS+3         ; ... then the dropper, its 2 mines
OB_SIZE         equ     42              ; an object's bytes (see the cars)
BIG_RM          equ     9               ; the jump's sizes' art rows (the
BIG_RL          equ     12              ; ... tool's R_MED, R_LARGE)
YOFF            equ     16              ; cars' y: their top line + YOFF
LINES           equ     192
MAXSPD          equ     6
GEN_AHEAD       equ     240             ; rows made ahead of the view's bottom
                                        ; ... (the ring: 256, less MAXSPD)
HI_SIZE         equ     6               ; BUMPER.HI: its bytes, the SD
HI_FILE         equ     1               ; ... file number it's opened as
ROAD_SPD        equ     4               ; the road's speed (lines an update)
DASH_LEN        equ     16              ; the dashes' length (a power of 2)
B               equ     $AA             ; four pixels of each: blue,
G               equ     $00             ; ... green,
EL              equ     $A9             ; the wide road's edges: a line of
ER              equ     $6A             ; ... yellow next to the green
ST_INK          equ     COLOR_BYTE(CG_RED)      ; the status column: text
ST_ALERT        equ     COLOR_BYTE(CG_BLUE)     ; ... alerts (CRASH ...)
ST_BG           equ     COLOR_BYTE(CG_YELLOW)   ; ... its color (GFX_BG)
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
cf_bt           rmb     3*7             ; ... a car's rows over a second
                                        ; ... pattern (car_fast)
bigbuf_m        rmb     4*(8+8*BIG_RM)   ; the player's in the air: a shift
bigbuf_l        rmb     4*(8+8*BIG_RL) ; ... each, the road under it (8)
                                        ; ... then its rows (off, on)
#include "road_big.inc"
                                        ; (the big car's stores: code, in
                                        ; ... the low segment)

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
er_vis          rmb     1               ; ... the new shown, the old's
er_oh           rmb     1               ; ... lines, the new's
er_h            rmb     1
rl_st           rmb     1               ; relay: bytes a row; the new
pr_lo           rmb     1               ; dash_prot: the cars' lines' span,
pr_hi           rmb     1
pr_n            rmb     1               ; dash_prot: cars over the dash,
pr_l            rmb     2*NOBJ          ; ... their lines (first, last + 1)
ds_l            rmb     1               ; dashes: the stretch's first line
sc_lo           rmb     1               ; scroll: the lines it drew whole
sc_hi           rmb     1               ; ... (first, last; none: $FF, 0)
rk_l0           rmb     1               ; ... place it's laid over
rk_l1           rmb     1
rk_b0           rmb     1
rk_b1           rmb     1
ge_k            rmb     2               ; geom: the size's, its place,
ge_dx           rmb     1               ; ... rows, lines, width
ge_dy           rmb     1
ge_sp           rmb     2
ge_h            rmb     1
ge_w            rmb     1
db_off          rmb     4               ; draw_big: the road under it, dash
db_on           rmb     4               ; ... off, on; the row merged:
db_slot         rmb     2               ; ... its buffer at its size and
db_rows         rmb     1               ; ... shift, art rows, lines, the
db_rows2        rmb     1               ; ... dash-on rows' place in it, the
db_von          rmb     1               ; ... top line's row, its dash
db_v            rmb     1
db_top          rmb     1
db_ak           rmb     2               ; ... its art row, dash
db_dk           rmb     1
gm_score        rmb     3               ; the score (BCD), the high score,
gm_high         rmb     3               ; ... the next extra car's score
gm_next         rmb     3
gm_res          rmb     1               ; ... cars in reserve
gm_season       rmb     1               ; ... the season (from 0)
gm_lost         rmb     1               ; ... the last car crashed
gm_died         rmb     1               ; ... a crash this season
gm_dirty        rmb     1               ; ... the score to redraw, the
gm_rdirty       rmb     1               ; ... reserve
as_h            rmb     1
b2_p            rmb     2
b2_x            rmb     2
b2_n            rmb     1
sq_st           rmb     1               ; the season's end (SQ_*), its
sq_t            rmb     1               ; ... time, cars left to count
sq_k            rmb     1
bn_s            rmb     2               ; banner: the string, the cell,
bn_x            rmb     2               ; ... the glyph, a line, rows left,
bn_g            rmb     2               ; ... a row's byte
bn_y            rmb     2
bn_k            rmb     1
bn_m            rmb     1
bn_t            rmb     1
sr_l            rmb     1               ; sq_ready: a line
wr_on           rmb     1               ; warn: out ahead ($FF), the sign
wr_shown        rmb     1               ; ... as drawn, his byte, row,
wr_b            rmb     1
wr_t            rmb     1
wr_row          rmb     2
wr_q            rmb     1
wr_best         rmb     1               ; ... the nearest out: rows on, its
wr_cand         rmb     2               ; ... row; the last beeped for
wr_hit          rmb     2
wr_last         rmb     2
ee_np           rmb     1               ; en_enter: a path's middle (0: the
ee_pat          rmb     1               ; ... open road), the pattern
nr_left         rmb     2               ; the narrow paths' rows left, a
nr_tog          rmb     1               ; ... stretch ($FF) or a break next
pump_row        rmb     2               ; the pump's first row (0: none)
en_kills        rmb     1               ; enemies destroyed this season
pl_jt           rmb     1               ; the jump: updates left (0: down)
pl_sz           rmb     1               ; ... the car's size (0-2)
pl_fk           rmb     1               ; ... SPACE held since ($FF)
cf_vj           rmb     4
cf_k2           rmb     1               ; ... a second pattern from this
cf_pb           rmb     1               ; ... line (0: none), it, its road,
cf_rb           rmb     3               ; ... its first art row, the rows
cf_kr           rmb     1               ; ... there (cf_bt: over it)
cf_t2           rmb     2
cf_d2           rmb     2
cf_to           rmb     2               ; ... the store tables (dash off,
cf_tn           rmb     2               ; ... on)
cp_r            rmb     4               ; ... the road under the car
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
bo_m            rmb     2
kk_o            rmb     1
w_ice           rmb     1               ; winter: the ice ($01)
dr_timer        rmb     2               ; updates till the dropper comes
pl_kill         rmb     1               ; the dropper or a mine touched him
vl              rmb     2*NOBJ          ; the objects drawn or to be
vl_n            rmb     1
vl_i            rmb     1
vl_j            rmb     1
vl_k            rmb     1
xs_t            rmb     2               ; rnd's working copy
ovl_pb          rmb     PB_SIZE         ; the MCX32-SD BIOS's parameter block
hi_buf          rmb     HI_SIZE         ; BUMPER.HI's bytes
hi_new          rmb     1               ; a new high score, to be saved
hn_p            rmb     2               ; horn: the tune, loops left, the
hn_n            rmb     2               ; ... voices' steps and phases, the
hn_i1           rmb     2               ; ... VDG mode
hn_i2           rmb     2
hn_a1           rmb     2
hn_a2           rmb     2
hn_v            rmb     1
th_off          rmb     1               ; updates till the thump's cut
th_t            rmb     1               ; updates till the next thump
pl_bt           rmb     1               ; updates his stick's off (a bounce)
objs            rmb     NOBJ*OB_SIZE
objs_end
                BSS_CHECK

                org     CODE
start:
                sei
                lds     #STACK_TOP
                clr     gm_high         ; (the high score: once, from the
                clr     gm_high+1       ; ... SD card's BUMPER.HI)
                clr     gm_high+2
                clr     hi_new
                cli
                jsr     hi_load
restart:        sei                     ; a new game: from the road's start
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
                ldaa    #ROAD_SPD
                jsr     set_spd
                jsr     gen_ahead       ; the first screenful of road
                jsr     draw_all
                jsr     obj_init
                jsr     gm_new
                jsr     frame_init
                jsr     ready_go        ; (PLAYER ONE)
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
                jsr     snd_frame       ; (the sound: stepped each update)
                ldaa    sq_st           ; (PLAYER ONE: all still a moment)
                cmpa    #SQ_READY
                beq     lp_still
                jsr     pl_move         ; the cars move and bump (first:
                jsr     en_move         ; ... so the scroll, which draws
                jsr     collide         ; ... lines over them, and their
                jsr     dm_check        ; ... (the dropper, its mines)
lp_still:       jsr     vl_build        ; ... (the objects drawn: listed)
                ldd     rd_base         ; ... paint come close together:
                addb    rd_spd          ; ... less time for the beam to
                adca    #0              ; ... see a car broken)
                std     rd_base         ; the view climbs
                jsr     rebase
                jsr     gen_ahead
                tst     rd_spd
                beq     lp_f1
                jsr     scroll
                bra     lp_f1a
lp_f1:          ldaa    #$FF            ; (no scroll: no lines drawn)
                staa    sc_lo
                clr     sc_hi
lp_f1a:         jsr     paint_all       ; ... painted, and crash on the
                                        ; ... water and the banks
                jsr     crashes
                jsr     sequence        ; (the season's end, the game's)
                jsr     warn            ; (the road out ahead)
                jsr     gm_frame        ; (the status column)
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
                ldaa    pl_sz           ; (and the jump's size)
                DBGA
                endif
lp_end:         jsr     keys            ; (the picture whole here)
                jmp     loop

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
; SPACE jumps: the player's car goes straight up (drawn bigger: two
; sizes up, two down, steered all the while), with steps in the sound
; going up and coming down; in the air nothing bumps or crashes it; it
; lands on whatever's under it: an enemy there is smashed, water or the
; bank crashes it.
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
O_DX            equ     32              ; drawn: top-left x, y (+YOFF),
O_DY            equ     33
O_DH            equ     34              ; ... lines, (as drawn: O_OH)
O_OH            equ     35
O_DSP           equ     36              ; ... its rows at its shift (2),
O_DST           equ     38              ; ... bytes a row, where its
O_DCO           equ     39              ; ... pixels start in a row
O_PT            equ     40              ; enemy: updates its crash is the player's
O_RD            equ     41              ; its shape changed: drawn anew ($FF)
T_PLAYER        equ     0
T_LIGHT         equ     1
T_HEAVY         equ     2
T_DROP          equ     3
T_MINE          equ     4
ST_WAIT         equ     0
ST_LIVE         equ     1
ST_GONE         equ     2
ST_BOOM         equ     3               ; (an enemy bursting)
ST_OFF          equ     4               ; (the dropper, a mine: not about)
BOOM_T          equ     24              ; updates a car bursts
PL_GONE_T       equ     45              ; ... the player's car's gone (the
                                        ; ... burst, then nothing)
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
                ldx     #bigbuf_m       ; (the big cars' buffers: none made)
                ldab    #8
oi_b3:          ldaa    #$FF
                staa    0,x
                pshb
                ldab    #8+8*BIG_RM
                cpx     #bigbuf_l
                bcs     oi_f1
                ldab    #8+8*BIG_RL
oi_f1:          abx
                pulb
                decb
                bne     oi_b3
                ldaa    #ST_OFF         ; (the dropper, its mines: not about)
                staa    DROP+O_ST
                staa    MINE1+O_ST
                staa    MINE2+O_ST
                ldd     #300            ; (the dropper: first in 10 s)
                std     dr_timer
                ldd     #$1D2B
                std     ai_seed
                ldx     #objs
                jmp     pl_new
ob_kind:        fcb     T_PLAYER,W_PLAYER, T_LIGHT,W_LIGHT, T_HEAVY,W_HEAVY
                fcb     T_LIGHT,W_LIGHT, T_HEAVY,W_HEAVY
                fcb     T_DROP,W_DROPPER, T_MINE,W_MINE_S, T_MINE,W_MINE_S
ob_shp:         fdb     shp_player, shp_light, shp_heavy, shp_light, shp_heavy
                fdb     shp_dropper, shp_mine_s, shp_mine_s

; pl_new: X = the player: a new car, the middle of the bottom, safe a while
pl_new:         clr     pl_bt
                clr     pl_jt
                clr     pl_sz
                ldaa    #W_PLAYER       ; (its shape again)
                staa    O_W,x
                ldd     #shp_player
                std     O_SHP,x
                jsr     buf_clear
                ldaa    #(PF_BYTES*4-W_PLAYER)/2
                clrb
                std     O_X,x
                ldaa    #Y_MAX-12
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

; en_shape: X = an enemy: its width and shape (by its number) again
en_shape:       ldab    O_IX,x
                aslb
                pshx
                ldx     #ob_kind
                abx
                ldaa    1,x
                pulx
                staa    O_W,x
                pshx
                ldx     #ob_shp
                abx
                ldd     0,x
                pulx
                std     O_SHP,x
                jmp     buf_clear

; en_boom: X = an enemy destroyed: it bursts (BOOM_T), then it's gone
en_boom:        jsr     boom
                ldaa    #ST_BOOM
                staa    O_ST,x
                ldaa    #BOOM_T
                staa    O_T,x
                pshx
                ldx     #snd_boom
                ldaa    #2
                jsr     snd_play
                pulx
                rts

; boom: X = a car: a burst where it was (centered), still
boom:           ldaa    O_W,x
                lsra
                adda    O_X,x
                suba    #W_BOOM1/2
                bpl     bm_f1
                clra
bm_f1:          cmpa    #X_MAX
                bls     bm_f2
                ldaa    #X_MAX
bm_f2:          clrb
                std     O_X,x
                ldaa    #W_BOOM1
                staa    O_W,x
                ldd     #shp_boom1
                std     O_SHP,x
                ldd     #0
                std     O_VX,x
                std     O_VY,x
                ldaa    #$FF
                staa    O_VIS,x
                jmp     buf_clear

; boom_step: X = a burst: down with the road (to the bottom), its
; other frame every 4 updates
boom_step:      ldaa    O_Y,x
                adda    rd_spd
                cmpa    #Y_MAX          ; (at the bottom: it stays there)
                bls     bs_f1
                ldaa    #Y_MAX
bs_f1:          staa    O_Y,x
                ldaa    O_T,x
                anda    #3
                bne     bs_r
                ldd     O_SHP,x
                subd    #shp_boom1
                beq     bs_f2
                ldd     #shp_boom1
                bra     bs_f3
bs_f2:          ldd     #shp_boom2
bs_f3:          std     O_SHP,x
                jmp     buf_clear
bs_r:           rts

; buf_clear: X = a car: its buffers emptied (a new shape); X kept
buf_clear:      ldaa    #$FF            ; (and drawn anew, wherever it is)
                staa    O_RD,x
                pshx
                ldx     O_BUF,x
                ldaa    #$FF
                staa    0,x
                staa    BUF_SLOT,x
                staa    2*BUF_SLOT,x
                ldab    #3*BUF_SLOT
                abx
                staa    0,x
                pulx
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
pl_move:        ldaa    sq_st           ; (the game over: no car)
                cmpa    #SQ_OVER
                bne     pm_g0
                jmp     kbd_read
pm_g0:          ldx     #objs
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
pm_f0a:         tst     sq_st           ; (at the pump: driven, not steered)
                beq     pm_f0c
                clrb
pm_f0c:         pshb
                jsr     jump
                pulb
                ldx     #objs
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
                jsr     fade4           ; ... update; capped)
                jsr     vcap
                std     O_VX,x
                ldd     O_VY,x
                jsr     fade4
                jsr     vcap
                std     O_VY,x
                tst     O_SAFE,x
                beq     pm_f7
                dec     O_SAFE,x
pm_f7:          tst     sq_st           ; (at the pump: driven there; after,
                beq     pm_r            ; ... back to the middle)
                ldaa    sq_st           ; (LDD sets the flags: test first)
                cmpa    #SQ_LEAVE
                beq     pm_f8a
                ldd     #PUMP_X*256+STOP_LINE+YOFF
                bra     pm_f8
pm_f8a:         ldd     #((PF_BYTES*4-W_PLAYER)/2)*256+Y_MAX-12
pm_f8:          std     cx_c
                ldaa    O_X,x           ; (gently: a pixel an update across,
                ldab    cx_c            ; ... two lines up and down, one the
                jsr     approach1       ; ... last 12)
                clrb
                std     O_X,x
                ldaa    O_Y,x
                ldab    cx_c+1
                jsr     approach1
                psha
                suba    cx_c+1
                bcc     pm_f9
                nega
pm_f9:          cmpa    #12
                pula
                bcs     pm_f9a
                ldab    cx_c+1
                jsr     approach1
pm_f9a:         clrb
                std     O_Y,x
                ldd     #0
                std     O_VX,x
                std     O_VY,x
pm_r:           rts
; approach1: A toward B by 1
approach1:      stab    cg_w
                cmpa    cg_w
                beq     a1_r
                bcs     a1_up
                deca
a1_r:           rts
a1_up:          inca
                rts
; approach: A toward B by up to 2
approach:       stab    cg_w
                cmpa    cg_w
                beq     ap_r
                bcs     ap_up
                deca
                cmpa    cg_w
                beq     ap_r
                deca
ap_r:           rts
ap_up:          inca
                cmpa    cg_w
                beq     ap_r
                inca
                rts

; jump: B = the stick: SPACE (pressed anew) on the ground jumps; in the
; air, the car's size by the time left, the steps' sounds going up and
; coming down; down, the enemies under it smashed
JUMP_T          equ     45              ; updates in the air (1.5 s)
JUMP_SZ         equ     5               ; ... the middle size's, each end
SND_DOWN_T      equ     21              ; ... the notes down: so long before
jump:           bitb    #J_FIRE         ; (SPACE let go: may jump again)
                bne     jp_f0
                clr     pl_fk
jp_f0:          tst     pl_jt
                bne     jp_air
                bitb    #J_FIRE
                beq     jp_sz
                tst     pl_fk
                bne     jp_sz
                com     pl_fk
                ldaa    #JUMP_T
                staa    pl_jt
                ldx     #snd_up
                ldaa    #2
                jsr     snd_play
                bra     jp_sz
jp_air:         dec     pl_jt
                bne     jp_f1
                jsr     land
                bra     jp_sz
jp_f1:          ldaa    pl_jt
                cmpa    #SND_DOWN_T
                bne     jp_sz
                ldx     #snd_down
                ldaa    #2
                jsr     snd_play
jp_sz:          clrb                    ; its size: 0 down; the middle at
                ldaa    pl_jt           ; ... each end; else the largest
                beq     jp_f2
                incb
                cmpa    #JUMP_SZ
                bls     jp_f2
                cmpa    #JUMP_T-JUMP_SZ
                bhi     jp_f2
                incb
jp_f2:          stab    pl_sz
                rts
; land: the player's car down: each enemy under it smashed (gone)
land:           ldx     #objs
                ldaa    O_W,x
                lsra
                adda    O_X,x
                staa    cx_i
                ldx     #objs+OB_SIZE
la_b1:          ldaa    O_ST,x
                cmpa    #ST_LIVE
                bne     la_nx
                ldab    O_W,x           ; (half the widths: touching)
                addb    objs+O_W
                lsrb
                stab    cx_o
                ldaa    O_W,x
                lsra
                adda    O_X,x
                suba    cx_i
                bcc     la_f1
                nega
la_f1:          cmpa    cx_o
                bcc     la_nx
                ldaa    O_Y,x
                suba    objs+O_Y
                bcc     la_f2
                nega
la_f2:          cmpa    #CAR_H
                bcc     la_nx
                jsr     credit
                jsr     en_boom         ; (smashed)
la_nx:          ldab    #OB_SIZE
                abx
                cpx     #en_end
                bne     la_b1
                ldx     #DROP           ; the dropper under him: destroyed
                ldaa    O_ST,x          ; ... (500)
                cmpa    #ST_LIVE
                bne     la_m
                jsr     touch_set
                ldx     #objs
                jsr     touch
                bcc     la_m
                inc     en_kills
                ldd     #$0500
                jsr     add_score
                ldx     #DROP
                jsr     en_boom
la_m:           ldx     #MINE1          ; a mine under him: a crash
                jsr     la_mine
                ldx     #MINE2
la_mine:        ldaa    O_ST,x
                cmpa    #ST_LIVE
                bne     lm_r
                jsr     touch_set
                ldx     #objs
                jsr     touch
                bcc     lm_r
                ldaa    #1
                staa    pl_kill
lm_r:           rts
BEEP            macro   frames,half
                fcb     frames,SND_TONE
                fdb     half,0
                endm
; the steps: up, then down
snd_up:                                 ; (five notes up through the climb:
                                        ; ... 4 updates each)
                BEEP    1,1200
                fcb     1,SND_REST
                fdb     FRAME_CYCLES,0
                BEEP    1,1010
                fcb     1,SND_REST
                fdb     FRAME_CYCLES,0
                BEEP    1,900
                fcb     1,SND_REST
                fdb     FRAME_CYCLES,0
                BEEP    1,800
                fcb     1,SND_REST
                fdb     FRAME_CYCLES,0
                BEEP    1,670
                fcb     1,SND_REST
                fdb     FRAME_CYCLES,0
                fcb     0
snd_down:                               ; (and five down to the landing)
                BEEP    1,670
                fcb     1,SND_REST
                fdb     FRAME_CYCLES,0
                BEEP    1,800
                fcb     1,SND_REST
                fdb     FRAME_CYCLES,0
                BEEP    1,900
                fcb     1,SND_REST
                fdb     FRAME_CYCLES,0
                BEEP    1,1010
                fcb     1,SND_REST
                fdb     FRAME_CYCLES,0
                BEEP    1,1200
                fcb     1,SND_REST
                fdb     FRAME_CYCLES,0
                fcb     0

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
; vcap: D (a speed, signed 8.8) no more than VMAX either way (a car
; pinned and bumped again and again: never flung)
VMAX            equ     $0380
vcap:           tsta
                bmi     vc_m
                cmpa    #VMAX>>8
                bcs     vc_r
                ldd     #VMAX
vc_r:           rts
vc_m:           cmpa    #-(VMAX>>8)-1
                bhi     vc_r
                ldd     #-VMAX
                rts
; fade4, fade8: D (signed 8.8) less a quarter, an eighth (toward 0)
fade4:          beq     fd_r0           ; (still: as is; LDD set Z)
                std     fm_p
                asra
                rorb
                asra
                rorb
                bra     fd_f1
fade8:          beq     fd_r0
                std     fm_p
                asra
                rorb
                asra
                rorb
                asra
                rorb
fd_f1:          std     fm_h
                ldd     fm_p
                subd    fm_h
                std     fm_h            ; (nearly still: still: the shift
                addd    #$0010          ; ... rounds down, so a little speed
                tsta                    ; ... rightward never faded and the
                bne     fd_r            ; ... cars crept right)
                cmpb    #$20
                bcc     fd_r
                ldd     #0
                rts
fd_r:           ldd     fm_h
fd_r0:          rts

; en_move: each enemy: waiting (then in from the top), driving, gone
en_move:        ldx     #objs+OB_SIZE
em_b1:          stx     ob_p
                ldaa    O_ST,x
                cmpa    #ST_LIVE
                beq     em_live
                cmpa    #ST_BOOM
                bne     em_w
                jsr     boom_step       ; bursting: on with the road, then
                dec     O_T,x           ; ... gone a while
                bne     em_nx
                ldaa    #ST_GONE
                staa    O_ST,x
                clr     O_VIS,x
                ldaa    #EN_WAIT*2
                staa    O_T,x
                bra     em_nx
em_w:           dec     O_T,x           ; waiting, gone: its time
                bne     em_nx
                jsr     en_enter
                bra     em_nx
em_live:        jsr     en_drive
em_nx:          ldx     ob_p
                ldab    #OB_SIZE
                abx
                cpx     #en_end
                bne     em_b1
                jmp     dm_move

; en_enter: X = an enemy: in from the top, unless the player's up there
; or another car is (then soon: tried again)
en_enter:       ldaa    #8
                staa    O_T,x
                stx     ob_q            ; (only onto the open road)
                clrb
                jsr     pat_line
                ldx     ob_q
                clr     ee_np           ; (the open road: anywhere across)
                cmpa    #P_WIDE
                beq     ee_ok
                jsr     ee_narrow       ; (the narrow paths: now and then,
                bcc     ee_ok           ; ... one at a time, onto a path)
                rts
ee_ok:          ldaa    objs+O_Y
                cmpa    #YOFF+48
                bcc     ee_ok2
                rts
ee_ok2:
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
                cpx     #en_end
                bne     ee_b1
                ldx     ob_q
                ldaa    ee_np           ; (x: a path's middle; or somewhere
                bne     ee_f0           ; ... across the wide road's green)
                jsr     rnd2            ; (14-71: the widest car's right
                anda    #63             ; ... edge short of the bank's line)
                cmpa    #57
                bls     ee_f0b
                suba    #32
ee_f0b:         adda    #14
                bra     ee_f0a
ee_f0:          ldab    O_W,x
                lsrb
                sba
ee_f0a:         clrb
                std     O_X,x
                ldaa    #YOFF-CAR_H+6   ; (most of it above the top)
                std     O_Y,x
                ldd     #0
                std     O_VX,x
                ldd     #$0200          ; (coming down into view)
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
                                        ; (its own shape again)
                jmp     en_shape
ee_r2:          ldx     ob_q
ee_r:           rts

; each enemy's station: its center across from his, its top from his
station:        fcb     -12,-2, 14,-6, 12,-40, -14,-46

; ee_narrow: X = an enemy, A = the pattern at the top: carry clear if it
; may come in on the narrow paths (a path pattern, no other enemy about,
; 1 in 4, the path chosen open at the top): ee_np its middle (pixels)
ee_narrow:      cmpa    #P_PATHS        ; (a path pattern: 2-6, 15, 16)
                bcs     en_no
                cmpa    #P_BROKEN+4
                bcs     en_f1
                cmpa    #P_ONLYL
                bcs     en_no
en_f1:          staa    ee_pat
                stx     ob_q
                ldx     #objs+OB_SIZE   ; (no other enemy about)
en_b1:          cpx     ob_q
                beq     en_n1
                ldaa    O_ST,x
                cmpa    #ST_WAIT
                beq     en_n1
                cmpa    #ST_GONE
                bne     en_no2
en_n1:          ldab    #OB_SIZE
                abx
                cpx     #en_end
                bne     en_b1
                ldx     ob_q
                jsr     rnd2            ; (1 in 4)
                bita    #3
                bne     en_no
                anda    #$30            ; (a path: left, middle, right)
                lsra
                lsra
                lsra
                lsra
                cmpa    #3
                bcs     en_f2
                lsra
en_f2:          tab
                pshx
                ldx     #path_mid
                abx
                ldaa    0,x
                staa    ee_np
                ldab    ee_pat          ; (open there at the top?)
                ldaa    #PF_BYTES
                mul
                addd    #pat_all
                std     cg_t
                ldab    ee_np
                lsrb
                lsrb
                ldx     cg_t
                abx
                ldaa    0,x
                pulx
                cmpa    #G
                bne     en_no
                clc
                rts
en_no2:         ldx     ob_q
en_no:          sec
                rts
path_mid:       fcb     16, 46, 76      ; the paths' middles (pixels)

; en_drive: X = a live enemy: steer for its place by the player (or at
; him, lunging), kept on the green; move; its speed fades
en_drive:       tst     O_PT,x          ; (his touch wearing off)
                beq     ed_m00
                dec     O_PT,x
ed_m00:         ldab    rd_next         ; (it thinks every second update,
                lsrb                    ; ... the enemies taking turns: it
                eorb    O_IX,x          ; ... only moves between)
                lsrb
                bcc     ed_think
                jmp     ed_move
ed_think:       ldab    O_Y,x           ; by the road at its middle: the
                subb    #YOFF-CAR_H/2   ; ... wide road, as below; narrow
                bcc     ed_m0           ; ... paths, straight ahead (to keep
                clrb                    ; ... on its path); the season's
ed_m0:          jsr     pat_line        ; ... end, away up off the screen
                ldx     ob_p
                cmpa    #P_WIDE
                beq     ed_wide
                clr     O_LG,x          ; (no lunging off the wide road)
                cmpa    #P_END
                bne     ed_str
                clr     O_IN,x          ; (away: off the top, gone)
                ldaa    O_Y,x
                cmpa    #3
                bcc     ed_m1
                ldaa    #ST_WAIT
                staa    O_ST,x
                clr     O_VIS,x
                ldaa    #EN_WAIT
                staa    O_T,x
                rts
ed_m1:          ldaa    O_X,x
                jsr     steer_x
                clra
                jmp     ed_f9
ed_str:         ldaa    O_X,x           ; (straight ahead)
                staa    cx_i
                jmp     ed_f6
ed_wide:        dec     O_LT,x          ; time to lunge? (if he's beside)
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
ed_move:        ldd     O_X,x           ; move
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
                jsr     vcap
                std     O_VX,x
                ldd     O_VY,x
                jsr     fade8
                jsr     vcap
                std     O_VY,x
                rts
ed_f12:         ldd     O_VX,x
                jsr     fade4
                jsr     vcap
                std     O_VX,x
                ldd     O_VY,x
                jsr     fade4
                jsr     vcap
                std     O_VY,x
                rts

; pat_line: A = the pattern at screen line B
pat_line:       stab    cg_w
                ldd     rd_base
                addd    #LINES-1
                subb    cg_w
                sbca    #0
                jsr     ring_at
                ldaa    0,x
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
drive_k:        fcb     0,0,0,0                 ; (an enemy steers every
                fcb     $40,1, $30,1            ; ... second update: twice
                fcb     $20,1, $C0,2            ; ... the acceleration; the heavy
                                        ; ... fades fast: a strong pull)
                fcb     $18,2, $20,2            ; dropper (every update)
                fcb     0,0,0,0                 ; (mine)
drive_l:        fcb     0,0,0,0                 ; ... lunging: harder
                fcb     $A0,3, $A0,3            ; light
                fcb     $80,3, $80,2            ; heavy
                fcb     $18,2, $20,2            ; dropper
                fcb     0,0,0,0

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

; ---- the dropper
; Now and then (every 15-23 s, on the open road) the dropper comes in from
; the top: it gets ahead of the player, on his line, and drops two mines
; behind it (40 updates apart), then drives away up off the screen.  It
; can't be bumped: touching it crashes the player (the enemies pass
; under it); landing on it destroys it (500).  Its mines ride the road
; down; any car touching one crashes (an enemy: no credit), and so does
; the player landing on one.  The mines: blue in summer, cyan in winter
; (each season's own shape).
DROP            equ     objs+NCARS*OB_SIZE      ; its object, the mines'
MINE1           equ     DROP+OB_SIZE
MINE2           equ     MINE1+OB_SIZE
en_end          equ     DROP                    ; (the enemy cars' end)
DROP_GAP        equ     60              ; updates between its mines (and
DROP_N          equ     3               ; ... after the last, before it
                                        ; ... goes), mines it drops

; dm_move: the dropper (in now and then) and its mines moved
dm_move:        tst     sq_st           ; (not at the pump)
                bne     dm_f0
                ldx     #DROP
                ldaa    O_ST,x
                cmpa    #ST_OFF
                bne     dm_f0
                ldd     dr_timer
                subd    #1
                std     dr_timer
                bne     dm_f0
                jsr     dr_enter
dm_f0:          ldx     #DROP
                jsr     dm_one
                ldx     #MINE1
                jsr     dm_one
                ldx     #MINE2
dm_one:         stx     ob_p
                ldaa    O_ST,x
                cmpa    #ST_BOOM
                bne     dmo_f1
                jsr     boom_step       ; (bursting: then off)
                dec     O_T,x
                bne     dmo_r
                ldaa    #ST_OFF
                staa    O_ST,x
                clr     O_VIS,x
                rts
dmo_f1:         cmpa    #ST_LIVE
                bne     dmo_r
                ldaa    O_TYPE,x
                cmpa    #T_DROP
                bne     mine_move
                jmp     dr_drive
dmo_r:          rts
; mine_move: X = a mine: down with the road; off at the bottom
mine_move:      ldaa    O_Y,x
                adda    rd_spd
                cmpa    #Y_MAX
                bls     mm_f1
                ldaa    #ST_OFF
                staa    O_ST,x
                clr     O_VIS,x
                rts
mm_f1:          staa    O_Y,x
                rts

; dr_enter: the dropper in from the top (if the open road's there and the
; player is); its next time chosen either way
dr_enter:       jsr     rnd2
                tab
                clra
                addd    #450
                std     dr_timer
                clrb
                jsr     pat_line
                cmpa    #P_WIDE
                bne     de_r
                ldx     #objs
                ldaa    O_ST,x
                cmpa    #ST_LIVE
                bne     de_r
                ldx     #DROP
                ldaa    #W_DROPPER
                staa    O_W,x
                ldd     #shp_dropper
                std     O_SHP,x
                jsr     buf_clear
                jsr     rnd2
                anda    #31
                adda    #24
                clrb
                std     O_X,x
                ldaa    #YOFF-CAR_H+2
                std     O_Y,x
                ldd     #0
                std     O_VX,x
                ldd     #$0380
                std     O_VY,x
                clr     O_IN,x
                clr     O_TX,x          ; (O_TX: away; O_TY: mines dropped;
                clr     O_TY,x          ; ... O_LT: till the next)
                ldaa    #60
                staa    O_LT,x
                clr     O_LG,x
                clr     O_HIT,x
                ldaa    #ST_LIVE
                staa    O_ST,x
                ldaa    #$FF
                staa    O_VIS,x
de_r:           rts

; dr_drive: X = the dropper: ahead of him on his line, dropping; then
; away up off the screen (off the open road: away at once)
dr_drive:       ldab    O_Y,x
                subb    #YOFF-CAR_H/2
                bcc     dd_f0
                clrb
dd_f0:          jsr     pat_line
                ldx     ob_p
                cmpa    #P_WIDE
                beq     dd_f1
                ldaa    #1
                staa    O_TX,x
dd_f1:          tst     O_TX,x
                bne     dd_leave
                ldaa    objs+O_X        ; (across: his line, on the road)
                adda    #(W_PLAYER-W_DROPPER)/2
                bpl     dd_f2
                clra
dd_f2:          cmpa    #13
                bcc     dd_f3
                ldaa    #13
dd_f3:          cmpa    #80-W_DROPPER
                bls     dd_f4
                ldaa    #80-W_DROPPER
dd_f4:          jsr     steer_x
                ldaa    objs+O_Y        ; (ahead of him, not far; but in the
                suba    #40             ; ... screen's top third)
                bcs     dd_f5
                cmpa    #YOFF
                bcc     dd_f6
dd_f5:          ldaa    #YOFF
dd_f6:          cmpa    #YOFF+LINES/3-CAR_H
                bls     dd_f7
                ldaa    #YOFF+LINES/3-CAR_H
dd_f7:          jsr     steer_y
                tst     O_IN,x          ; (on the screen: dropping)
                beq     dd_mv
                dec     O_LT,x
                bne     dd_mv
                ldaa    #DROP_GAP
                staa    O_LT,x
                ldaa    O_TY,x
                cmpa    #DROP_N
                bcc     dd_away
                inc     O_TY,x
                jsr     dr_drop
                ldx     ob_p
                bra     dd_mv
dd_away:        ldaa    #1
                staa    O_TX,x
dd_leave:       clr     O_IN,x          ; away: off the top, then off
                ldaa    O_Y,x
                cmpa    #3
                bcc     dd_l1
                ldaa    #ST_OFF
                staa    O_ST,x
                clr     O_VIS,x
                rts
dd_l1:          ldaa    O_X,x
                jsr     steer_x
                clra
                jsr     steer_y
dd_mv:          ldd     O_X,x           ; move
                addd    O_VX,x
                jsr     clamp_x
                std     O_X,x
                ldd     O_Y,x
                addd    O_VY,x
                cmpa    #240            ; (off the top: there)
                bcs     dd_m1
                ldd     #0
dd_m1:          jsr     clamp_yb
                tst     O_IN,x
                bne     dd_m2
                cmpa    #YOFF           ; (in: never off the top again,
                bcs     dd_m3           ; ... till it goes away)
                tst     O_TX,x
                bne     dd_m3
                com     O_IN,x
                bra     dd_m3
dd_m2:          cmpa    #YOFF
                bcc     dd_m3
                ldd     #YOFF*256
dd_m3:          std     O_Y,x
                ldd     O_VX,x
                jsr     fade8
                jsr     vcap
                std     O_VX,x
                ldd     O_VY,x
                jsr     fade8
                jsr     vcap
                std     O_VY,x
                rts

; dr_drop: a mine behind the dropper (if one's free)
dr_drop:        ldx     #MINE1
                ldaa    O_ST,x
                cmpa    #ST_OFF
                beq     dq_go
                ldx     #MINE2
                ldaa    O_ST,x
                cmpa    #ST_OFF
                bne     dq_r
dq_go:          ldaa    DROP+O_X
                adda    #(W_DROPPER-W_MINE_S)/2
                clrb
                std     O_X,x
                ldaa    DROP+O_Y
                adda    #10
                cmpa    #Y_MAX
                bls     dq_f1
                ldaa    #Y_MAX
dq_f1:          std     O_Y,x
                ldaa    #W_MINE_S
                staa    O_W,x
                ldd     #shp_mine_s     ; (the season's)
                tst     w_ice
                beq     dq_f2
                ldd     #shp_mine_w
dq_f2:          std     O_SHP,x
                jsr     buf_clear
                ldd     #0
                std     O_VX,x
                std     O_VY,x
                clr     O_HIT,x
                ldaa    #ST_LIVE
                staa    O_ST,x
                ldaa    #$FF
                staa    O_VIS,x
                ldx     #snd_drop
                ldaa    #2
                jmp     snd_play
dq_r:           rts

; dm_check: the dropper and its mines touching the cars: the player
; crashes (pl_kill; not in the air, nor new, nor at the pump); an enemy
; on a mine bursts (no credit); a mine touched bursts
dm_check:       ldx     #DROP
                jsr     dmc_one
                ldx     #MINE1
                jsr     dmc_one
                ldx     #MINE2
dmc_one:        ldaa    O_ST,x
                cmpa    #ST_LIVE
                bne     dmc_r
                jsr     touch_set       ; (its middle, reach)
                ldx     #objs
dmc_b1:         ldaa    O_ST,x
                cmpa    #ST_LIVE
                bne     dmc_nx
                tst     O_IX,x
                bne     dmc_f1
                tst     pl_jt
                bne     dmc_nx
                tst     O_SAFE,x
                bne     dmc_nx
                tst     sq_st
                bne     dmc_nx
dmc_f1:         jsr     touch
                bcc     dmc_nx
                tst     O_IX,x          ; (the player: he crashes)
                bne     dmc_f2
                ldaa    #1
                staa    pl_kill
                bra     dmc_f3
dmc_f2:         pshx                    ; (an enemy: on a mine, it bursts;
                ldx     ob_q            ; ... at the dropper, moved aside:
                ldaa    O_TYPE,x        ; ... no speed changed, no effect
                pulx                    ; ... on the dropper)
                cmpa    #T_MINE
                beq     dmc_f2a
                jsr     aside
                bra     dmc_nx
dmc_f2a:        jsr     en_boom
dmc_f3:         ldx     ob_q            ; (a mine: it bursts too)
                ldaa    O_TYPE,x
                cmpa    #T_MINE
                bne     dmc_r
                jmp     en_boom
dmc_nx:         ldab    #OB_SIZE
                abx
                cpx     #en_end
                bne     dmc_b1
dmc_r:          rts

; aside: X = an enemy touching the dropper (touch_set's): moved across
; out of its way (to its nearer side), its speed as it was
aside:          ldab    O_W,x
                lsrb
                addb    O_X,x           ; (its middle)
                ldaa    O_W,x
                lsra
                adda    r_b0
                inca                    ; (the gap they need)
                cmpb    cx_j
                bcs     ax_l
                adda    cx_j            ; (right of the dropper's middle:
                bra     ax_f1           ; ... to its right)
ax_l:           nega                    ; (left: to its left)
                adda    cx_j
ax_f1:          ldab    O_W,x
                lsrb
                sba
                bpl     ax_f2
                clra
ax_f2:          cmpa    #X_MAX
                bls     ax_f3
                ldaa    #X_MAX
ax_f3:          staa    O_X,x
                rts
; touch_set: X = the dropper or a mine (kept in ob_q): its middle across
; (cx_j), its half width (r_b0: a mine's plus, 1), its reach up and down
; (r_l0: the dropper a car's height, a mine's plus 10)
touch_set:      stx     ob_q
                ldab    O_W,x
                lsrb
                addb    O_X,x
                stab    cx_j
                ldaa    O_TYPE,x        ; (the dropper: 4, 14; a mine: 1,
                cmpa    #T_MINE         ; ... 10)
                beq     ts_m
                ldd     #$040E
                bra     ts_f1
ts_m:           ldd     #$010A
ts_f1:          staa    r_b0
                stab    r_l0
                rts
; touch: carry set if car X touches ob_q (touch_set's)
touch:          ldab    O_W,x
                lsrb
                addb    O_X,x
                subb    cx_j
                bcc     to_f1
                negb
to_f1:          ldaa    O_W,x
                lsra
                adda    r_b0
                cba                     ; (apart across: half widths <= gap)
                bls     to_no
                ldaa    O_Y,x
                pshx
                ldx     ob_q
                suba    O_Y,x
                pulx
                bcc     to_f2
                nega
to_f2:          cmpa    r_l0
                bcc     to_no
                sec
                rts
to_no:          clc
                rts

snd_drop:       BEEP    2,2200          ; (a mine dropped: a low blip)
                fcb     0

; ---- bumps
; collide: each pair of live cars that meet: pushed apart, trading speed
; along the way they met (across, or up and down: the lesser overlap)
collide:        tst     th_t            ; (the thump's pause)
                beq     cl_f00
                dec     th_t
cl_f00:         tst     th_off          ; (the thump cut short, if it's
                beq     cl_f01          ; ... still the sound playing: the
                dec     th_off          ; ... sequencer's least is 66 ms)
                bne     cl_f01
                ldd     snd_ptr         ; (the sequencer's past its one
                subd    #snd_thump+6    ; ... segment once it's begun)
                bne     cl_f01
                jsr     snd_stop
cl_f01:         ldx     #objs
cl_b1:          stx     ob_p
                ldaa    O_ST,x
                cmpa    #ST_LIVE
                bne     cl_n1
                tst     O_IX,x          ; (the player in the air: none)
                bne     cl_f0
                tst     pl_jt
                bne     cl_n1
cl_f0:
                stx     ob_q
cl_b2:          ldx     ob_q
                ldab    #OB_SIZE
                abx
                cpx     #en_end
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
                cpx     #en_end
                bne     cl_b1
                ldx     #objs           ; the player's pairs again (an
                ldaa    O_ST,x          ; ... enemy pushed back onto him by
                cmpa    #ST_LIVE        ; ... another after his bump)
                bne     cl_r
                tst     pl_jt
                bne     cl_r
                stx     ob_p
                stx     ob_q
cl_b3:          ldx     ob_q
                ldab    #OB_SIZE
                abx
                cpx     #en_end
                beq     cl_r
                stx     ob_q
                ldaa    O_ST,x
                cmpa    #ST_LIVE
                bne     cl_b3
                jsr     bump
                bra     cl_b3
cl_r:           rts

; bump: cars ob_p (i) and ob_q (j)
bump:           ldaa    O_Y,x           ; (X = j: far apart up and down:
                ldx     ob_p            ; ... nothing)
                suba    O_Y,x
                bcc     bp_f0
                nega
bp_f0:          cmpa    #CAR_H
                bcs     bp_go
                rts
bp_go:          ldx     ob_p            ; centers across, the gap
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
; 4, light 2, heavy 12.  An enemy the player hits is also thrown at least
; its kick (kick_t): the light car further than he bounces back
share:          fcb     48,48, 32,64, 72,24     ; player vs player/light/heavy
                fcb     64,32, 48,48, 82,14     ; light
                fcb     24,72, 14,82, 48,48     ; heavy

; bump_x: across: apart by the overlap (each half), speeds traded
bump_x:         jsr     thump
                ldaa    cx_o            ; apart: i away from j, j from i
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
                ldaa    cx_s            ; (hit by the player: its kick)
                coma
                jmp     kick

; bump_y: up and down, the same
bump_y:         jsr     thump
                ldaa    cy_o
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
                ldaa    r_g
                coma
                ldab    #O_VY
                jmp     kick_y
; kick: X = car j, just pushed across (kick_y: B = O_VY: up and down)
; the way A ($00 minus, $FF plus): if the player (i) hit it, its speed
; that way at least its type's kick
kick:           ldab    #O_VX
kick_y:         stab    kk_o
                tst     O_IX,x          ; (not hit by the player: as is)
                beq     kk_r
                pshx
                ldx     ob_p
                tst     O_IX,x
                pulx
                bne     kk_r
                staa    bo_w
                ldaa    #TOUCH_T        ; (its crash, a while: his doing)
                staa    O_PT,x
                ldab    O_TYPE,x
                aslb
                pshx
                ldx     #kick_t
                abx
                ldd     0,x
                jsr     icy
                std     bo_m
                pulx
                ldab    kk_o
                abx
                ldd     0,x
                jsr     at_least_dir
                std     0,x
kk_r:           rts
kick_t:         fdb     0, $0380, $0140         ; (player, light, heavy)

; bounce: D = the player's speed, bo_w = $00 if he's pushed the minus
; way (left, up), $FF the plus: D at least BOUNCE that way; his stick
; off a moment
BOUNCE          equ     $0280           ; (pixels an update, 8.8)
BOUNCE_T        equ     6               ; (updates)
bounce:         std     fm_p
                pshx                    ; (a bump: 10)
                ldd     #$0010
                jsr     add_score
                pulx
                ldaa    #BOUNCE_T
                staa    pl_bt
                ldd     #BOUNCE
                jsr     icy
                std     bo_m
                ldd     fm_p
                bra     at_least_dir
; icy: D a quarter more in winter (the ice)
icy:            tst     w_ice
                beq     icy_r
                std     fm_h
                lsra
                rorb
                lsra
                rorb
                addd    fm_h
icy_r:          rts
; at_least_dir: D = a speed (signed 8.8): at least bo_m the way bo_w
; ($00 minus, $FF plus)
at_least_dir:   tst     bo_w
                bne     ad_p
                addd    bo_m            ; (minus: D <= -bo_m?)
                bmi     ad_f1
                beq     ad_f1
                ldd     #0
                subd    bo_m
                rts
ad_f1:          subd    bo_m
                rts
ad_p:           subd    bo_m            ; (plus: D >= bo_m?)
                bpl     ad_f2
                ldd     bo_m
                rts
ad_f2:          addd    bo_m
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
                tst     w_ice           ; (winter: a quarter more: the ice)
                beq     cs_r
                std     fm_p
                lsra
                rorb
                lsra
                rorb
                addd    fm_p
cs_r:           rts

; ---- crashes
; crashes: blue under a car's body (the paint's test): the player's gone
; a second (CRASH), then a new car; an enemy's gone, another in later
crashes:        ldx     #objs
                ldaa    O_ST,x
                cmpa    #ST_GONE
                bne     cr_f1
                dec     O_T,x           ; (crashed: the burst, then gone,
                bne     cr_f0           ; ... then the next car)
                jsr     player_lost
                bra     cr_en
cr_f0:          ldaa    O_T,x
                cmpa    #PL_GONE_T-BOOM_T
                bcs     cr_f0a
                jsr     boom_step
                bra     cr_en
cr_f0a:         clr     O_VIS,x
                bra     cr_en
cr_f1:          tst     O_SAFE,x
                bne     cr_en
                tst     sq_st           ; (at the pump: none)
                bne     cr_en
                tst     pl_jt           ; (in the air: none)
                bne     cr_en
                ldaa    O_HIT,x         ; (blue under him, or the dropper,
                oraa    pl_kill         ; ... a mine)
                beq     cr_en
                ldaa    #ST_GONE
                staa    O_ST,x
                ldaa    #PL_GONE_T
                staa    O_T,x
                tst     gm_res          ; (the last car: no more points)
                bne     cr_f1b
                inc     gm_lost
cr_f1b:
                jsr     boom
                ldx     #snd_crash
                ldaa    #4
                jsr     snd_play
                jsr     alert_col
                jsr     msg_clear
                jsr     alert_col
                ldx     #TXT_AT(130,PF_BYTES+1)
                ldd     #s_crash
                jsr     txt_str
cr_en:          clr     pl_kill
                ldx     #objs+OB_SIZE
cr_b1:          ldaa    O_ST,x
                cmpa    #ST_LIVE
                bne     cr_n1
                tst     O_HIT,x
                beq     cr_n1
                tst     O_PT,x          ; (the player's doing: his)
                beq     cr_f2
                jsr     credit
cr_f2:          jsr     en_boom         ; (a burst; another in a while)
cr_n1:          ldab    #OB_SIZE
                abx
                cpx     #en_end
                bne     cr_b1
                rts

s_crash:        fcc     "CRASH"
                fcb     0
s_clear:        fcc     "     "
                fcb     0

; ---- painting
; paint_all: each car's drawn shape and place worked out (geom: the
; player's car bigger in a jump), then first each car's old place taken
; off where its new place isn't (erase: the road back, from its data),
; then each car drawn at its new place (draw_one: fast, from its buffer:
; road AND mask OR car; the player's in the air, line by line), in
; order; where a car lands on bytes an earlier one was drawn in, the
; earlier one's laid back over them on the screen (relay: screen AND
; mask OR car).  So no car is ever off the screen while drawn, none
; paints over another, and the player (the first) is on top of all.
paint_all:      clr     vl_i            ; each shown: its shape and place
pa_b1:          ldab    vl_i
                cmpb    vl_n
                bcc     pa_e
                aslb
                ldx     #vl
                abx
                ldx     0,x
                tst     O_VIS,x
                beq     pa_nx
                jsr     geom
pa_nx:          inc     vl_i
                bra     pa_b1
pa_e:           clr     vl_i            ; each old place off
pe_b1:          ldab    vl_i
                cmpb    vl_n
                bcc     pe_e
                aslb
                ldx     #vl
                abx
                ldx     0,x
                stx     ob_p
                tst     O_ON,x
                beq     pe_nx
                jsr     erase
pe_nx:          inc     vl_i
                bra     pe_b1
pe_e:           clr     vl_i            ; each new place drawn, the earlier
pd_b1:          ldab    vl_i            ; ... cars laid back where it lands
                cmpb    vl_n            ; ... on them (none of it if it's
                bcc     pa_r            ; ... still on the screen as it is)
                aslb
                ldx     #vl
                abx
                ldx     0,x
                stx     ob_p
                tst     O_VIS,x
                beq     pd_nx
                jsr     unchanged
                bcs     pd_nx
                ldx     ob_p
                jsr     draw_one
                ldx     ob_p            ; (its new place, for relay)
                ldaa    O_DY,x
                staa    rk_l0
                adda    O_DH,x
                staa    rk_l1
                ldaa    O_DX,x
                lsra
                lsra
                staa    rk_b0
                adda    O_NN,x
                staa    rk_b1
                ldaa    vl_i            ; (the latest first: the earliest
                staa    vl_j            ; ... laid last, on top)
pd_b2:          ldab    vl_j
                beq     pd_nx
                decb
                stab    vl_j
                aslb
                ldx     #vl
                abx
                ldx     0,x
                stx     ob_q
                tst     O_VIS,x
                beq     pd_b2
                jsr     relay
                bra     pd_b2
pd_nx:          ldx     ob_p
                jsr     po_done
                inc     vl_i
                bra     pd_b1
pa_r:           rts

; vl_build: the list of objects drawn or to be (vl, vl_n), in order: the
; paint's loops go through it, not all the objects
vl_build:       clr     vl_n
                ldx     #objs
vb_b1:          ldaa    O_ON,x
                oraa    O_VIS,x
                beq     vb_nx
                stx     cg_t
                ldab    vl_n
                aslb
                ldx     #vl
                abx
                ldd     cg_t
                std     0,x
                ldx     cg_t
                inc     vl_n
vb_nx:          ldab    #OB_SIZE
                abx
                cpx     #objs_end
                bne     vb_b1
                rts

; unchanged: carry set if car X (shown) is on the screen just as it's
; to be: drawn just so before, all on the screen, none of its lines drawn
; whole by the scroll, no dash among its bytes (the dashes' ends), and
; no other car's place (old or new) touching its own
unchanged:      tst     O_RD,x          ; (a new shape: no)
                bne     un_no
                tst     O_ON,x
                bne     un_s
un_no:          clc
                rts
un_s:           ldaa    O_DX,x
                cmpa    O_OX,x
                bne     un_no
                ldaa    O_DY,x
                cmpa    O_OY,x
                bne     un_no
                cmpa    #YOFF
                bcs     un_no
                ldaa    O_DH,x
                cmpa    O_OH,x
                bne     un_no
                ldaa    O_NN,x
                cmpa    O_NB,x
                bne     un_no
                ldaa    O_DY,x          ; (its lines: r_l0 to r_l1 - 1, on
                suba    #YOFF           ; ... the screen; the scroll's)
                staa    r_l0
                adda    O_DH,x
                staa    r_l1
                ldaa    sc_lo
                cmpa    r_l1
                bcc     un_f1
                ldaa    sc_hi
                cmpa    r_l0
                bcc     un_no
un_f1:          ldaa    O_DX,x          ; (its bytes)
                lsra
                lsra
                staa    r_b0
                adda    O_NN,x
                staa    r_b1
                stx     ob_q
                ldab    r_l0            ; (the dash of the pattern at its
                jsr     un_dash         ; ... top line, at its bottom)
                bcs     un_no2
                ldab    r_l1
                decb
                jsr     un_dash
                bcs     un_no2
                ldaa    r_l0            ; (back to +YOFF for the places)
                adda    #YOFF
                staa    r_l0
                adda    O_DH,x
                staa    r_l1
                clr     vl_k            ; the others' places
un_b1:          ldab    vl_k
                cmpb    vl_n
                bcc     un_yes
                aslb
                ldx     #vl
                abx
                ldx     0,x
                cpx     ob_q
                beq     un_nx
                tst     O_ON,x          ; (old)
                beq     un_f2
                ldaa    O_OY,x
                cmpa    r_l1
                bcc     un_f2
                adda    O_OH,x
                cmpa    r_l0
                bls     un_f2
                ldaa    O_OX,x
                lsra
                lsra
                cmpa    r_b1
                bcc     un_f2
                adda    O_NB,x
                cmpa    r_b0
                bhi     un_no2
un_f2:          tst     O_VIS,x         ; (new)
                beq     un_nx
                ldaa    O_DY,x
                cmpa    r_l1
                bcc     un_nx
                adda    O_DH,x
                cmpa    r_l0
                bls     un_nx
                ldaa    O_DX,x
                lsra
                lsra
                cmpa    r_b1
                bcc     un_nx
                adda    O_NN,x
                cmpa    r_b0
                bhi     un_no2
un_nx:          inc     vl_k
                bra     un_b1
un_yes:         ldx     ob_q
                sec
                rts
un_no2:         ldx     ob_q
                clc
                rts
; un_dash: carry set if the pattern at line B has its dash among bytes
; r_b0 to r_b1 - 1
un_dash:        stab    cg_w
                ldd     rd_base
                addd    #LINES-1
                subb    cg_w
                sbca    #0
                jsr     ring_at
                ldab    0,x
                aslb
                ldx     #pat_dash
                abx
                ldaa    0,x
                cmpa    r_b0
                bcs     ud_no
                cmpa    r_b1
                bcc     ud_no
                sec
                rts
ud_no:          clc
                rts

; geom: X = a car shown: how and where it's drawn: DX, DY (its top-left,
; +YOFF), DH (lines), NN (bytes it touches), DSP (its shape's rows at its
; shift), DST (bytes a row), DCO (where in a row its pixels start)
geom:           tst     O_IX,x
                bne     ge_norm
                ldab    pl_sz
                bne     ge_big
ge_norm:        ldaa    O_X,x
                staa    O_DX,x
                ldaa    O_Y,x
                staa    O_DY,x
                ldaa    #CAR_H
                staa    O_DH,x
                ldaa    #9
                staa    O_DST,x
                ldaa    #3
                staa    O_DCO,x
                ldab    O_X,x
                andb    #3
                ldaa    #CAR_SH
                mul
                addd    O_SHP,x
                std     O_DSP,x
                ldab    O_W,x
                bra     ge_nn
ge_big:         decb                    ; (the size's: big_k)
                aslb
                aslb
                aslb
                stx     ob_q
                ldx     #big_k
                abx
                stx     ge_k
                ldx     ob_q            ; (x: centered on the car's, in the
                ldaa    O_X,x           ; ... playfield)
                ldx     ge_k
                adda    0,x
                bpl     gb_f1
                clra
gb_f1:          ldab    #PF_BYTES*4
                subb    2,x
                cba
                bls     gb_f2
                tba
gb_f2:          staa    ge_dx
                ldx     ob_q
                ldaa    O_Y,x
                ldx     ge_k
                adda    1,x
                ldab    #YOFF+LINES     ; (on the screen: its bottom no
                subb    3,x             ; ... lower than the last line)
                cba
                bls     gb_f3
                tba
gb_f3:          staa    ge_dy
                ldab    ge_dx           ; (its rows at its shift)
                andb    #3
                ldaa    4,x
                mul
                addd    6,x
                std     ge_sp
                ldaa    3,x
                staa    ge_h
                ldab    2,x
                stab    ge_w
                ldx     ob_q
                ldaa    ge_dx
                staa    O_DX,x
                ldaa    ge_dy
                staa    O_DY,x
                ldaa    ge_h
                staa    O_DH,x
                ldd     ge_sp
                std     O_DSP,x
                ldaa    #8
                staa    O_DST,x
                ldaa    #4
                staa    O_DCO,x
                ldab    ge_w
ge_nn:          ldaa    O_DX,x          ; NN: ((DX & 3) + width + 3) / 4
                anda    #3
                aba
                adda    #3
                lsra
                lsra
                staa    O_NN,x
                rts
; each size in the air: x, y from the car's (signed), width, lines,
; bytes a shift
; (then its buffers' size a shift), its shape
big_k:          fcb     (W_PLAYER-W_MED)/2, (CAR_H-2*R_MED)/2, W_MED, 2*R_MED, 8*R_MED, 8+8*R_MED
                fdb     shp_med
                fcb     (W_PLAYER-W_LARGE)/2, (CAR_H-2*R_LARGE)/2, W_LARGE, 2*R_LARGE, 8*R_LARGE, 8+8*R_LARGE
                fdb     shp_large
bigbuf_t:       fdb     bigbuf_m, bigbuf_l

; po_done: X = a car: drawn now as it is (if shown)
po_done:        clr     O_RD,x
                ldaa    O_DX,x
                staa    O_OX,x
                ldaa    O_DY,x
                staa    O_OY,x
                ldaa    O_DH,x
                staa    O_OH,x
                ldaa    O_NN,x
                staa    O_NB,x
                ldaa    O_VIS,x
                staa    O_ON,x
                rts

; erase: X = a car drawn: its old place's bytes the new place doesn't
; cover, the road painted back (line by line from the ring: any patterns)
erase:          tst     O_VIS,x         ; (drawn just so again: nothing)
                beq     er_go
                ldaa    O_OX,x
                cmpa    O_DX,x
                bne     er_go
                ldaa    O_OY,x
                cmpa    O_DY,x
                bne     er_go
                ldaa    O_OH,x
                cmpa    O_DH,x
                bne     er_go
                rts
er_go:          ldaa    O_OX,x          ; (old: byte, bytes, top, lines)
                lsra
                lsra
                staa    cp_oc
                ldaa    O_NB,x
                staa    cp_onb
                ldaa    O_OY,x
                staa    er_oy
                ldaa    O_OH,x
                staa    er_oh
                clr     er_vis
                tst     O_VIS,x
                beq     er_f0
                com     er_vis
                ldaa    O_DX,x          ; (new: the same)
                lsra
                lsra
                staa    cp_nc
                ldaa    O_NN,x
                staa    cp_nnb
                ldaa    O_DY,x
                staa    er_y
                ldaa    O_DH,x
                staa    er_h
er_f0:          clr     cf_vj           ; the old bytes the new hasn't (on
                clr     cf_vj+1         ; ... the lines both cover)
                clr     cf_vj+2
                clr     cf_vj+3
                clr     cf_sub
                tst     er_vis
                beq     er_f1
                ldaa    cp_oc           ; (the old bytes within the new:
                cmpa    cp_nc           ; ... none)
                bcs     er_f0a
                adda    cp_onb
                ldab    cp_nc
                addb    cp_nnb
                cba
                bhi     er_f0a
                bra     er_f0b
er_f0a:         clr     cf_v
er_b0:          ldaa    cf_v
                ldab    cp_oc
                addb    cf_v
                jsr     cf_vac
                ldx     #cf_vj
                ldab    cf_v
                abx
                staa    0,x
                inc     cf_v
                ldaa    cf_v
                cmpa    #4
                bcs     er_b0
                bra     er_f1
er_f0b:         ldaa    er_h            ; (none, and the same height: the
                cmpa    er_oh           ; ... old within the new)
                bne     er_f1
                com     cf_sub
er_f1:          ldaa    er_oy           ; the lines: all, or (the old within
                staa    cf_l            ; ... the new) those the new doesn't
                ldaa    er_oh           ; ... cover: the move's
                staa    cf_k
                tst     cf_sub
                beq     er_f4
                ldaa    er_y
                suba    er_oy
                bne     er_f2
                rts
er_f2:          bcs     er_up
                cmpa    er_oh           ; (down: from its old top)
                bls     er_f3
                ldaa    er_oh
er_f3:          staa    cf_k
                bra     er_f4
er_up:          ldaa    er_y            ; (up: below its new bottom)
                adda    er_h
                cmpa    er_oy
                bhi     er_f3a
                ldaa    er_oy
er_f3a:         staa    cf_l
                ldaa    er_oy
                adda    er_oh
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
er_b1:          ldab    cp_oc           ; each line: the road there
                jsr     road4
                ldx     rd_s
                tst     er_vis          ; (the new place on this line?)
                beq     er_all
                ldaa    cf_l
                suba    er_y
                cmpa    er_h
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
                beq     er_f9a
                ldaa    cp_r+2
                staa    2,x
er_f9a:         tst     cf_vj+3
                beq     er_nx
                ldaa    cp_r+3
                staa    3,x
                bra     er_nx
er_all:         ldab    cp_onb          ; (not covered: all it touched)
                jsr     put4
er_nx:          jsr     next_line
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
; road4: cp_r = the road's 4 bytes from column B on the line (its ring
; byte cg_rp, row cf_r): the pattern's (worked out when it changes, from
; cg_pp $FF), its dash if the row has it on and it's among them
road4:          ldx     cg_rp
                ldaa    0,x
                cmpa    cg_pp
                beq     r4_f1
                staa    cg_pp
                stab    cg_w
                ldab    #PF_BYTES
                mul
                addd    #pat_all
                addb    cg_w
                adca    #0
                std     cg_src
                ldab    cg_pp
                aslb
                ldx     #pat_dash
                abx
                ldab    0,x
                subb    cg_w
                stab    cg_dc
r4_f1:          ldx     cg_src
                ldd     0,x
                std     cp_r
                ldd     2,x
                std     cp_r+2
                ldaa    cf_r+1
                anda    #DASH_LEN
                beq     r4_r
                ldab    cg_dc
                cmpb    #4
                bcc     r4_r
                ldx     #cp_r
                abx
                ldaa    #DASH
                staa    0,x
r4_r:           rts
; put4: cp_r's first B bytes (1-4) to X
put4:           ldaa    cp_r
                staa    0,x
                cmpb    #2
                bcs     p4_r
                ldaa    cp_r+1
                staa    1,x
                cmpb    #3
                bcs     p4_r
                ldaa    cp_r+2
                staa    2,x
                cmpb    #4
                bcs     p4_r
                ldaa    cp_r+3
                staa    3,x
p4_r:           rts
; next_line: rd_s, cf_r, cg_rp on to the line below
next_line:      ldd     rd_s
                addd    #ROW_BYTES
                std     rd_s
                ldd     cf_r
                subd    #1
                std     cf_r
                ldx     cg_rp
                inx
                stx     cg_rp
                rts

; relay: car ob_q (drawn before ob_p) laid back over the screen where
; ob_p's new place meets its own: screen AND mask OR car
relay:          ldaa    O_DY,x          ; (apart: nothing)
                cmpa    rk_l1
                bcc     rl_r0
                adda    O_DH,x
                cmpa    rk_l0
                bls     rl_r0
                ldaa    rk_l0           ; (ob_p's new place)
                staa    r_l0
                ldaa    rk_l1
                staa    r_l1
                ldaa    rk_b0
                staa    r_b0
                ldaa    rk_b1
                staa    r_b1
                ldaa    O_DY,x          ; the overlap: lines (+YOFF)
                cmpa    r_l0
                bls     rl_f1
                staa    r_l0
rl_f1:          adda    O_DH,x
                cmpa    r_l1
                bcc     rl_f2
                staa    r_l1
rl_f2:          ldaa    O_DX,x          ; ... bytes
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
rl_r0:          rts
rl_f5:          staa    cg_k            ; (bytes: 1 to 4)
                ldaa    r_l0            ; (the screen's lines only)
                cmpa    #YOFF
                bcc     rl_f6
                ldaa    #YOFF
rl_f6:          cmpa    r_l1
                bcs     rl_f7
                rts
rl_f7:          staa    cf_l
                suba    O_DY,x          ; q's art row there, from the byte
                staa    cf_v            ; ... (cf_v: q's line)
                lsra
                ldab    O_DST,x
                mul
                addd    O_DSP,x
                addb    r_b0
                adca    #0
                subb    r_g
                sbca    #0
                std     cg_a
                ldaa    O_DCO,x
                staa    cg_w
                ldaa    O_DST,x
                staa    rl_st
                ldab    cf_l            ; the screen there
                subb    #YOFF
                jsr     line_at
                ldd     rd_s
                addb    r_b0
                adca    #0
                std     rd_s
rl_b1:          ldx     cg_a            ; each line: masks, pixels
                ldd     0,x
                std     cg_v
                ldd     2,x
                std     cg_v+2
                ldab    cg_w
                abx
                ldd     0,x
                std     cg_v+4
                ldd     2,x
                std     cg_v+6
                ldx     rd_s
                ldaa    0,x
                anda    cg_v
                oraa    cg_v+4
                staa    0,x
                ldab    cg_k
                cmpb    #2
                bcs     rl_f8
                ldaa    1,x
                anda    cg_v+1
                oraa    cg_v+5
                staa    1,x
                cmpb    #3
                bcs     rl_f8
                ldaa    2,x
                anda    cg_v+2
                oraa    cg_v+6
                staa    2,x
                cmpb    #4
                bcs     rl_f8
                ldaa    3,x
                anda    cg_v+3
                oraa    cg_v+7
                staa    3,x
rl_f8:          ldd     rd_s            ; (the next line: its art row every
                addd    #ROW_BYTES      ; ... second)
                std     rd_s
                inc     cf_v
                ldaa    cf_v
                lsra
                bcs     rl_f9
                ldab    rl_st
                clra
                addd    cg_a
                std     cg_a
rl_f9:          inc     cf_l
                ldaa    cf_l
                cmpa    r_l1
                bcs     rl_b1
                rts

; draw_big: X = the player's car in the air (ob_p): line by line, the
; road there AND its masks OR its pixels (no crash test)
draw_big:       clr     O_HIT,x
                ldaa    O_DX,x
                lsra
                lsra
                staa    cp_nc
                ldaa    O_NN,x
                staa    cp_nnb
                ldd     O_DSP,x
                std     cg_a
                ldaa    O_DY,x
                staa    cf_l
                adda    O_DH,x
                staa    r_l1
                clr     cf_v
                ldaa    cf_l            ; (the screen's lines only)
                cmpa    #YOFF
                bcc     db_f1
                ldab    #YOFF
                subb    cf_l
                stab    cf_v
                lsrb
                aslb
                aslb
                aslb
                clra
                addd    cg_a
                std     cg_a
                ldaa    #YOFF
                staa    cf_l
db_f1:          ldab    cf_l            ; the first line: screen, row, ring
                subb    #YOFF
                stab    cg_t
                jsr     line_at
                ldd     rd_s
                addb    cp_nc
                adca    #0
                std     rd_s
                ldd     rd_base
                addd    #LINES-1
                subb    cg_t
                sbca    #0
                std     cf_r
                jsr     ring_at
                stx     cg_rp
                ldaa    #$FF
                staa    cg_pp
                ldaa    0,x             ; one pattern under it all (nearly
                ldab    r_l1            ; ... always): its road worked out
                subb    cf_l            ; ... once, dash off and on
                decb
                abx
                cmpa    0,x
                beq     db_f0
                jmp     db_b1
db_f0:          ldab    cp_nc
                jsr     road4           ; (the first line's)
                ldx     cg_src
                ldd     0,x
                std     db_off
                std     db_on
                ldd     2,x
                std     db_off+2
                std     db_on+2
                ldab    cg_dc
                cmpb    #4
                bcc     db_g0
                ldx     #db_on
                abx
                ldaa    #DASH
                staa    0,x
db_g0:          ldx     ob_p            ; the car over this road: in its
                ldab    pl_sz           ; ... buffer at this size and shift
                decb                    ; ... already, if made over the same
                pshb                    ; ... road
                aslb
                ldx     #bigbuf_t
                abx
                ldd     0,x
                std     db_slot
                pulb
                aslb
                aslb
                aslb
                ldx     #big_k+5        ; (a shift's buffer: its size)
                abx
                ldaa    0,x
                ldx     ob_p
                ldab    O_DX,x
                andb    #3
                mul
                addd    db_slot
                std     db_slot
                addd    #8
                std     cr_buf          ; (its rows: dash off, then on)
                ldaa    O_DH,x
                staa    db_rows2
                lsra
                staa    db_rows
                asla
                asla
                staa    db_von          ; (the dash-on rows: so far on)
                ldx     db_slot
                ldd     0,x
                subd    db_off
                bne     db_new
                ldd     2,x
                subd    db_off+2
                bne     db_new
                ldd     4,x
                subd    db_on
                bne     db_new
                ldd     6,x
                subd    db_on+2
                bne     db_new
                jmp     db_lines
db_new:         ldd     db_off          ; (made now, and kept)
                std     0,x
                ldd     db_off+2
                std     2,x
                ldd     db_on
                std     4,x
                ldd     db_on+2
                std     6,x
                ldx     ob_p
                ldd     O_DSP,x
                std     cg_a
                ldd     cr_buf
                std     cg_d
                ldaa    db_rows
                staa    cf_k
db_g1:          ldx     cg_a            ; (each art row: off, on)
                ldd     0,x
                std     cg_v
                ldd     2,x
                std     cg_v+2
                ldd     4,x
                std     cg_v+4
                ldd     6,x
                std     cg_v+6
                ldx     cg_d
                ldaa    db_off
                anda    cg_v
                oraa    cg_v+4
                staa    0,x
                ldaa    db_off+1
                anda    cg_v+1
                oraa    cg_v+5
                staa    1,x
                ldaa    db_off+2
                anda    cg_v+2
                oraa    cg_v+6
                staa    2,x
                ldaa    db_off+3
                anda    cg_v+3
                oraa    cg_v+7
                staa    3,x
                ldab    db_von
                abx
                ldaa    db_on
                anda    cg_v
                oraa    cg_v+4
                staa    0,x
                ldaa    db_on+1
                anda    cg_v+1
                oraa    cg_v+5
                staa    1,x
                ldaa    db_on+2
                anda    cg_v+2
                oraa    cg_v+6
                staa    2,x
                ldaa    db_on+3
                anda    cg_v+3
                oraa    cg_v+7
                staa    3,x
                ldd     cg_a
                addd    #8
                std     cg_a
                ldd     cg_d
                addd    #4
                std     cg_d
                dec     cf_k
                beq     db_lines
                jmp     db_g1
db_lines:       ldd     rd_s            ; the lines: from the top with its
                std     cf_t            ; ... dash; then from each turn
                ldab    pl_sz           ; ... with the other (at most two:
                decb                    ; ... at (top row mod 16) + 1, and
                ldaa    #3              ; ... 16 on)
                mul
                addb    cp_nnb
                subb    #2
                aslb
                aslb
                ldx     #bs_tt
                abx
                ldd     0,x
                std     cf_to
                ldd     2,x
                std     cf_tn
                ldaa    cf_r+1          ; (the top line's row)
                staa    db_v
                anda    #DASH_LEN
                staa    db_top
                clrb
                jsr     db_run
                ldab    db_v
                andb    #DASH_LEN-1
                incb
                cmpb    db_rows2
                bcc     db_r0
                pshb
                ldaa    db_top
                eora    #DASH_LEN
                jsr     db_run1
                pulb
                addb    #DASH_LEN
                cmpb    db_rows2
                bcc     db_r0
                ldaa    db_top
                jsr     db_run1
db_r0:          rts
; db_run: from line B with the top's dash (db_top); db_run1: with A's
db_run:         ldaa    db_top
db_run1:        stab    cf_k            ; (its entry)
                ldx     cf_to
                tsta
                beq     dr_f1
                ldx     cf_tn
dr_f1:          psha
                aslb
                abx
                ldx     0,x
                stx     cs_jmp+1
                pula
                ldab    cf_k            ; (the buffer there: its art row)
                lsrb
                aslb
                aslb
                tsta
                beq     dr_f2
                addb    db_von
dr_f2:          clra
                addd    cr_buf
                subd    #1
                std     cs_s
                ldab    cf_k            ; (X there: 6 rows on before each
                clra                    ; ... of lines 8, 14, 20)
                cmpb    #8
                bcs     dr_f3
                inca
                cmpb    #14
                bcs     dr_f3
                inca
                cmpb    #20
                bcs     dr_f3
                inca
dr_f3:          ldab    #6*ROW_BYTES
                mul
                addd    cf_t
                std     cg_t
                ldx     cg_t
                jmp     cs_run
db_b1:          ldab    cp_nc           ; each line: the road, the car laid
                jsr     road4           ; ... in, stored
                ldx     cg_a
                ldaa    cp_r
                anda    0,x
                oraa    4,x
                staa    cp_r
                ldaa    cp_r+1
                anda    1,x
                oraa    5,x
                staa    cp_r+1
                ldaa    cp_r+2
                anda    2,x
                oraa    6,x
                staa    cp_r+2
                ldaa    cp_r+3
                anda    3,x
                oraa    7,x
                staa    cp_r+3
                ldx     rd_s
                ldab    cp_nnb
                jsr     put4
                jsr     next_line
                inc     cf_v            ; (its art row every second line)
                ldaa    cf_v
                lsra
                bcs     db_f2
                ldd     cg_a
                addd    #8
                std     cg_a
db_f2:          inc     cf_l
                ldaa    cf_l
                cmpa    r_l1
                bcs     db_b1
                rts

; draw_one: X = a car shown (ob_p): the player's in the air line by
; line; else fast if all of it's on the screen and one pattern lies
; under its lines, else its place built line by line (comp, the cars
; there laid in)
draw_one:       ldaa    O_DST,x
                cmpa    #9
                beq     do_f0
                jmp     draw_big
do_f0:          ldaa    O_Y,x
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
                clr     cf_k2           ; (one pattern under it, so far)
                ldaa    0,x
                staa    rd_p
                ldab    cp_end          ; (the bottom line's: the same?)
                subb    cp_l
                decb
                pshx
                abx
                cmpa    0,x
                pulx
                beq     cf_f0b
                jsr     cf_two          ; (two: the second from line cf_k2,
                bcc     cf_f0b          ; ... dashless; else line by line)
                rts
cf_f0b:         ldaa    rd_p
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
                tst     cf_k2           ; (a second pattern below a line:
                bne     cf_lower        ; ... from there, its rows)
                clc
                rts
; cf_two: X = the car's top line's ring byte, A its pattern, B the lines
; less 1: carry clear if just one more pattern starts below (at line
; cf_k2, all the way down) and it has no dash (the narrow paths): cf_pb
cf_two:         stab    cg_w
                ldab    #1
ct_b1:          pshx                    ; (the first line not A)
                abx
                cmpa    0,x
                pulx
                bne     ct_f1
                incb
                cmpb    cg_w
                bls     ct_b1
                sec                     ; (none? can't be)
                rts
ct_f1:          stab    cf_k2
                pshx
                abx
                ldaa    0,x             ; (B: down to the bottom?)
                pulx
                staa    cf_pb
                ldab    cg_w
                abx
                cmpa    0,x
                bne     ct_no
                ldab    cf_pb           ; (dashless, or its dash not among the
                aslb                    ; ... car's bytes?)
                ldx     #pat_dash
                abx
                ldaa    0,x
                cmpa    #$FF
                beq     ct_ok
                suba    cp_nc
                cmpa    cp_nnb
                bcs     ct_no
ct_ok:          clc
                rts
ct_no:          clr     cf_k2
                sec
                rts
; cf_lower: the car's lines from cf_k2 down over the second pattern
; (cf_pb): its rows there built (cf_bt), stored; the crash test, the
; first pattern's rows above, the second's below
cf_lower:       ldab    cf_pb           ; (B's road bytes under it)
                ldaa    #PF_BYTES
                mul
                addd    #pat_all
                addb    cp_nc
                adca    #0
                std     cg_t
                ldx     cg_t
                ldd     0,x
                std     cf_rb
                ldaa    2,x
                staa    cf_rb+2
                ldaa    cf_k2           ; (its first art row there)
                lsra
                staa    cf_kr
                ldab    #9
                mul
                addd    cp_shb
                std     cf_t2
                ldab    cf_kr
                ldaa    #3
                mul
                addd    #cf_bt
                std     cf_d2
                ldaa    #CAR_ROWS
                suba    cf_kr
                staa    cg_w
                clr     cp_hit
cl_b4:          ldx     cf_t2           ; (each row: B AND mask OR car;
                ldaa    cf_rb           ; ... the test: B AND body)
                anda    6,x
                oraa    cp_hit
                staa    cp_hit
                ldaa    cf_rb+1
                anda    7,x
                oraa    cp_hit
                staa    cp_hit
                ldaa    cf_rb+2
                anda    8,x
                oraa    cp_hit
                staa    cp_hit
                ldaa    cf_rb
                anda    0,x
                oraa    3,x
                staa    cg_v
                ldaa    cf_rb+1
                anda    1,x
                oraa    4,x
                staa    cg_v+1
                ldaa    cf_rb+2
                anda    2,x
                oraa    5,x
                ldx     cf_d2
                staa    2,x
                ldd     cg_v
                std     0,x
                ldd     cf_d2
                addd    #3
                std     cf_d2
                ldd     cf_t2
                addd    #9
                std     cf_t2
                dec     cg_w
                bne     cl_b4
                ldx     cp_shb          ; (A's rows above: the test, A's road
                ldaa    cf_k2           ; ... dash off: a dash is never
                inca                    ; ... blue)
                lsra
                beq     cl_f2
                staa    cg_w
cl_b5:          ldaa    cf_rn
                anda    6,x
                oraa    cp_hit
                staa    cp_hit
                ldaa    cf_rn+1
                anda    7,x
                oraa    cp_hit
                staa    cp_hit
                ldaa    cf_rn+2
                anda    8,x
                oraa    cp_hit
                staa    cp_hit
                ldab    #9
                abx
                dec     cg_w
                bne     cl_b5
cl_f2:          ldx     cf_to           ; (stored: the dashless code from
                ldab    cf_k2           ; ... line cf_k2)
                aslb
                abx
                ldx     0,x
                stx     cs_jmp+1
                ldab    cf_kr
                ldaa    #3
                mul
                addd    #cf_bt-1
                std     cs_s
                ldab    cf_k2           ; (X: 7 rows on from line 8)
                cmpb    #8
                bcs     cl_f3a
                ldd     cf_t
                addd    #7*ROW_BYTES
                bra     cl_f3
cl_f3a:         ldd     cf_t
cl_f3:          std     cg_t
                ldx     cg_t
                jsr     cs_run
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
                beq     cg_n1a          ; ... its shift), object
                ldaa    O_DST,x         ; (not the player's in the air)
                cmpa    #9
                beq     cg_b1a
cg_n1a:         jmp     cg_n1
cg_b1a:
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

; ---------------------------------------------------------------- the game
; The score (6 BCD digits, wrapping at a million) and the high score, the
; player's cars in reserve (three cars: one driving, two in reserve; one
; more every 5,000 points), the seasons, each ending at a gas pump: the
; road slows to a stop with the pump beside the car, the car drives over,
; the tank fills, and the bonus is counted (100 a car destroyed in the
; first season, 200 in the second ..., 500 from the fifth on; and, unannounced,
; 5,000 for a season with no car destroyed and no crash).
; Points: 10 a bump (a new one), 100 an enemy destroyed (into the bank or
; the water after the player hit it, or landed on).
EXTRA_EVERY     equ     $5000           ; (BCD, 4 digits)
SECRET_BONUS    equ     $5000
TOUCH_T         equ     60              ; updates a bumped enemy's crash is
                                        ; ... the player's
STOP_LINE       equ     84              ; the car's top line at the pump (the
                                        ; ... pump: the screen's middle)
PUMP_OFF        equ     191-19-STOP_LINE ; (the stop: base = pump_row less
                                        ; ... this: the pump's row 19 there)
CENTER_X        equ     (PF_BYTES*4-W_PLAYER)/2
PUMP_X          equ     12              ; ... its x (just off the bank)
SQ_PLAY         equ     0               ; the sequence: playing,
SQ_STOP         equ     1               ; ... stopping at the pump,
SQ_FILL         equ     2               ; ... filling,
SQ_BONUS        equ     3               ; ... the bonus counted,
SQ_DONE         equ     4               ; ... a moment, then on
SQ_OVER         equ     5               ; ... game over,
SQ_LEAVE        equ     6               ; ... driven back to the middle,
SQ_READY        equ     7               ; ... PLAYER ONE: a fresh car, all
                                        ; ... still a moment

; gm_new: a new game
gm_new:         clr     gm_lost
                ldd     #0
                std     gm_score
                staa    gm_score+2
                std     gm_next
                ldd     #EXTRA_EVERY
                staa    gm_next+1
                stab    gm_next+2
                ldaa    #2
                staa    gm_res
                clr     gm_season
                clr     gm_died
                clr     en_kills
                clr     sq_st
                ldd     #0
                std     pump_row
                jsr     gm_status
                jsr     msg_clear
                ldaa    #ROAD_SPD
                jmp     set_spd

; add_score: D = points (4 BCD digits) added; the high score, an extra
; car each 5,000 (uses A, B)
add_score:      tst     gm_lost         ; (the last car crashed: no more)
                beq     as_go
                rts
as_go:          staa    as_h
                tba
                adda    gm_score+2
                daa
                staa    gm_score+2
                ldaa    as_h
                adca    gm_score+1
                daa
                staa    gm_score+1
                ldaa    gm_score
                adca    #0
                daa
                staa    gm_score
                ldaa    #1
                staa    gm_dirty
                ldaa    gm_score+2      ; (a new high score?)
                suba    gm_high+2
                ldaa    gm_score+1
                sbca    gm_high+1
                ldaa    gm_score
                sbca    gm_high
                bcs     as_f1
                ldd     gm_score
                std     gm_high
                ldaa    gm_score+2
                staa    gm_high+2
                ldaa    #1              ; (to be saved at the game's end)
                staa    hi_new
as_f1:          ldaa    gm_score+2      ; (5,000 more: a car)
                suba    gm_next+2
                ldaa    gm_score+1
                sbca    gm_next+1
                ldaa    gm_score
                sbca    gm_next
                bcs     as_r
                ldaa    gm_res          ; (at most 9 in reserve)
                cmpa    #9
                bcc     as_f1a
                inc     gm_res
                inc     gm_rdirty
as_f1a:
                ldaa    gm_next+2
                adda    #EXTRA_EVERY&$FF
                daa
                staa    gm_next+2
                ldaa    gm_next+1
                adca    #EXTRA_EVERY>>8
                daa
                staa    gm_next+1
                ldaa    gm_next
                adca    #0
                daa
                staa    gm_next
                bcc     as_f2
                ldaa    #$FF            ; (past a million: no more)
                staa    gm_next
as_f2:          ldx     #snd_extra
                ldaa    #3
                jmp     snd_play
as_r:           rts

; gm_frame: the status column kept up (the score, the reserve)
gm_frame:       tst     gm_dirty
                beq     gf_f1
                clr     gm_dirty
                ldaa    #ST_INK
                staa    txt_col
                ldx     #TXT_AT(12,PF_BYTES+1)
                ldd     #gm_score
                jsr     bcd2
                ldx     #TXT_AT(36,PF_BYTES+1)
                ldd     #gm_high
                jsr     bcd2
gf_f1:          tst     gm_rdirty
                beq     gf_r
                clr     gm_rdirty
                jmp     res_draw
gf_r:           rts

; bcd2: X = screen, D = 3 BCD bytes: 6 digits, double height
bcd2:           std     b2_p
                ldaa    #3
                staa    b2_n
b2_b1:          stx     b2_x
                ldx     b2_p
                ldaa    0,x
                inx
                stx     b2_p
                psha
                lsra
                lsra
                lsra
                lsra
                adda    #'0'
                ldx     b2_x
                jsr     txt_char2
                pula
                anda    #15
                adda    #'0'
                jsr     txt_char2
                dec     b2_n
                bne     b2_b1
                rts

; res_draw: the cars in reserve: a little red car, and how many
res_draw:       ldx     #TXT_AT(55,PF_BYTES+1)
                ldab    #14
                stab    as_h
                ldd     #mini_car
                std     b2_p
rd_b1:          stx     b2_x            ; (the car: 2 bytes a line, each
                ldx     b2_p            ; ... art row two lines)
                ldd     0,x
                ldx     b2_x
                std     0,x
                ldab    as_h
                lsrb
                bcc     rd_f1
                ldd     b2_p
                addd    #2
                std     b2_p
rd_f1:          ldab    #ROW_BYTES
                abx
                dec     as_h
                bne     rd_b1
                ldaa    #ST_INK
                staa    txt_col
                ldaa    gm_res          ; (one digit: at most 9)
                cmpa    #9
                bls     rd_f3
                ldaa    #9
rd_f3:          adda    #'0'
                ldx     #TXT_AT(60,PF_BYTES+3)  ; (right of the car)
                jsr     txt_char
                ldaa    #' '            ; (where a second digit was)
                jmp     txt_char
mini_car:
                fcb     $57,$D5
                fcb     $5F,$F5
                fcb     $6E,$B9
                fcb     $5F,$F5
                fcb     $5F,$F5
                fcb     $6E,$B9
                fcb     $5F,$F5

; gm_status: the column's labels and numbers
gm_status:      ldaa    #ST_INK
                staa    txt_col
                ldx     #TXT_AT(4,PF_BYTES+2)
                ldd     #s_score
                jsr     txt_str
                ldx     #TXT_AT(28,PF_BYTES+2)
                ldd     #s_high
                jsr     txt_str
                ldx     #TXT_AT(78,PF_BYTES+1)
                ldd     #s_season
                jsr     txt_str
                jsr     season_draw
                ldaa    #1
                staa    gm_dirty
                staa    gm_rdirty
                rts
; season_draw: the season's number (two digits), and its colors: summer
; (the even seasons from 0) the VDG's first color set (green, yellow,
; blue, red), winter the second (buff, cyan, magenta, orange)
season_draw:    sei                     ; (the sound's interrupt writes the
                ldaa    vdg_shadow      ; ... VDG too)
                anda    #~VDG_CSS&$FF
                ldab    gm_season
                bitb    #1
                beq     sd_f0
                oraa    #VDG_CSS
sd_f0:          staa    vdg_shadow
                staa    VDG
                cli
                andb    #1
                stab    w_ice
                ldaa    #ST_INK
                staa    txt_col
                ldx     #TXT_AT(94,PF_BYTES+1)
                ldd     #s_summer
                tst     w_ice
                beq     sd_f0a
                ldd     #s_winter
sd_f0a:         jsr     txt_str
                ldaa    #ST_INK
                staa    txt_col
                ldab    gm_season
                incb
                clra
sd_b1:          cmpb    #10             ; (to BCD)
                bcs     sd_f1
                subb    #10
                adda    #$10
                bra     sd_b1
sd_f1:          aba
                staa    b2_n
                lsra
                lsra
                lsra
                lsra
                adda    #'0'
                ldx     #TXT_AT(86,PF_BYTES+3)
                jsr     txt_char
                ldaa    b2_n
                anda    #15
                adda    #'0'
                jmp     txt_char
s_score:        fcc     "SCORE"
                fcb     0
s_high:         fcc     "HIGH"
                fcb     0
s_season:       fcc     "SEASON"
                fcb     0
s_summer:       fcc     "SUMMER"
                fcb     0
s_winter:       fcc     "WINTER"
                fcb     0

; msg_clear: the column's message place (lines 128-191) blank
msg_clear:      ldx     #TXT_AT(128,PF_BYTES+1)
                ldab    #64
mc_b1:          ldaa    #ST_BG
                staa    0,x
                staa    1,x
                staa    2,x
                staa    3,x
                staa    4,x
                staa    5,x
                staa    6,x
                pshb
                ldab    #ROW_BYTES
                abx
                pulb
                decb
                bne     mc_b1
                rts

; warn: the road the player's on out ahead (water under him within
; WARN_ROWS, two seconds: a section starting there, from the boundary
; queue): three quick beeps (once a section), and the sign flashing in
; the column while it is
WARN_ROWS       equ     240
warn:           ldaa    rd_next         ; (looked at every second update)
                anda    #2
                beq     wr_s0
                clr     wr_on
                ldx     #objs
                ldaa    O_ST,x
                cmpa    #ST_LIVE
                bne     wr_s0
                tst     sq_st
                beq     wr_go
wr_s0:          jmp     wr_sign
wr_go:
                ldaa    O_W,x           ; (his byte, his row: his middle)
                lsra
                adda    O_X,x
                lsra
                lsra
                staa    wr_b
                ldab    O_Y,x
                subb    #YOFF-CAR_H/2
                stab    wr_t
                ldd     rd_base
                addd    #LINES-1
                subb    wr_t
                sbca    #0
                std     wr_row
                ldaa    #$FF            ; (the nearest out: none yet)
                staa    wr_best
                clr     wr_q
wr_b1:          ldab    wr_q            ; each boundary ahead in reach
                ldx     #bq
                abx
                ldd     0,x
                subd    wr_row
                bls     wr_nx           ; (behind him)
                tsta
                bne     wr_nx
                cmpb    #WARN_ROWS
                bhi     wr_nx
                stab    wr_t
                ldd     0,x             ; (its pattern: water under him?)
                std     wr_cand
                jsr     ring_at
                ldab    0,x
                ldaa    #PF_BYTES
                mul
                addd    #pat_all
                addb    wr_b
                adca    #0
                std     cg_t
                ldx     cg_t
                ldaa    0,x
                cmpa    #B
                bne     wr_nx
                ldaa    wr_t            ; (out: the nearest kept)
                cmpa    wr_best
                bcc     wr_nx
                staa    wr_best
                ldd     wr_cand
                std     wr_hit
wr_nx:          ldab    wr_q
                addb    #2
                stab    wr_q
                cmpb    #BQ_LEN*2
                bne     wr_b1
                ldaa    wr_best         ; (any?)
                cmpa    #$FF
                beq     wr_sign
                com     wr_on
                ldd     wr_hit          ; (a new one: the beeps)
                subd    wr_last
                beq     wr_sign
                ldd     wr_hit
                std     wr_last
                ldx     #snd_warn
                ldaa    #3
                jsr     snd_play
wr_sign:        clrb                    ; the sign: shown (flashing) or not
                tst     wr_on
                beq     ws_f1
                ldab    rd_next
                andb    #8
ws_f1:          cmpb    wr_shown
                beq     ws_r
                stab    wr_shown
                ldx     #TXT_AT(104,PF_BYTES+2)
                stx     b2_x
                ldx     #sign
                stx     b2_p
                ldaa    #24
                staa    as_h
ws_b1:          ldx     b2_p
                ldaa    0,x
                ldab    1,x
                std     cg_v
                ldaa    2,x
                tst     wr_shown
                bne     ws_f2
                ldd     #ST_BG*257      ; (hidden: the column's color)
                std     cg_v
                ldaa    #ST_BG
ws_f2:          ldx     b2_x
                staa    2,x
                ldd     cg_v
                std     0,x
                ldab    #ROW_BYTES
                abx
                stx     b2_x
                ldaa    as_h            ; (each art row two lines: on after
                lsra                    ; ... the second)
                bcc     ws_f3
                ldd     b2_p
                addd    #3
                std     b2_p
ws_f3:          dec     as_h
                bne     ws_b1
ws_r:           rts
; the sign: an exclamation point outlined in yellow (12 rows, 3 bytes)
sign:
                fcb     $55,$5F,$F5
                fcb     $55,$7A,$AD
                fcb     $55,$7A,$AD
                fcb     $55,$7A,$AD
                fcb     $55,$7A,$AD
                fcb     $55,$5E,$B5
                fcb     $55,$5E,$B5
                fcb     $55,$57,$D5
                fcb     $55,$55,$55
                fcb     $55,$5F,$F5
                fcb     $55,$5E,$B5
                fcb     $55,$5F,$F5
snd_warn:       BEEP    1,420           ; (three quick high beeps)
                fcb     1,SND_REST
                fdb     FRAME_CYCLES,0
                BEEP    1,420
                fcb     1,SND_REST
                fdb     FRAME_CYCLES,0
                BEEP    1,420
                fcb     0

; alert_col: the text's color for an alert (CRASH, GAME OVER ...): blue
; in summer, in winter the ink (orange: magenta's hard to read there);
; alert_byte: A = that color
alert_col:      bsr     alert_byte
                staa    txt_col
                rts
alert_byte:     ldaa    #ST_ALERT
                tst     w_ice
                beq     ab_r
                ldaa    #ST_INK
ab_r:           rts

; ---- the high score
; In BUMPER.HI on the SD card: "BJ", the score (3 BCD bytes), a checksum
; (the sum of the five), as the other games keep theirs.  Read at start,
; written when a game ends with a new record, through the MCX32-SD BIOS's
; data-file calls; a missing or bad file is 0, card errors are ignored.
hi_pb:          ldx     #ovl_pb         ; (the parameter block: zeros, then
                ldab    #PB_SIZE        ; ... the name, A = access | file)
hp_b1:          clr     0,x
                inx
                decb
                bne     hp_b1
                staa    ovl_pb+PB_MODE
                ldd     #s_hifile
                std     ovl_pb+PB_NAME
                ldaa    #S_HIFILE_LEN
                staa    ovl_pb+PB_NLEN
                ldd     #hi_buf
                std     ovl_pb+PB_BUF
                ldd     #HI_SIZE
                std     ovl_pb+PB_LEN
                rts
hi_bios:        clra                    ; (B = the function)
                ldx     #ovl_pb
                jmp     MCX_BIOS
hi_load:        ldaa    #HI_FILE        ; (closed first, as BASIC does)
                jsr     hi_pb
                ldab    #BIOS_CLOSE
                jsr     hi_bios
                ldaa    #PB_IN|HI_FILE
                jsr     hi_pb
                ldab    #BIOS_OPEN
                jsr     hi_bios
                bcs     hl_r            ; (none yet: 0)
                ldab    #BIOS_READ
                jsr     hi_bios
                ldaa    #HI_FILE
                staa    ovl_pb+PB_MODE
                ldab    #BIOS_CLOSE
                jsr     hi_bios
                ldd     hi_buf          ; (ours, and whole?)
                subd    #'B'*256+'J'
                bne     hl_r
                bsr     hi_sum
                cmpa    hi_buf+5
                bne     hl_r
                ldd     hi_buf+2
                std     gm_high
                ldaa    hi_buf+4
                staa    gm_high+2
hl_r:           rts
hi_sum:         ldx     #hi_buf         ; (A = the sum of the first five)
                clra
                ldab    #5
hs_b1:          adda    0,x
                inx
                decb
                bne     hs_b1
                rts
hi_save:        ldd     #'B'*256+'J'
                std     hi_buf
                ldd     gm_high
                std     hi_buf+2
                ldaa    gm_high+2
                staa    hi_buf+4
                bsr     hi_sum
                staa    hi_buf+5
                ldaa    #HI_FILE
                jsr     hi_pb
                ldab    #BIOS_CLOSE
                jsr     hi_bios
                ldaa    #PB_OUT|HI_FILE ; (made if it's new)
                jsr     hi_pb
                ldab    #BIOS_OPEN
                jsr     hi_bios
                bcs     hv_r
                ldab    #BIOS_WRITE
                jsr     hi_bios
                ldaa    #PB_OUT|HI_FILE ; (an output file's close)
                staa    ovl_pb+PB_MODE
                ldab    #BIOS_CLOSE
                jsr     hi_bios
hv_r:           rts
s_hifile:       fcc     "BUMPER.HI"
S_HIFILE_LEN    equ     *-s_hifile

; credit: X = an enemy destroyed by the player: 100, counted
credit:         inc     en_kills
                pshx
                ldd     #$0100
                jsr     add_score
                pulx
                rts

; player_lost: the player's car crashed: a season's perfect bonus lost;
; a car from reserve (pl_new), or the game's over
player_lost:    ldaa    #1
                staa    gm_died
                tst     gm_res
                beq     pll_over
                dec     gm_res
                inc     gm_rdirty
                jsr     msg_clear
                jmp     ready_go
pll_over:       ldaa    #SQ_OVER
                staa    sq_st
                tst     hi_new          ; (a new record: saved)
                beq     pll_f1
                clr     hi_new
                jsr     hi_save
pll_f1:
                jsr     msg_clear
                jsr     alert_col
                ldx     #TXT_AT(140,PF_BYTES+2)
                ldd     #s_game
                jsr     txt_str2
                ldx     #TXT_AT(154,PF_BYTES+2)
                ldd     #s_over
                jmp     txt_str2
s_game:         fcc     "GAME"
                fcb     0
s_over:         fcc     "OVER"
                fcb     0

; sequence: the season's end at the pump (and the game over's wait)
sequence:       ldab    sq_st           ; (by the state)
                aslb
                ldx     #sq_tab
                abx
                ldx     0,x
                jmp     0,x
sq_tab:         fdb     sq_play, sq_stop, sq_fill, sq_bonus, sq_done, sq_over, sq_leave
                fdb     sq_ready
sq_play:        ldd     pump_row        ; playing: the pump near? (its
                beq     sq_r            ; ... stop: base pump_row - 22,
                subd    #PUMP_OFF+16    ; ... slowing from 16 rows before)
                subd    rd_base
                bgt     sq_r
                ldaa    #SQ_STOP
                staa    sq_st
sq_r:           rts
sq_stop:        ldd     pump_row        ; stopping: rows left to the stop
                subd    #PUMP_OFF
                subd    rd_base
                ble     sq_stopped
                cmpb    #16             ; (slowing: a quarter of them, at
                bcc     sq_f0           ; ... least 1, at most the road's)
                lsrb
                lsrb
                bne     sq_f0a
                incb
                bra     sq_f0a
sq_f0:          ldab    #ROAD_SPD
sq_f0a:         tba
                cmpa    rd_spd
                beq     sq_r
                jmp     set_spd
sq_stopped:     tst     rd_spd
                beq     sq_f0b
                clra
                jsr     set_spd
sq_f0b:         ldx     #objs           ; (and the car there?)
                ldaa    O_X,x
                cmpa    #PUMP_X
                bne     sq_r
                ldaa    O_Y,x
                cmpa    #STOP_LINE+YOFF
                bne     sq_r
                tst     pl_jt
                bne     sq_r
                ldaa    #SQ_FILL        ; (there: filling)
                staa    sq_st
                clr     sq_t
                jsr     msg_clear
                ldaa    #ST_INK
                staa    txt_col
                ldx     #TXT_AT(130,PF_BYTES+2)
                ldd     #s_fuel
                jsr     txt_str
                ldx     #snd_fill
                ldaa    #2
                jmp     snd_play
sq_fill:        inc     sq_t            ; filling: the gauge, a byte every
                ldab    sq_t            ; ... 8 updates (6 bytes)
                andb    #7
                bne     sq_r
                ldab    sq_t
                lsrb
                lsrb
                lsrb
                decb
                cmpb    #6
                bcc     sq_f1a
                addb    #PF_BYTES+1
                ldx     #TXT_AT(138,0)
                abx
                jsr     alert_byte
                ldab    #5
sq_b1:          staa    0,x
                pshb
                ldab    #ROW_BYTES
                abx
                pulb
                decb
                bne     sq_b1
                rts
sq_f1a:         ldaa    #SQ_BONUS       ; (full: the bonus)
                staa    sq_st
                ldaa    en_kills
                staa    sq_k
                clr     sq_t
                ldaa    #ST_INK
                staa    txt_col
                ldx     #TXT_AT(152,PF_BYTES+2)
                ldd     #s_bonus
                jsr     txt_str
                jmp     sq_cars
sq_bonus:       inc     sq_t            ; counting: a car every 6 updates
                ldaa    sq_t
                cmpa    #6
                bcs     sq_r2
                clr     sq_t
                tst     sq_k
                beq     sq_f2a
                dec     sq_k
                ldab    gm_season       ; (100 a car the first season, 200
                incb                    ; ... the second ...; 500 from the
                                        ; ... fifth on)
                cmpb    #5
                bls     sq_f2d
                ldab    #5
sq_f2d:
                clra
sq_b2:          cmpb    #10
                bcs     sq_f2b
                subb    #10
                adda    #$10
                bra     sq_b2
sq_f2b:         aba
                clrb
                jsr     add_score
                ldx     #snd_tick
                ldaa    #2
                jsr     snd_play
sq_cars:        ldaa    #ST_INK
                staa    txt_col
                ldx     #TXT_AT(162,PF_BYTES+1)
                ldd     #s_cars
                jsr     txt_str
                ldaa    sq_k            ; (the cars left to count)
                clrb
sq_b3:          cmpa    #10
                bcs     sq_f2c
                suba    #10
                addb    #$10
                bra     sq_b3
sq_f2c:         aba
                tab
                lsra
                lsra
                lsra
                lsra
                adda    #'0'
                pshb
                jsr     txt_char
                pulb
                andb    #15
                tba
                adda    #'0'
                jmp     txt_char
sq_r2:          rts
sq_f2a:         ldaa    #SQ_DONE        ; (counted: and the secret?)
                staa    sq_st
                ldaa    #60
                staa    sq_t
                tst     en_kills
                bne     sq_r2
                tst     gm_died
                bne     sq_r2
                ldd     #SECRET_BONUS
                jsr     add_score
                jsr     alert_col
                ldx     #TXT_AT(174,PF_BYTES+1)
                ldd     #s_secret
                jsr     txt_str
                ldx     #TXT_AT(182,PF_BYTES+2)
                ldd     #s_5000
                jsr     txt_str
                ldaa    #90
                staa    sq_t
                ldx     #snd_extra
                ldaa    #3
                jmp     snd_play
sq_done:        dec     sq_t            ; a moment, then the next season
                bne     sq_r2
                ldaa    #SQ_LEAVE       ; (driven back to the middle first)
                staa    sq_st
                inc     gm_season
                clr     en_kills
                clr     gm_died
                ldd     #0
                std     pump_row
                jsr     msg_clear
                jsr     season_draw
                ldaa    #ROAD_SPD
                jmp     set_spd
sq_leave:       ldx     #objs           ; back in the middle: his again
                ldaa    O_X,x
                cmpa    #CENTER_X
                bne     sl_r
                ldaa    O_Y,x
                cmpa    #Y_MAX-12
                bne     sl_r
                clr     sq_st
sl_r:           rts
sq_over:        ldab    joy             ; game over: SPACE (pressed anew)
                                        ; ... (read by pl_move)
                bitb    #J_FIRE         ; ... a new game
                bne     sq_f4a
                clr     pl_fk
                rts
sq_f4a:         tst     pl_fk
                bne     sl_r
                ldaa    #$FF            ; (that SPACE: not a jump too)
                staa    pl_fk
                jmp     restart
; ready_go: a fresh car for the player (on a road, not the water), PLAYER
; ONE on the road, a quick beep beep, all still a moment (sq_ready)
READY_T         equ     60              ; (updates: 2 s)
READY_ROW       equ     88              ; (the text's top line, its column)
READY_COL       equ     (PF_BYTES-10)/2
ready_go:       ldx     #objs
                jsr     pl_new
                jsr     spawn_x
                ldaa    #SQ_READY
                staa    sq_st
                ldaa    #READY_T
                staa    sq_t
                clra
                jsr     set_spd
                ldaa    #ST_INK
                staa    txt_col
                ldx     #TXT_AT(READY_ROW,READY_COL)
                ldd     #s_p1
                jsr     banner
                jsr     snd_stop        ; (the sound from a clean start)
                jmp     horn
; sq_ready: the pause over: the text's lines drawn anew (the road), every
; car drawn anew, the road on again
sq_ready:       dec     sq_t
                bne     sr_r
                ldab    #READY_ROW
                stab    sr_l
sr_b1:          ldab    sr_l
                jsr     row_line
                ldd     rd_r
                jsr     ring_at
                ldaa    0,x
                staa    rd_p
                jsr     draw_line
                inc     sr_l
                ldaa    sr_l
                cmpa    #READY_ROW+10
                bcs     sr_b1
                ldx     #objs           ; (every car drawn anew)
sr_b2:          ldaa    #$FF
                staa    O_RD,x
                ldab    #OB_SIZE
                abx
                cpx     #objs_end
                bne     sr_b2
                clr     sq_st
                ldx     #objs
                ldaa    #30             ; (safe a second, from now)
                staa    O_SAFE,x
                ldaa    #ROAD_SPD
                jmp     set_spd
sr_r:           rts
; spawn_x: X = the player's car: its x on a road at its line (the wide
; road's middle, or a path's)
spawn_x:        ldab    O_Y,x
                subb    #YOFF-CAR_H/2
                jsr     pat_line
                ldab    #PF_BYTES
                mul
                addd    #pat_all
                std     cg_t
                ldaa    #4
                staa    cg_w
                ldx     #spawn_t
sx_b1:          stx     cg_d
                ldab    0,x             ; (this x: its middle's byte green?)
                addb    #W_PLAYER/2
                lsrb
                lsrb
                ldx     cg_t
                abx
                ldaa    0,x
                ldx     cg_d
                tsta
                beq     sx_ok
                inx
                dec     cg_w
                bne     sx_b1
                ldx     #spawn_t        ; (none: the middle)
sx_ok:          ldaa    0,x
                ldx     #objs
                clrb
                std     O_X,x
                rts
spawn_t:        fcb     (PF_BYTES*4-W_PLAYER)/2, 46-W_PLAYER/2, 16-W_PLAYER/2, 76-W_PLAYER/2
; banner: X = the screen, D = a string: its letters (double height) laid
; over what's there, no box around them (the road shows between)
banner:         std     bn_s
                stx     bn_x
bn_b1:          ldx     bn_s
                ldaa    0,x
                beq     bn_r
                inx
                stx     bn_s
                suba    #32             ; (its glyph: 5 rows, a byte each)
                ldab    #5
                mul
                addd    #font
                std     bn_g
                ldaa    #5
                staa    bn_k
                ldx     bn_x
                stx     bn_y
bn_b2:          ldx     bn_g            ; (each row, two lines: what's there
                ldaa    0,x             ; ... AND NOT the glyph OR the glyph
                inx                     ; ... in the ink)
                stx     bn_g
                staa    bn_m
                ldx     bn_y
                coma
                anda    0,x
                staa    bn_t
                ldaa    bn_m
                anda    #ST_INK
                oraa    bn_t
                staa    0,x
                ldaa    bn_m
                coma
                anda    ROW_BYTES,x
                staa    bn_t
                ldaa    bn_m
                anda    #ST_INK
                oraa    bn_t
                staa    ROW_BYTES,x
                ldab    #2*ROW_BYTES
                abx
                stx     bn_y
                dec     bn_k
                bne     bn_b2
                ldx     bn_x            ; (the next cell)
                inx
                stx     bn_x
                bra     bn_b1
bn_r:           rts
s_p1:           fcc     "PLAYER ONE"
                fcb     0
; horn: beep beep, each a dyad (G and B together: a car's horn), as
; Geode Runner's jingle plays its chord: two phase counters, the speaker
; taking each one's top bit in turn, 60 cycles a loop, the CPU wholly on
; it (all else is still in the pause).  In pieces of HN_CHUNK loops, the
; interrupts let in between (the frame tick catches up: a piece is well
; under the 32K cycles it can be late)
HN_G4           equ     1722            ; (phase steps: f * 65536 * 60 /
HN_B4           equ     2170            ; ... 894886)
HN_BEEP         equ     2000            ; (loops: 14,915 a second: 0.13 s)
HN_GAP          equ     1700
HN_CHUNK        equ     400
horn:           ldx     #horn_tab
hn_b1:          stx     hn_p
                ldd     4,x             ; (0 loops: the end)
                beq     hn_r
                std     hn_n
                ldd     0,x
                std     hn_i1
                ldd     2,x
                std     hn_i2
                ldd     #0
                std     hn_a1
                std     hn_a2
hn_b2:          ldd     hn_n            ; (a piece at a time)
                subd    #HN_CHUNK
                bcs     hn_f1
                std     hn_n
                ldx     #HN_CHUNK
                bsr     hn_run
                bra     hn_b2
hn_f1:          ldx     hn_n            ; (what's left)
                beq     hn_f2
                bsr     hn_run
hn_f2:          ldx     hn_p
                ldab    #6
                abx
                bra     hn_b1
hn_r:           ldaa    vdg_shadow      ; (the speaker as it was)
                staa    VDG
                rts
hn_run:         sei                     ; X = loops
                ldaa    vdg_shadow
                anda    #~VDG_SND&$FF
                staa    hn_v
hn_b3:          ldd     hn_a1           ; 5
                addd    hn_i1           ; 6
                std     hn_a1           ; 5
                anda    #VDG_SND        ; 2
                oraa    hn_v            ; 4
                staa    VDG             ; 4
                ldd     hn_a2           ; 5
                addd    hn_i2           ; 6
                std     hn_a2           ; 5
                anda    #VDG_SND        ; 2
                oraa    hn_v            ; 4
                staa    VDG             ; 4
                dex                     ; 3
                bne     hn_b3           ; 3
                cli
                rts
horn_tab:       fdb     HN_G4, HN_B4, HN_BEEP   ; beep
                fdb     0, 0, HN_GAP
                fdb     HN_G4, HN_B4, HN_BEEP   ; beep
                fdb     0, 0, 0

s_fuel:         fcc     "FUEL"
                fcb     0
s_bonus:        fcc     "BONUS"
                fcb     0
s_cars:         fcc     "CARS "
                fcb     0
s_secret:       fcc     "SECRET"
                fcb     0
s_5000:         fcc     "5000"
                fcb     0

; the sounds: the tank filling, a car counted, an extra car
snd_fill:       BEEP    6,1500
                BEEP    6,1340
                BEEP    6,1190
                BEEP    6,1000
                BEEP    12,890
                fcb     0
snd_crash:      fcb     14,SND_NOISE    ; (the player's car: a long burst)
                fdb     2000,60
                fcb     0
snd_boom:       fcb     7,SND_NOISE     ; (an enemy's)
                fdb     1600,80
                fcb     0
; thump: a low thump (a bump), below every other sound
thump:          tst     th_t            ; (one thump, then none a moment:
                bne     th_r            ; ... the gap keeps bumps in a row
                ldaa    #8              ; ... from running into one tone)
                staa    th_t
                ldaa    #2              ; (and cut after one update of tone:
                staa    th_off          ; ... it starts at the next update)
                pshx
                ldx     #snd_thump
                ldaa    #1
                jsr     snd_play
                pulx
th_r:           rts
snd_thump:      BEEP    1,4000          ; (a low tone, 56 Hz, two updates: a
                fcb     0               ; ... thump)
snd_tick:       BEEP    1,700
                fcb     0
snd_extra:      BEEP    3,1000
                BEEP    3,890
                BEEP    3,750
                BEEP    3,1000
                BEEP    3,890
                BEEP    6,750
                fcb     0

; set_spd: the speed A (lines a move): the scan's reach patched, the speed
; shown
set_spd:
                staa    rd_spd
                rts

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
ga_b1:          ldd     rd_base         ; (GEN_AHEAD rows on: the warning
                addd    #GEN_AHEAD      ; ... looks that far)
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
NARROW_ROWS     equ     2700            ; the narrow paths' rows (~22 s)
NP_END          equ     1               ; the end's phases: the wide road,
                                        ; ... the pump's 7 sections, the
                                        ; ... wide road again
next_section:
                ldaa    rd_phase
                cmpa    #NP_END+8
                bls     ns_f0
                clr     rd_phase        ; (the next season)
                clra
ns_f0:          cmpa    #1              ; (the narrow paths: phase 1 till
                bne     ns_f0a          ; ... their rows are used)
                ldd     nr_left
                bgt     ns_narrow
                ldaa    #1
ns_f0a:         inc     rd_phase
                cmpa    #NP_END
                bne     ns_g1
                jmp     ns_end
ns_g1:          bcs     ns_f1
                cmpa    #NP_END+8
                bne     ns_g2
                jmp     ns_end2
ns_g2:
                suba    #NP_END+1       ; (the pump: its sections, the
                bne     ns_f2           ; ... first one's row kept)
                ldx     rd_gen
                stx     pump_row
ns_f2:          tab
                ldx     #pump_rows
                abx
                ldab    0,x
                adda    #P_PUMP
                jmp     ns_set
ns_f1:          ldd     #NARROW_ROWS    ; the open road (then the narrow
                std     nr_left         ; ... paths, so many rows)
                clr     nr_tog
                jsr     rnd             ; (14 x 256 + 0-1023 rows)
                anda    #3
                adda    #14
                staa    rd_left
                stab    rd_left+1
                ldaa    #P_WIDE
                staa    rd_sec
                rts
; the narrow paths: stretches (48-143 rows) between breaks (12-27 rows)
; in the paths: one path out (any), now and then two (one left open),
; rarely a chasm across them all; the breaks so staggered, irregular
ns_narrow:      com     nr_tog
                beq     ns_brk
                jsr     rnd             ; (a stretch)
                andb    #63
                addb    #48
                pshb
                jsr     rnd
                andb    #31
                pula
                aba
                tab
                ldaa    #P_PATHS
                bra     ns_nset
ns_brk:         jsr     rnd             ; (a break: 1 in 4 a dead end: one
                andb    #3              ; ... path out too long to jump: 200-
                bne     ns_brk1         ; ...263 rows)
                jsr     pick_path
ns_de:          addb    #P_BROKEN       ; (its length: 16 bits)
                stab    rd_sec
                jsr     rnd
                andb    #63
                clra
                addd    #200
                std     rd_left
                ldd     nr_left
                subd    rd_left
                std     nr_left
                rts
ns_brk1:        jsr     rnd             ; (else which)
                andb    #15
                beq     ns_ch           ; (1 in 16: the chasm)
                cmpb    #4
                bcs     ns_two          ; (3 in 16: two out)
                jsr     rnd             ; (else one out: left, middle, right)
                andb    #3
                cmpb    #3
                bne     ns_one
                clrb
ns_one:         addb    #P_BROKEN
                bra     ns_blen
ns_two:         decb                    ; (0-2: only middle, left, right)
                ldx     #only_t
                abx
                ldab    0,x
                bra     ns_blen
ns_ch:          ldab    #P_CHASM
ns_blen:        pshb                    ; (12-27 rows)
                jsr     rnd
                andb    #15
                addb    #12
                pula
ns_nset:        staa    rd_sec          ; (A: the pattern, B: the rows: off
                clra                    ; ... the budget)
                std     rd_left
                ldd     nr_left
                subd    rd_left
                std     nr_left
                rts
only_t:         fcb     P_BROKEN+3, P_ONLYL, P_ONLYR
; pick_path: B = a path for a dead end: 0 left, 1 middle, 2 right (evenly,
; the middle a little more: 6 in 16).  The generator moved on 4 first:
; each call only shifts it a bit, so right after "low bits 0" (a dead
; end) the next number's low bit was always 0: never the middle
pick_path:      jsr     rnd
                jsr     rnd
                jsr     rnd
                jsr     rnd
                andb    #15
                ldx     #pick_t
                abx
                ldab    0,x
                rts
pick_t:         fcb     0,1,2,0,1,2,0,1,2,0,1,2,0,1,2,1
ns_end:         ldaa    #P_END          ; (the end's wide road: 240 rows)
                staa    rd_sec
                ldd     #240
                std     rd_left
                rts
ns_end2:        ldaa    #P_END          ; (past the pump: 400)
                staa    rd_sec
                ldd     #400
                std     rd_left
                rts
ns_set:         staa    rd_sec          ; (A: the pattern, B: the length)
                clra
                std     rd_left
                rts

; rebase: the rows' numbers kept far from 65,536 (the dashes compare them
; unsigned: past the wrap they looped forever, ~9 minutes in): past
; $C000, every row number kept less $8000 (a multiple of 256: the ring's
; bytes and the dashes' turns as they were)
rebase:         ldaa    rd_base
                cmpa    #$C0
                bcs     rb_r
                ldd     rd_base
                subd    #$8000
                std     rd_base
                ldd     rd_gen
                subd    #$8000
                std     rd_gen
                ldd     wr_last
                subd    #$8000
                std     wr_last
                ldd     pump_row        ; (0: none)
                beq     rb_f1
                subd    #$8000
                std     pump_row
rb_f1:          ldx     #bq             ; (the sections' starts queued)
rb_b1:          ldd     0,x
                subd    #$8000
                std     0,x
                inx
                inx
                cpx     #bq+BQ_LEN*2
                bne     rb_b1
rb_r:           rts

; rnd: the next pseudo-random number in D (a 16-bit shift register)
rnd:                                    ; (xorshift 7, 9, 8: well mixed; the
                ldd     rd_seed         ; ... shift register before it gave
                std     xs_t            ; ... runs and droughts)
                ldaa    xs_t+1          ; x ^= x << 7: hi ^= lo >> 1, with
                lsra                    ; ... hi's bit 0 on top; lo ^= its
                ldab    xs_t            ; ... bit 0 on top
                lsrb
                bcc     rn_f0
                oraa    #$80
rn_f0:          eora    xs_t
                staa    xs_t
                ldab    xs_t+1
                lsrb
                ldab    xs_t+1
                bcc     rn_f1
                eorb    #$80
rn_f1:          stab    xs_t+1
                ldaa    xs_t            ; x ^= x >> 9
                lsra
                eora    xs_t+1
                staa    xs_t+1
                ldaa    xs_t            ; x ^= x << 8
                eora    xs_t+1
                staa    xs_t
                ldd     xs_t
                std     rd_seed
                rts

; scroll: the lines that changed.  First the dashes' ends, then the
; sections' starts (a line drawn anew has its dashes as its row has them,
; so a section's start overrides a dash's end on the same line).
scroll:
                ldaa    #$FF            ; (no lines drawn whole yet)
                staa    sc_lo
                clr     sc_hi
                jsr     dash_prot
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
                ldd     rd_base         ; (a new pattern: the line whole;
                addd    #LINES-1        ; ... the lines so drawn kept:
                subd    rd_r            ; ... sc_lo to sc_hi)
                cmpb    sc_lo
                bcc     sc_f1
                stab    sc_lo
sc_f1:          cmpb    sc_hi
                bls     sc_f2
                stab    sc_hi
sc_f2:          jsr     line_at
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
                bcs     ds_f0a
                rts
ds_f0a:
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
                stab    ds_l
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
ds_f3:          ldab    ds_l            ; (a car over the dash on these
                cmpb    pr_hi           ; ... lines: those lines left to its
                bcc     ds_f4           ; ... paint; quickly: outside all
                addb    rd_n            ; ... of theirs, no)
                cmpb    pr_lo
                bls     ds_f4
                staa    cg_v
                jsr     ds_hit
                bcc     ds_f3a
                jsr     ds_slow
                bra     ds_nb
ds_f3a:         ldaa    cg_v
ds_f4:          ldx     rd_s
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

; dash_prot: the cars drawn over the dash's byte (DASH_COL): their lines
; (pr_l0, pr_l1: the screen's), so the dashes leave them to the cars'
; paint (which draws them, road and dash and car, anyway): no moment with
; a car broken by a dash
DASH_COL        equ     11
dash_prot:      clr     pr_n
                ldaa    #$FF            ; (their lines' span: none yet)
                staa    pr_lo
                clr     pr_hi
                clr     vl_k
dp_b1:          ldab    vl_k
                cmpb    vl_n
                bcc     dp_r
                aslb
                ldx     #vl
                abx
                ldx     0,x
                tst     O_ON,x
                beq     dp_nx
                ldaa    O_OX,x
                lsra
                lsra
                cmpa    #DASH_COL
                bhi     dp_nx
                adda    O_NB,x
                cmpa    #DASH_COL
                bls     dp_nx
                ldab    pr_n
                stx     cg_t
                ldx     #pr_l
                abx
                abx
                pshx
                ldx     cg_t
                ldaa    O_OY,x
                suba    #YOFF
                bcc     dp_f1
                clra
dp_f1:          ldab    O_OY,x
                addb    O_OH,x
                subb    #YOFF
                pulx
                std     0,x
                cmpa    pr_lo
                bcc     dp_f2
                staa    pr_lo
dp_f2:          cmpb    pr_hi
                bls     dp_f3
                stab    pr_hi
dp_f3:          ldx     cg_t
                inc     pr_n
dp_nx:          inc     vl_k
                bra     dp_b1
dp_r:           rts
; ds_hit: carry set if lines ds_l to ds_l + rd_n - 1 meet a car's
ds_hit:         ldx     #pr_l
                ldab    pr_n
                stab    cg_w
dh_b1:          ldaa    ds_l
                cmpa    1,x             ; (from its last + 1 on: no)
                bcc     dh_nx
                adda    rd_n
                cmpa    0,x             ; (ending at its first or before: no)
                bhi     dh_y
dh_nx:          inx
                inx
                dec     cg_w
                bne     dh_b1
                clc
                rts
dh_y:           sec
                rts
; ds_slow: the dash stores line by line, but for the cars' lines (cg_v:
; the byte)
ds_slow:        ldx     rd_s
                stx     cg_d
dl_b1:          ldx     #pr_l           ; (this line a car's?)
                ldab    pr_n
                stab    cg_w
dl_b2:          ldaa    ds_l
                cmpa    0,x
                bcs     dl_n2
                cmpa    1,x
                bcs     dl_skip
dl_n2:          inx
                inx
                dec     cg_w
                bne     dl_b2
                ldx     cg_d
                ldaa    cg_v
                ldab    ds_c1
                abx
                staa    0,x
dl_skip:        ldd     cg_d
                addd    #ROW_BYTES
                std     cg_d
                inc     ds_l
                dec     rd_n
                bne     dl_b1
                rts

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
si_b1:          ldaa    #ST_BG          ; (the column's color)
                staa    0,x
                pshb
                ldab    #ROW_BYTES
                abx
                pulb
                decb
                bne     si_b1
                rts

; the line patterns (24 bytes each) and their dash columns (two bytes:
; $FF none)
P_WIDE          equ     0               ; the wide road between the banks
P_CHASM         equ     1               ; water all across
P_PATHS         equ     2               ; three narrow paths over the water
P_BROKEN        equ     3               ; the paths, some out: 3-6
P_PUMP          equ     8               ; the pump on the left bank: 8-14
P_ONLYL         equ     15              ; the paths: only the left open,
P_ONLYR         equ     16              ; ... only the right
P_END           equ     7               ; the wide road to the season's end
                                        ; ... (as P_WIDE; no enemies)
pat_all:
                fcb     B,B,EL,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,ER,B,B,B
                fcb     B,B,B,B,B,B,B,B,B,B,B,B,B,B,B,B,B,B,B,B,B,B,B,B
                fcb     B,B,G,G,G,G,B,B,B,G,G,G,G,G,B,B,B,G,G,G,G,B,B,B
                fcb     B,B,B,B,B,B,B,B,B,G,G,G,G,G,B,B,B,G,G,G,G,B,B,B
                fcb     B,B,G,G,G,G,B,B,B,B,B,B,B,B,B,B,B,G,G,G,G,B,B,B
                fcb     B,B,G,G,G,G,B,B,B,G,G,G,G,G,B,B,B,B,B,B,B,B,B,B
                fcb     B,B,B,B,B,B,B,B,B,G,G,G,G,G,B,B,B,B,B,B,B,B,B,B
                fcb     B,B,EL,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,ER,B,B,B
                fcb     $00,$00,$00,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,ER,B,B,B   ; pump: pad
                fcb     $0F,$FF,$F0,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,ER,B,B,B   ; ... base
                fcb     $0F,$FF,$F4,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,ER,B,B,B   ; ... nozzle
                fcb     $0F,$FF,$F0,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,ER,B,B,B   ; ... body
                fcb     $0D,$55,$70,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,ER,B,B,B   ; ... display
                fcb     $0F,$FF,$F0,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,ER,B,B,B   ; ... top
                fcb     $00,$00,$00,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,ER,B,B,B   ; ... pad
                fcb     B,B,G,G,G,G,B,B,B,B,B,B,B,B,B,B,B,B,B,B,B,B,B,B   ; only left
                fcb     B,B,B,B,B,B,B,B,B,B,B,B,B,B,B,B,B,G,G,G,G,B,B,B   ; only right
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
                fcb     11,11                   ; (the end's road: P_WIDE's)
                fcb     11,11,11,11,11,11,11,11,11,11,11,11,11,11 ; (the pump's)
                fcb     $FF,$FF,$FF,$FF                 ; (only left, right)
pump_rows:      fcb     4,4,2,6,4,2,4           ; the pump's sections' rows
                                                ; ... (bottom up)

#include "gfx.asm"
#include "frame.asm"
#include "input.asm"
#include "text.asm"
#include "sound.asm"
#include "road_car.inc"
                if      (BIG_RM <> R_MED) || (BIG_RL <> R_LARGE)
                error   "BIG_RM, BIG_RL: not the tool's R_MED, R_LARGE"
                endif
                if      (6*CAR_ROWS <> CF_CN)
                error   "the cars' buffers don't fit them (CF_CN)"
                endif
