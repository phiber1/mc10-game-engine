; hirise.asm: HI-RISE SPIES, benchmarks 1 and 2: the building and its
; scroll; the elevator car and its rider.
;
; RG6 in artifact color (as StarFall).  A building of line patterns
; (bench/hirise_bld.inc, made by tools/hirise.py): every row of the
; building is one of a few dozen 32-byte lines.  Under a 16-line bar the
; screen shows 176 lines: three floors (56 lines each) and a little more.
; The view holds a while, then scrolls smoothly to the next three floors
; (down to the street, then back up), drawing only the lines whose
; pattern changes (as BUMPER JUMPER's road).
;
; 30 updates a second (each two frame ticks after the last began).  Each
; update's cycles go to the debug port: $FE, then the 16-bit count.
;
;   1-8   scroll speed (lines an update: 1, 2, 3, 4, 6, 8, 12, 16)
;   R     the secret doors placed anew
;   L     the next level (1-6: 5 to 10 secret doors), placed anew
;
; The doors are blue; the secret doors are orange-red: 4 + the level of
; them (10 at most), placed at random each time (place_secrets), spread
; over the building: at most one in a group of doors (the doors between
; a side of the building and a shaft, or two shafts), each group chosen
; among those farthest from the ones already chosen.  A floor with a
; secret door has its door line copied to a slot (a pattern made at run
; time), the door recolored there, its door rows pointed at it.
;
; The elevator car (a spy riding in it) goes down a floor at a time,
; CAR_SPD lines an update, pausing at each; at the bottom it turns back
; up.  When it leaves the view, the view scrolls (spd lines an update)
; to the next three floors, the car going on meanwhile.  The car's
; background is the shaft, the same on every line (its bytes from the
; line's pattern): drawn as 4 bytes a line, the lines it leaves given
; the shaft back; after a scroll (whose lines cross the shaft) drawn
; whole.
;
;   make run-hirise      (DBGLOG=FILE: the debug port's log)

#define GFX_MODE GFX_ARTIFACT
#include "layout.inc"

BAR             equ     16              ; the bar's lines at the top
VIEW            equ     192-BAR         ; the building's lines shown
STEP_VIEW       equ     3*HB_FLOOR_H    ; a scroll: three floors
MAX_TOP         equ     HB_ROWS-VIEW
VT0             equ     HB_TOP-4        ; the first view (the roof's edge)
CAR_SPD         equ     2               ; the car: lines an update,
CAR_PAUSE       equ     30              ; ... updates at a floor
NFL             equ     12              ; floors
NCAR            equ     3               ; the cars: the center one, and
                                        ; ... one each side on the lower floors
CAR_Y0          equ     HB_TOP+HB_FLOOR_H-4-CAR_H   ; (on floor 0's slab)

                org     BSS
vt              rmb     2               ; the view's top row (building)
vt_to           rmb     2               ; ... where it's going
cy              rmb     2               ; the car being worked on (a copy
cdir            rmb     1               ; ... of its record): its top row,
cpause          rmb     1               ; ... down ($00) or up ($FF),
cdist           rmb     1               ; ... updates still to pause,
cfl             rmb     1               ; ... lines to the next floor, the
c_ot            rmb     2               ; ... floor it's at or left, its top
c_ok            rmb     1               ; ... line as drawn (signed), drawn
c_sb            rmb     1               ; ... at all, its shaft's byte, its
c_fmin          rmb     1               ; ... top and bottom floors, its
c_fmax          rmb     1               ; ... pause at a floor
c_pt            rmb     1
c_pad           rmb     1               ; (spare: 14 bytes, 7 words)
CREC            equ     c_pad+1-cy      ; (a car's record: 14 bytes)
cars            rmb     NCAR*CREC       ; the cars (the center one first)
c_nt            rmb     2               ; car_draw: its top line now,
c_lo            rmb     1               ; ... lines lo .. hi-1 shown,
c_hi            rmb     1
c_l             rmb     1               ; ... the line,
c_t             rmb     2               ; ... scratch
c_src           rmb     2
c_rec           rmb     2               ; the car's record
c_d             rmb     2
c_dst           rmb     2
scr             rmb     1               ; the scroll drew lines this update
seed            rmb     2               ; the random numbers
xs_t            rmb     2
lvl             rmb     1               ; the level (1-)
ps_n            rmb     1               ; place_secrets: doors still to place,
ps_slot         rmb     1               ; ... the next free slot,
ps_g            rmb     1               ; ... the group (floor*2 + side),
ps_best         rmb     1               ; ... the farthest's distance,
ps_cnt          rmb     1               ; ... candidates, the one taken,
ps_k            rmb     1               ; ... a counter,
ps_f            rmb     2               ; ... the floor's record,
ps_d            rmb     2               ; ... the slot's place
ps_lo           rmb     1               ; ... the group's doors
g_used          rmb     24              ; each group (2 a floor: NFLOORS
g_md            rmb     24              ; ... checked below): chosen; its
fl_slot         rmb     12              ; ... distance to the nearest chosen;
                                        ; ... each floor's slot ($FF: none)
rkey            rmb     1               ; R held, L held
lkey            rmb     1
hb_slots        rmb     10*32           ; the secret doors' floors' door lines
                                        ; ... (NSLOT of them, checked below)
spd             rmb     1               ; lines an update
nextt           rmb     1               ; the next update's tick
t0              rmb     2               ; the update's start (FRC)
li              rmb     1               ; ... the line,
cl_d            rmb     2               ; cp_line: the line's last byte,
cl_s            rmb     2               ; ... the stack
vt_old          rmb     2               ; the view drawn
first           rmb     1               ; nothing drawn yet
bp              rmb     2               ; redraw: the boundary,
rw_d            rmb     2               ; ... the scroll (signed),
rw_r            rmb     2               ; ... a boundary's row,
rw_t            rmb     2               ; ... a limit,
rw_lo           rmb     2               ; ... its lines lo .. hi-1,
rw_hi           rmb     2
rw_end          rmb     2               ; ... the lines drawn so far
dr_n            rmb     1               ; draw_run: lines left, the row
dr_rp           rmb     2               ; ... table's place, past its last
dr_hi           rmb     1               ; ... line
pc_n            rmb     1               ; the cars as drawn: how many on
pc_tab          rmb     3*5             ; ... the view, each its lines,
                                        ; ... shaft, art base (pc_make)
pr_n            rmb     1               ; draw_run: a car's edge on the run,
pr_mask         rmb     1               ; ... the cars on all of it,
pr_e            rmb     2               ; ... scratch
pr_c            rmb     2
pr_t            rmb     2
pr_a            rmb     1
pr_x            rmb     2
pr_s            rmb     2
pr_v            rmb     2

                org     CODE
start:          sei
                lds     #STACK_TOP
                jsr     gfx_init
                ldaa    #1              ; nothing drawn yet
                staa    first
                ldd     FRC             ; (a new game's secrets: from the
                oraa    #1              ; ... time, never 0)
                std     seed
                ldaa    #1
                staa    lvl
                jsr     place_secrets
                ldaa    #TXT_WHITE
                staa    txt_col
                ldx     #TXT_AT(5,0)
                ldd     #s_title
                jsr     txt_str
                ldd     #VT0
                std     vt
                std     vt_to
                ldx     #car_init       ; (the cars' records)
                stx     c_src
                ldx     #cars
                stx     c_dst
ci_b1:          ldx     c_src
                ldaa    0,x
                inx
                stx     c_src
                ldx     c_dst
                staa    0,x
                inx
                stx     c_dst
                cpx     #cars+NCAR*CREC
                bne     ci_b1
                ldaa    #4
                staa    spd
                jsr     redraw
                jsr     cars_draw
                jsr     frame_init
                ldaa    frame_count
                staa    nextt
loop:           ldaa    frame_count     ; two ticks after the last began
                suba    nextt
                bmi     loop
                ldaa    nextt
                adda    #2
                staa    nextt
                ldd     FRC
                std     t0
                jsr     keys
                jsr     key_r
                jsr     key_l
                jsr     cars_move
                jsr     view_follow
                jsr     view_move
                jsr     redraw
                if      DEBUG           ; (the scroll's part, for a profile:
                ldd     FRC             ; ... $FD and its cycles)
                subd    t0
                psha
                ldaa    #$FD
                DBGA
                pula
                DBGA
                tba
                DBGA
                endif
                jsr     cars_draw
lp_end:         ldd     FRC             ; its cycles: to the debug port
                subd    t0
                psha
                ldaa    #$FE
                DBGA
                pula
                DBGA
                tba
                DBGA
                bra     loop

; keys: 1-8 the speed
keys:           ldx     #keytab
ky_b1:          ldaa    0,x
                beq     ky_r
                staa    P1DAT
                ldaa    KBD
                anda    1,x
                beq     ky_hit
                inx
                inx
                inx
                bra     ky_b1
ky_hit:         ldaa    2,x
                staa    spd
ky_r:           ldaa    #$FF
                staa    P1DAT
                rts
keytab:         fcb     $FF-$02,$10,1   ; 1 (column 1, row 4)
                fcb     $FF-$04,$10,2
                fcb     $FF-$08,$10,3
                fcb     $FF-$10,$10,4
                fcb     $FF-$20,$10,6
                fcb     $FF-$40,$10,8
                fcb     $FF-$80,$10,12  ; 7
                fcb     $FF-$01,$20,16  ; 8 (column 0, row 5)
                fcb     0

; key_r: R pressed: the secret doors placed anew (everything drawn again)
key_r:          ldaa    #$FF-$04        ; (column 2, row 2)
                staa    P1DAT
                ldab    KBD
                ldaa    #$FF
                staa    P1DAT
                clra
                bitb    #$04
                bne     kr_f1
                inca
kr_f1:          cmpa    rkey
                beq     kr_r
                staa    rkey
                tsta
                beq     kr_r
                jsr     place_secrets
                ldaa    #1
                staa    first
kr_r:           rts

; key_l: L pressed: the next level (1-6), its secret doors placed
key_l:          ldaa    #$FF-$10        ; (column 4, row 1)
                staa    P1DAT
                ldab    KBD
                ldaa    #$FF
                staa    P1DAT
                clra
                bitb    #$02
                bne     kl_f1
                inca
kl_f1:          cmpa    lkey
                beq     kl_r
                staa    lkey
                tsta
                beq     kl_r
                ldaa    lvl
                inca
                cmpa    #7
                bcs     kl_f2
                ldaa    #1
kl_f2:          staa    lvl
                jsr     place_secrets
                ldaa    #1
                staa    first
kl_r:           rts

; place_secrets: every floor's door rows back to its all-blue line; then
; 4 + level groups chosen (10 at most): the first at random, each next
; at random among those (not chosen) farthest from all chosen, the
; distance two a floor apart and one to the other side (simulated over
; thousands of games: evenest spread, still varied); on each, a door at
; random made orange-red
place_secrets:  ldx     #hb_floor
ps_b0:          stx     ps_f
                ldaa    2,x             ; (the door line)
                jsr     ps_rows
                ldx     ps_f
                ldab    #8
                abx
                cpx     #hb_floor+NFLOORS*8
                bne     ps_b0
                ldx     #g_used         ; (nothing chosen: distances far)
ps_b1:          clr     0,x
                ldaa    #$FF
                staa    24,x
                inx
                cpx     #g_used+24
                bne     ps_b1
                ldx     #fl_slot
ps_b1a:         staa    0,x
                inx
                cpx     #fl_slot+NFLOORS
                bne     ps_b1a
                ldaa    lvl             ; (how many: 4 + level, 10 at most)
                adda    #4
                cmpa    #10
                bls     ps_f0
                ldaa    #10
ps_f0:          staa    ps_n
                clr     ps_slot
ps_b2:          jsr     rnd             ; the first: any group
                andb    #31
                cmpb    #24
                bcc     ps_b2
                stab    ps_g
ps_b3:          jsr     ps_place        ; place it; then the next
                dec     ps_n
                bne     ps_f1
                rts
ps_f1:          clr     ps_best         ; (the farthest's distance)
                ldx     #g_used
ps_b4:          tst     0,x
                bne     ps_f2
                ldaa    24,x
                cmpa    ps_best
                bls     ps_f2
                staa    ps_best
ps_f2:          inx
                cpx     #g_used+24
                bne     ps_b4
                bsr     ps_count        ; (candidates: how many that far)
                stab    ps_cnt
ps_b5:          jsr     rnd             ; (one of them at random)
                andb    #31
                cmpb    ps_cnt
                bcc     ps_b5
                stab    ps_k
                ldx     #g_used         ; (the k'th)
                clrb
ps_b6:          tst     0,x
                bne     ps_f4
                ldaa    24,x
                cmpa    ps_best
                bcs     ps_f4
                tst     ps_k
                beq     ps_f5
                dec     ps_k
ps_f4:          inx
                incb
                bra     ps_b6
ps_f5:          stab    ps_g
                bra     ps_b3
; ps_count: B = the groups not chosen at ps_best or farther
ps_count:       ldx     #g_used
                clrb
pc_b1:          tst     0,x
                bne     pc_f1
                ldaa    24,x
                cmpa    ps_best
                bcs     pc_f1
                incb
pc_f1:          inx
                cpx     #g_used+24
                bne     pc_b1
                rts

; ps_place: group ps_g chosen: the floor's slot (made if it has none), a
; door of the group made orange-red there, every group's distance
; brought down to its distance from this one
ps_place:       ldab    ps_g
                ldx     #g_used
                abx
                inc     0,x
                lsrb                    ; (its floor's record)
                ldaa    #8
                mul
                addd    #hb_floor
                std     ps_f
                ldab    ps_g
                lsrb
                ldx     #fl_slot
                abx
                ldaa    0,x             ; (a slot already?)
                cmpa    #$FF
                bne     pp_f1
                ldaa    ps_slot         ; (no: the next, the line copied)
                staa    0,x
                inc     ps_slot
                psha
                ldab    #32
                mul
                addd    #hb_slots
                std     ps_d
                ldx     ps_f
                ldab    2,x
                aslb
                ldx     #hb_pp
                abx
                ldx     0,x
                ldab    #32
pp_b1:          ldaa    0,x
                pshx
                ldx     ps_d
                staa    0,x
                inx
                stx     ps_d
                pulx
                inx
                decb
                bne     pp_b1
                pula                    ; (the floor's door rows: the slot)
                psha
                adda    #HB_SLOT0
                jsr     ps_rows
                pula
pp_f1:          ldab    #32             ; (the slot's place)
                mul
                addd    #hb_slots
                std     ps_d
                ldx     ps_f            ; the group's doors: left lo .. split-1,
                clra                    ; ... right split .. n-1
                ldab    6,x
                ldaa    ps_g
                anda    #1
                beq     pp_f2
                ldaa    6,x             ; (right: from split, n - split doors)
                ldab    3,x
                subb    6,x
                bra     pp_f3
pp_f2:          clra                    ; (left: from 0, split doors)
pp_f3:          staa    ps_lo
                stab    ps_k
pp_b2:          jsr     rnd             ; (one at random)
                andb    #3
                cmpb    ps_k
                bcc     pp_b2
                addb    ps_lo
                aslb                    ; (its entry: 4 bytes)
                aslb
                ldx     ps_f
                ldx     4,x
                abx
                ldab    0,x             ; (its first byte in the slot)
                pshx
                ldx     ps_d
                abx
                stx     ps_d
                pulx
                ldab    #3              ; its fill's 3 bytes: orange
pp_b3:          inx
                ldaa    0,x             ; (the mask)
                pshx
                ldx     ps_d
                psha
                coma
                anda    0,x
                staa    0,x
                pula
                anda    #TXT_ORANGE
                oraa    0,x
                staa    0,x
                inx
                stx     ps_d
                pulx
                decb
                bne     pp_b3
                ldx     #g_used         ; every group's distance: no more
                clrb                    ; ... than its distance from this
pp_b4:          stab    ps_k
                tba                     ; (2 * floors apart)
                lsra
                psha
                ldaa    ps_g
                lsra
                staa    ps_cnt
                pula
                suba    ps_cnt
                bcc     pp_f4
                nega
pp_f4:          asla
                staa    ps_cnt
                ldaa    ps_k            ; (+1 the other side)
                eora    ps_g
                anda    #1
                adda    ps_cnt
                cmpa    24,x
                bcc     pp_f5
                staa    24,x
pp_f5:          inx
                ldab    ps_k
                incb
                cmpb    #24
                bcs     pp_b4
                rts
; ps_rows: A = a pattern: the door rows of floor ps_f set to it
ps_rows:        psha                    ; (LDD takes A)
                ldx     ps_f
                ldd     0,x
                addd    #hb_rows
                std     ps_d
                ldx     ps_d
                pula
                ldab    #DOOR_LINES
ps_r1:          staa    0,x
                inx
                decb
                bne     ps_r1
                rts

; rnd: the next pseudo-random number in D (xorshift 7, 9, 8, as BUMPER
; JUMPER's)
rnd:            ldd     seed
                std     xs_t
                ldaa    xs_t+1
                lsra
                ldab    xs_t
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
                ldaa    xs_t
                lsra
                eora    xs_t+1
                staa    xs_t+1
                ldaa    xs_t
                eora    xs_t+1
                staa    xs_t
                ldd     xs_t
                std     seed
                rts

; car_move: the car down (or up) CAR_SPD lines; at a floor, a pause;
; at the bottom or the top floor, the other way
car_move:       tst     cpause
                beq     cm_go
                dec     cpause
                rts
cm_go:          ldd     cy
                tst     cdir
                bne     cm_up
                addd    #CAR_SPD
                bra     cm_f1
cm_up:          subd    #CAR_SPD
cm_f1:          std     cy
                ldaa    cdist
                suba    #CAR_SPD
                staa    cdist
                bne     cm_r
                ldaa    #HB_FLOOR_H     ; (at a floor: a pause)
                staa    cdist
                ldaa    c_pt
                staa    cpause
                ldaa    cfl
                tst     cdir
                bne     cm_f2
                inca
                staa    cfl
                cmpa    c_fmax
                bne     cm_r
                com     cdir            ; (its bottom floor: up again)
                rts
cm_f2:          deca
                staa    cfl
                cmpa    c_fmin
                bne     cm_r
                clr     cdir            ; (its top floor: down again)
cm_r:           rts

; cars_move, cars_draw: each car (its record copied in, then back)
cars_move:      ldx     #cars
cmv_b1:         stx     c_rec
                jsr     car_load
                jsr     car_move
                jsr     car_save
                ldx     c_rec
                ldab    #CREC
                abx
                cpx     #cars+NCAR*CREC
                bne     cmv_b1
                rts
cars_draw:      ldx     #cars
cdr_b1:         stx     c_rec
                jsr     car_load
                jsr     car_draw
                jsr     car_save
                ldx     c_rec
                ldab    #CREC
                abx
                cpx     #cars+NCAR*CREC
                bne     cdr_b1
                clr     scr             ; (the scroll's lines: all redrawn)
                rts
car_load:       ldd     0,x
                std     cy
                ldd     2,x
                std     cy+2
                ldd     4,x
                std     cy+4
                ldd     6,x
                std     cy+6
                ldd     8,x
                std     cy+8
                ldd     10,x
                std     cy+10
                ldd     12,x
                std     cy+12
                rts
car_save:       ldx     c_rec
                ldd     cy
                std     0,x
                ldd     cy+2
                std     2,x
                ldd     cy+4
                std     4,x
                ldd     cy+6
                std     6,x
                ldd     cy+8
                std     8,x
                ldd     cy+10
                std     10,x
                ldd     cy+12
                std     12,x
                rts
; the cars at the start: top row, direction, pause, lines to the next
; floor, floor, (top line drawn, drawn), shaft, top and bottom floors,
; pause at a floor
car_init:       fdb     CAR_Y0
                fcb     0, CAR_PAUSE, HB_FLOOR_H, 0
                fdb     0
                fcb     0, SHAFT_B, 0, NFL-1, CAR_PAUSE, 0
                fdb     CAR_Y0+(SIDE_F+1)*HB_FLOOR_H
                fcb     0, 10, HB_FLOOR_H, SIDE_F+1
                fdb     0
                fcb     0, SIDE_L_B, SIDE_F, NFL-1, 45, 0
                fdb     CAR_Y0+(NFL-1)*HB_FLOOR_H
                fcb     $FF, 50, HB_FLOOR_H, NFL-1
                fdb     0
                fcb     0, SIDE_R_B, SIDE_F, NFL-1, 20, 0

; view_follow: the center car leaving the view (not already scrolling): the
; next view, that way
view_follow:    ldd     vt
                subd    vt_to
                bne     vf_r
                ldd     cars            ; (the center car's bottom past the
                                        ; ... view's?)
                addd    #CAR_H
                subd    vt
                subd    #VIEW
                bls     vf_f1
                ldd     vt
                addd    #STEP_VIEW
                std     c_t             ; (no CMPD on the 6803)
                subd    #MAX_TOP
                ldd     c_t
                bls     vf_set
                ldd     #MAX_TOP
                bra     vf_set
vf_f1:          ldd     cars            ; (its top above the view's?)
                subd    vt
                bcc     vf_r
                ldd     vt
                subd    #STEP_VIEW
                bcc     vf_set
                ldd     #0
vf_set:         std     vt_to
vf_r:           rts

; view_move: the view on toward vt_to by spd
view_move:      ldd     vt
                subd    vt_to
                beq     vm_r
                bcs     vm_down         ; (vt above the target: down)
                ldd     vt              ; up by spd, not past it
                subb    spd
                sbca    #0
                std     cl_d
                subd    vt_to
                ldd     cl_d
                bcc     vm_s
                ldd     vt_to
                bra     vm_s
vm_down:        ldd     vt
                addb    spd
                adca    #0
                std     cl_d
                subd    vt_to
                ldd     cl_d
                bls     vm_s
                ldd     vt_to
vm_s:           std     vt
vm_r:           rts

; car_draw: the car where it is now (top line c_nt = cy - vt).  Moved
; on the screen (by its own move, the scroll's, or both): the lines it
; left given the shaft back (a few), then its lines drawn.  Not moved:
; nothing, unless the scroll drew lines (they cross the shaft): drawn.
; A move of a whole car or more: every old line that isn't a new one
; given the shaft back
car_draw:       ldd     cy
                subd    vt
                std     c_nt
                tst     c_ok
                bne     cd_f00
                jmp     cd_draw
cd_f00:         subd    c_ot            ; (the move on the screen; after a
                bne     cd_f0           ; ... scroll, the scroll's in it)
                tst     scr             ; (still, but the scroll's lines
                beq     cd_r0           ; ... may cross it: drawn again)
                jmp     cd_draw
cd_r0:          jmp     cd_r
cd_f0:          std     c_d             ; (the move: c_clip uses c_t)
                bmi     cd_up
                subd    #CAR_H          ; (down by less than the car: the
                bcc     cd_all          ; ... old top lines ot .. ot+d-1)
                ldd     c_ot
                jsr     c_clip
                bcs     cd_draw
                ldaa    c_lo
                adda    c_d+1
                cmpa    c_hi
                bcc     cd_e1
                staa    c_hi
                bra     cd_e1
cd_up:          addd    #CAR_H          ; (up: the old bottom lines
                bmi     cd_all          ; ... nt+CAR_H .. ot+CAR_H-1)
                ldd     c_ot
                jsr     c_clip
                bcs     cd_draw
                ldd     c_nt            ; (lo: nt+CAR_H, if on the view)
                addd    #CAR_H
                std     c_d
                bmi     cd_e1
                subd    #VIEW
                bcc     cd_draw
                ldaa    c_d+1
                cmpa    c_lo
                bls     cd_e1
                staa    c_lo
                staa    c_l
cd_e1:          ldaa    c_l             ; those lines: the shaft back
                cmpa    c_hi
                bcc     cd_draw
                jsr     c_bg
                inc     c_l
                bra     cd_e1
cd_all:         ldd     c_ot            ; every old line not a new one
                jsr     c_clip
                bcs     cd_draw
cd_b1:          ldab    c_l
                clra
                subd    c_nt
                bmi     cd_bg
                subd    #CAR_H
                bcs     cd_nx           ; (a line of the car now)
cd_bg:          jsr     c_bg
cd_nx:          inc     c_l
                ldaa    c_l
                cmpa    c_hi
                bcs     cd_b1
cd_draw:        ldd     c_nt            ; its lines: the art pulled off
                jsr     c_clip          ; ... the stack (interrupts off)
                bcs     cd_r
                ldab    c_l
                clra
                subd    c_nt
                aslb
                aslb
                addd    #car_art-1
                std     c_src
                jsr     c_dest
                ldaa    c_hi
                suba    c_lo
                staa    c_l             ; (the lines to draw)
                ldx     c_dst
                sei
                sts     cl_s
                lds     c_src
cd_b2:          pula
                pulb
                std     0,x
                pula
                pulb
                std     2,x
                ldab    #ROW_BYTES
                abx
                dec     c_l
                bne     cd_b2
                lds     cl_s
                cli
cd_r:           ldd     c_nt
                std     c_ot
                ldaa    #1
                staa    c_ok
                rts

; c_clip: D = the car's top line (signed): c_lo .. c_hi-1 its lines on
; the view (c_l = c_lo); carry set if none
c_clip:         std     c_t
                bpl     cc_f1
                ldd     #0
cc_f1:          subd    #VIEW
                bcc     cc_none
                addd    #VIEW
                stab    c_lo
                stab    c_l
                ldd     c_t
                addd    #CAR_H
                bmi     cc_none
                std     c_t
                subd    #VIEW
                bcs     cc_f2
                ldd     #VIEW
                bra     cc_f3
cc_f2:          ldd     c_t
cc_f3:          stab    c_hi
                ldaa    c_lo
                cmpa    c_hi
                bcc     cc_none
                clc
                rts
cc_none:        sec
                rts

; c_bg: the shaft given back on line c_l (its pattern's bytes there)
c_bg:           ldab    c_l
                clra
                addd    vt
                addd    #hb_rows
                std     c_t
                ldx     c_t
                ldab    0,x
                aslb
                ldx     #hb_pp
                abx
                ldd     0,x
                addb    c_sb
                adca    #0
                std     c_src
                bsr     c_dest
                ldx     c_src
                                        ; (on into c_copy4)
; c_copy4: X = 4 bytes: to c_dst
c_copy4:        ldd     0,x
                std     c_t
                ldd     2,x
                ldx     c_dst
                std     2,x
                ldd     c_t
                std     0,x
                rts

; c_dest: c_dst = line c_l's shaft bytes on the screen
c_dest:         ldaa    c_l
                adda    #BAR
                ldab    #ROW_BYTES
                mul
                addd    #SCREEN
                addb    c_sb
                adca    #0
                std     c_dst
                rts

; redraw: the lines the scroll changed.  After a scroll of d lines only a
; line with a pattern change (a boundary, hb_bnd) within d rows of it can
; differ: down, line L (row vt+L) differs for a boundary r with
; vt+L-d < r <= vt+L (L = r-vt .. r-vt+d-1); up by e, for vt+L < r <=
; vt+L+e (L = r-vt-e .. r-vt-1).  Those lines drawn, nothing else; a
; jump of a whole view or more (or the first): every line
redraw:         tst     first
                beq     rw_f00
                jmp     rw_all
rw_f00:         ldd     vt
                subd    vt_old
                bne     rw_f0
                rts
rw_f0:          jsr     pc_make         ; (the cars as drawn: kept whole)
                ldd     vt
                subd    vt_old
                std     rw_d            ; (signed: + down)
                ldab    #1              ; (lines drawn: the car's too)
                stab    scr
                ldd     rw_d            ; (its sign again: LDD sets N)
                bpl     rw_f1           ; (A's sign, from the STD)
                coma                    ; (up: e = -d)
                comb
                addd    #1
rw_f1:          subd    #VIEW
                bcs     rw_f1a
                jmp     rw_all
rw_f1a:
                clr     rw_end          ; (lines drawn so far: below this)
                clr     rw_end+1
                ldd     vt_old          ; the boundaries from the first
                tst     rw_d            ; ... past the lower view top
                bpl     rw_f2
                ldd     vt
rw_f2:          jsr     bnd_from
rw_b1:          ldx     bp              ; each boundary r
                ldd     0,x
                std     rw_r
                ldaa    rw_d            ; (past the view's bottom: done;
                bmi     rw_u1           ; ... down: r >= vt+VIEW, up:
                ldd     vt              ; ... r > vt_old+VIEW)
                addd    #VIEW
                std     rw_t
                ldd     rw_r
                subd    rw_t
                bcc     rw_done
                ldd     rw_r            ; (down: lo = r-vt, hi = lo+d)
                subd    vt
                std     rw_lo
                addd    rw_d
                std     rw_hi
                bra     rw_f3
rw_u1:          ldd     vt_old
                addd    #VIEW
                subd    rw_r
                bcs     rw_done
                ldd     rw_r            ; (up: hi = r-vt, lo = hi-e)
                subd    vt
                std     rw_hi
                addd    rw_d
                std     rw_lo
rw_f3:          ldd     rw_lo           ; (lo no lower than 0 and what's
                bpl     rw_f4           ; ... drawn already; hi no higher
                ldd     #0              ; ... than the view)
rw_f4:          std     rw_lo
                subd    rw_end
                bcc     rw_f5
                ldd     rw_end
                std     rw_lo
rw_f5:          ldd     rw_hi
                subd    #VIEW
                bcs     rw_f6
                ldd     #VIEW
                std     rw_hi
rw_f6:          ldd     rw_hi
                std     rw_end
                ldaa    rw_hi+1         ; the lines lo .. hi-1
                suba    rw_lo+1
                bls     rw_nx
                ldab    rw_lo+1
                jsr     draw_run
rw_nx:          ldx     bp
                inx
                inx
                stx     bp
                jmp     rw_b1
rw_done:        ldd     vt
                std     vt_old
                rts
rw_all:         clr     first
                clr     pc_n            ; (every line: the cars drawn after)
                ldaa    #1
                staa    scr
                ldaa    #VIEW
                clrb
                jsr     draw_run
                bra     rw_done

; bnd_from: D = a row: bp = the first boundary past it
bnd_from:       std     rw_t
                ldx     #hb_bnd
bf_b1:          ldd     0,x
                subd    rw_t
                bhi     bf_r
                inx
                inx
                bra     bf_b1
bf_r:           stx     bp
                rts

; draw_run: A = lines (1-VIEW), B = the first: each drawn with its row's
; pattern (the row's place and the line's stepped, not worked out anew).
; A car shown on a line (pc_tab, made by redraw: where the cars are as
; drawn) keeps its 4 bytes there: the line copied by a cp_line variant
; that leaves those two words alone (cp_tab: one for each set of cars,
; left 1, center 2, right 4).  So a car stays whole until car_draw moves
; it, not cut by the shaft meanwhile (the beam would see it).  The cars
; on the run: found once a run
draw_run:       staa    dr_n
                stab    li
                adda    li
                staa    dr_hi           ; (the run: li .. dr_hi-1)
                clr     pr_mask         ; (the cars on it: those on all its
                clr     pr_n            ; ... lines, as a set; any on only
                ldx     #pc_tab         ; ... some (an edge within): line by
                ldab    pc_n            ; ... line, pr_n set)
                beq     dr_f0
                stab    pr_t
dr_c1:          ldaa    0,x             ; (lines lo .. hi-1: on the run?)
                cmpa    dr_hi
                bcc     dr_c2
                ldaa    1,x
                cmpa    li
                bls     dr_c2
                ldaa    0,x             ; (on all of it?)
                cmpa    li
                bhi     dr_c3
                ldaa    1,x
                cmpa    dr_hi
                bcs     dr_c3
                ldaa    2,x
                oraa    pr_mask
                staa    pr_mask
                bra     dr_c2
dr_c3:          inc     pr_n
dr_c2:          inx
                inx
                inx
                inx
                inx
                dec     pr_t
                bne     dr_c1
dr_f0:          ldab    pr_mask         ; (the variant for the whole run)
                aslb
                ldx     #cp_tab
                abx
                ldx     0,x
                stx     dr_call+1
                ldab    li
                clra
                addd    vt
                addd    #hb_rows
                std     dr_rp
                ldaa    li
                adda    #BAR
                ldab    #ROW_BYTES
                mul
                addd    #SCREEN+31
                std     cl_d
dr_b1:          ldx     dr_rp           ; (its pattern's place)
                ldab    0,x
                inx
                stx     dr_rp
                aslb
                ldx     #hb_pp
                abx
                ldx     0,x
                tst     pr_n
                bne     dr_m
dr_call:        jsr     cp_line         ; (patched: the run's variant)
dr_nx:          ldd     cl_d
                addd    #ROW_BYTES
                std     cl_d
                inc     li
                dec     dr_n
                bne     dr_b1
                rts
dr_m:           stx     pr_x            ; (cars on the run: those on this
                ldx     #pc_tab         ; ... line, as a set)
                ldab    pc_n
                stab    pr_t
                clrb
dm_b1:          ldaa    li
                cmpa    0,x
                bcs     dm_nx
                cmpa    1,x
                bcc     dm_nx
                orab    2,x
dm_nx:          inx
                inx
                inx
                inx
                inx
                dec     pr_t
                bne     dm_b1
                aslb                    ; (its variant)
                ldx     #cp_tab
                abx
                ldx     0,x
                stx     dm_call+1
                ldx     pr_x
dm_call:        jsr     cp_line         ; (patched: the variant)
                bra     dr_nx

; pc_make: pc_tab, pc_n: the cars as drawn (c_ot), each its lines on the
; view (lo, past hi), shaft byte, art base (the art less 4 * its top:
; + 4 * a line, that line's art)
pc_make:        clr     pc_n
                ldx     #pc_tab
                stx     pr_e
                ldx     #cars
pm_b1:          stx     pr_c
                tst     8,x             ; (drawn at all?)
                beq     pm_nx
                ldd     6,x             ; (its top as drawn)
                std     pr_t
                bpl     pm_f1           ; (lo: no higher than 0)
                ldd     #0
pm_f1:          subd    #VIEW
                bcc     pm_nx           ; (below the view)
                addd    #VIEW
                stab    pr_a
                ldd     pr_t            ; (hi: no lower than the view's)
                addd    #CAR_H
                bmi     pm_nx
                beq     pm_nx
                std     pr_v
                subd    #VIEW
                bcs     pm_f2
                ldd     #VIEW
                std     pr_v
pm_f2:          ldx     pr_e
                ldaa    pr_a
                staa    0,x
                ldaa    pr_v+1
                staa    1,x
                pshx
                ldx     pr_c
                ldaa    9,x             ; (its bit: by its shaft)
                pulx
                ldab    #1
                cmpa    #SIDE_L_B
                beq     pm_f3
                ldab    #2
                cmpa    #SHAFT_B
                beq     pm_f3
                ldab    #4
pm_f3:          stab    2,x
                ldd     pr_t            ; (the art's base: car_art - 4 * top)
                asld
                asld
                std     pr_v
                ldd     #car_art
                subd    pr_v
                std     3,x
                ldab    #5
                abx
                stx     pr_e
                inc     pc_n
pm_nx:          ldx     pr_c
                ldab    #CREC
                abx
                cpx     #cars+NCAR*CREC
                bne     pm_b1
                rts

; cp_line: X = a pattern: to the line ending at cl_d (32 bytes pushed,
; the last first; interrupts off meanwhile, the stack being the screen).
; cpv1-cpv7: the same, leaving alone the words of the cars in the set
; (bit 0 left: bytes SIDE_L_B..+3, 1 center: SHAFT_B.., 2 right:
; SIDE_R_B..): the stack stepped past them
CPV_L           equ     2               ; (the shafts' first bytes, known
CPV_C           equ     14              ; ... here: checked against the
CPV_R           equ     26              ; ... building's at the end)
cp_tab:         fdb     cp_line, cpv1, cpv2, cpv3, cpv4, cpv5, cpv6, cpv7
CPV             macro   m
                sei
                sts     cl_s
                lds     cl_d
i               set     30
                rept    16
                if      ((m&1)&&(i>=CPV_L)&&(i<CPV_L+4))||((m&2)&&(i>=CPV_C)&&(i<CPV_C+4))||((m&4)&&(i>=CPV_R)&&(i<CPV_R+4))
                des
                des
                else
                ldd     i,x
                pshb
                psha
                endif
i               set     i-2
                endm
                lds     cl_s
                cli
                rts
                endm
cpv1:           CPV     1
cpv2:           CPV     2
cpv3:           CPV     3
cpv4:           CPV     4
cpv5:           CPV     5
cpv6:           CPV     6
cpv7:           CPV     7
cp_line:        sei
                sts     cl_s
                lds     cl_d
i               set     30
                rept    16
                ldd     i,x
                pshb
                psha
i               set     i-2
                endm
                lds     cl_s
                cli
                rts

s_title:        fcc     "HI-RISE SPIES BENCH 2: ELEVATORS"
                fcb     0

#include "gfx.asm"
#include "frame.asm"
#include "text.asm"
#include "hirise_bld.inc"
                if      (CPV_L<>SIDE_L_B)||(CPV_C<>SHAFT_B)||(CPV_R<>SIDE_R_B)
                error   "CPV_L, CPV_C, CPV_R: not the building's shafts"
                endif
                if      (NFLOORS<>12)||(NSLOT<>10)
                error   "g_used, fl_slot, hb_slots: sized for 12 floors, 10 slots"
                endif
