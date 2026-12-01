; ground.asm: a playfield for a "stuff coming at you" game, on an
; unmodified MC-10 with Tandy's 16K pack (build ground20k.c10, CLOADM).
;
; Three bands a frame, the VDG's mode changed by the timer's output
; compare interrupt (see split.asm for how and why):
;
;   scanlines   0-119   CG6 (128x120, 4 colors): the sky and the action
;   scanlines 120-179   the ground: SG4 or SG6, five character rows
;   scanlines 180-191   one row of text: the score line
;
; and a fourth event just after the score line, back to CG6 for the
; border: the 6847's border is black in text and semigraphics but green
; in CG6 (buff with CSS), and the last mode set holds through the bottom
; border, the vertical blank and the top border, so the picture is framed
; in green (black only beside the ground and score line).
;
; 3840 + 160 + 32 = 4032 bytes, inside the 4K the VDG sees.  120 is a
; whole number of 12-scanline character rows, so the text rows fall the
; same however the 6847 counts them.
;
; The ground is bands across it, spaced in perspective, that stream toward
; the viewer as the ship flies on.  SG4 has 8 colors (one a cell, on
; black) and blocks of 6 scanlines; SG6 (the MC-10's GM2, which is also
; the VDG's INT/EXT) has blocks of 4 scanlines but 2 colors a band (bit 7
; is the MC-10's semigraphics bit, leaving one color bit; CSS picks the
; pair) and no legible text, so the score line is always text mode.  The
; ground's 160 bytes are rewritten each frame while the beam is in the
; CG6 band, so they never tear.
;
; Over it, the player's ship from behind (A / S move it) and an alien
; flying on its own in three dimensions (see "the physics"): faster than
; it, you close in and it grows through five sizes; slower, it gets away
; toward the horizon.  Upon you dead ahead, you crash (the sky flashes);
; elsewhere it zips past.  V plays the level's end: the ship speeds up,
; pulls away shrinking, and swoops up off the top.  (tools/bigspr.py
; makes the sprites, compiled to straight-line stores.)  The CG6
; band is redrawn only while the beam is away from it, after the ground
; event, so nothing flickers or tears.  At 60 frames a second, ground,
; sprites and score are done by about scanline 200 (debug builds log it).
;
; First the picture is put in place, as in split.asm:
;   A / S   held: move it up / down a scanline a frame (four after half a
;           second); right when the red box sits at the very top and its
;           bottom edge is the last scanline before the text
;   W / Z   held: move it a CPU cycle a frame.  The timer's events must
;           fall in a scanline's blanking: too early, and the last
;           scanline of the text shows specks on its right (the event
;           after the score line, back to CG6, tears it): hold Z until
;           they're gone (too late, and the same specks: hold W)
;   SPACE   done: the playfield
; Then:
;   W / Z   faster / slower (to backwards, a little)
;   A / S   the ship left / right
;   V       the level's end (a test: later, when the quota's met)
;   G       the ground in SG4 or SG6
;   K       the ground's color
;   R       the bands in a road narrowing toward the horizon (to 200 dots
;           of 256 at the ground's top: ROAD_TOPW), or the whole width;
;           on the road the ship keeps within its top's width
;   X       CSS for the ground band (SG6: blue/red or magenta/orange)
;   C       back to putting the picture in place

#include "layout.inc"

LINE_CYCLES     equ     57
MODE_CG6        equ     VDG_AG|VDG_GM2|VDG_GM1
MODE_TEXT       equ     0               ; (and SG4)
MODE_SG6        equ     VDG_GM2
TOP_LINES       equ     120
GND_LINES       equ     60
GROUND          equ     SCREEN+TOP_LINES*32     ; 5 rows of 32
SCORE           equ     GROUND+5*32             ; 1 row of 32
#if MEM_20K
ISR             equ     $8AAA           ; sp_isr runs here: the ROM's hook
                                        ; ... is then JMP $8AAA (7E 8A AA):
                                        ; ... on the blue sky, 5 pixels show
#else
ISR             equ     $A000           ; (MCX32-SD: the hook is at $0206,
                                        ; ... off the screen)
#endif
BUF             equ     ISR-$1000       ; the CG6 band is drawn here, then
                                        ; ... copied to the screen
HORIZON         equ     TOP_LINES-1     ; the horizon: the CG6 band's last
                                        ; ... scanline, on the ground
MAXSP           equ     192             ; speed: ground units a frame (a
MINSP           equ     -64             ; ... band and a gap are 512)

                org     CODE

start:
                sei
                lds     #STACK_TOP
                ldx     #sp_isr         ; sp_isr to ISR (its branches are
                stx     sp_src          ; ... relative)
                ldx     #ISR
                stx     sp_dst
                ldd     #sp_isr_end-sp_isr
                std     sp_n2
                jsr     cpy
                ldx     VEC_OCF         ; the ROM's hook: JMP ISR
                stx     sp_hook
                ldaa    #$7E
                staa    0,x
                ldd     #ISR
                std     1,x
                clr     sp_phase
                clr     sp_frame
                ldaa    #$7E            ; (JMP, for the sprites)
                staa    sp_jmp
                clr     sp_kprev
                clr     sp_sg6
                clr     sp_css
                clr     sp_color        ; (SG4 green)
                ldaa    #$FF            ; (the road)
                staa    sp_road
                ldd     #0
                std     sp_speed
                std     sp_pos
                ldaa    #MODE_CG6       ; the bands' modes
                staa    sp_modes
                ldaa    #MODE_TEXT
                staa    sp_modes+1
                staa    sp_modes+2
                ldaa    #MODE_CG6       ; (the border)
                staa    sp_modes+3
                ldd     FRC             ; the first event soon
                addd    #1000
                std     OCR
                ldaa    TCSR            ; (clear a stale flag)
                ldd     OCR
                std     OCR
                ldaa    #TCSR_EOCI
                staa    TCSR
                cli

; ---------------------------------------------------------- calibration
calib:          ldaa    #MODE_TEXT      ; the ground band in text
                staa    sp_modes+1
                jsr     cal_pic
                jsr     show
                ldaa    #$40            ; (dark text on green)
                staa    sp_inv
                ldx     #GROUND         ; its rows: how to
                ldd     #s_cal
                jsr     text
                clr     sp_held
cl_loop:        jsr     wait_frame
                jsr     kbd_read
                ldaa    joy
                bita    #J_FIRE
                beq     cl_f0
                jmp     play
cl_f0:          anda    #J_LEFT|J_RIGHT|J_UP|J_DOWN
                bne     cl_f1
                clr     sp_held
                bra     cl_loop
cl_f1:          inc     sp_held         ; (frames held: to 255)
                bne     cl_f2
                dec     sp_held
cl_f2:          ldab    sp_held
                ldx     #LINE_CYCLES    ; a scanline a frame,
                cmpb    #30
                bcs     cl_f3
                ldx     #4*LINE_CYCLES  ; ... four after half a second
cl_f3:          stx     sp_t
                bita    #J_LEFT         ; A: up
                beq     cl_f4
                ldd     #0
                subd    sp_t
                bra     nudge
cl_f4:          bita    #J_RIGHT        ; S: down
                beq     cl_f5
                ldd     sp_t
                bra     nudge
cl_f5:                                  ; W / Z: a cycle a frame
                bita    #J_UP           ; W: a cycle earlier
                bne     cl_w
                ldd     #1              ; Z: later
                bra     nudge
cl_w:           ldd     #-1
nudge:          std     sp_t            ; (every event after this one moves)
                sei
                ldd     OCR
                addd    sp_t
                std     OCR
                cli
                bra     cl_loop

; ------------------------------------------------------------- playfield
play:           jsr     play_pic
                jsr     show
                clr     sp_inv          ; (the score line inverse: light
                ldx     #SCORE          ; ... on dark)
                ldd     #s_score
                jsr     text
                jsr     gnd_mode
                clr     sp_vic
                clr     sp_crash
                clr     sp_ast+3        ; (nothing drawn to erase)
                clr     sp_sst+3
                jsr     new_round
pl_loop:        jsr     wait_frame      ; (the beam: at the top)
                ldaa    sp_low
                staa    sp_lw
                jsr     ground          ; (done before it reaches the ground)
pl_b1:          ldaa    sp_low          ; (the beam out of the CG6 band:
                cmpa    sp_lw           ; ... the sprites while it's away)
                beq     pl_b1
                jsr     sprites
                jsr     score
                jsr     move
                if      DEBUG
                ldaa    #$EE            ; (the loop's work done: the debug
                DBGA                    ; ... log gives the scanline)
                endif
                ldd     sp_pos          ; on
                addd    sp_speed
                std     sp_pos
                jsr     kbd_read
                ldaa    sp_vic          ; (the throttle: not while crashing
                oraa    sp_crash        ; ... or leaving)
                bne     pl_f2
                ldaa    joy
                bita    #J_UP           ; W: faster
                beq     pl_f1
                ldd     sp_speed
                subd    #MAXSP
                bge     pl_f1
                ldd     sp_speed
                addd    #2
                std     sp_speed
pl_f1:          ldaa    joy
                bita    #J_DOWN         ; Z: slower
                beq     pl_f2
                ldd     sp_speed
                subd    #MINSP
                ble     pl_f2
                ldd     sp_speed
                subd    #2
                std     sp_speed
pl_f2:          ldaa    #'G'            ; G: SG4 / SG6
                ldab    #$01
                jsr     press
                bcc     pl_f3
                com     sp_sg6
                jsr     gnd_mode
pl_f3:          ldaa    #'K'            ; K: the color
                ldab    #$02
                jsr     press
                bcc     pl_f4
                inc     sp_color
                ldaa    sp_color
                anda    #7
                staa    sp_color
pl_f4:          ldaa    #'X'            ; X: CSS for the ground
                ldab    #$04
                jsr     press
                bcc     pl_f5
                com     sp_css
                jsr     gnd_mode
pl_f5:          ldaa    #'R'            ; R: the road, or bands the
                ldab    #$10            ; ... whole width
                jsr     press
                bcc     pl_f6
                com     sp_road
pl_f6:          ldaa    #'V'            ; V: the level's end (a test, until
                ldab    #$20            ; ... there's a quota to meet)
                jsr     press
                bcc     pl_f8
                ldaa    sp_vic
                oraa    sp_crash
                bne     pl_f8
                inc     sp_vic
                clr     sp_vt
                clr     sp_aon          ; (no alien: it can't come back
                ldaa    #255            ; ... before the next round)
                staa    sp_atm
pl_f8:          ldaa    #'C'            ; C: put the picture in place
                ldab    #$08
                jsr     press
                bcs     pl_f7
                jmp     pl_loop
pl_f7:          jmp     calib

; gnd_mode: the ground band's mode from sp_sg6, sp_css
gnd_mode:       clra
                tst     sp_sg6
                beq     gm_f1
                oraa    #MODE_SG6
gm_f1:          tst     sp_css
                beq     gm_f2
                oraa    #VDG_CSS
gm_f2:          staa    sp_modes+1      ; (one byte: the ISR sees old or new)
                rts

; wait_frame: until the next top event
wait_frame:     ldaa    sp_frame
wf_b1:          cmpa    sp_frame
                beq     wf_b1
                rts

; ---------------------------------------------------------------- the ISR
; the timer's event: the next band's mode, and the next event.  The VDG is
; written the same number of cycles into every event, so all four move
; together as the picture is put in place.
sp_isr:
                ldaa    TCSR            ; (clearing the flag: read TCSR ...)
                ldx     #sp_modes
                ldab    sp_phase
                abx
                ldaa    0,x
                staa    VDG
                if      DEBUG
                DBGA
                endif
                ldx     #sp_dts
                aslb
                abx
                ldd     OCR             ; (... then write OCR)
                addd    0,x
                std     OCR
                ldab    sp_phase
                bne     si_f0
                inc     sp_frame        ; (the top: a frame)
                bra     si_f1
si_f0:          cmpb    #1
                bne     si_f1
                inc     sp_low          ; (the beam leaves the CG6 band)
si_f1:          incb
                cmpb    #4
                bne     si_f2
                clrb
si_f2:          stab    sp_phase
                rti
sp_isr_end:
sp_dts:         fdb     TOP_LINES*LINE_CYCLES
                fdb     GND_LINES*LINE_CYCLES
                fdb     12*LINE_CYCLES
                fdb     FRAME_CYCLES-(TOP_LINES+GND_LINES+12)*LINE_CYCLES

; ------------------------------------------------------------- the ground
; ground: the ground's five rows for sp_pos.  A block row k is lit when
; bit 8 of (its depth + sp_pos) is set: depths from gd4/gd6 (below), so a
; band's rows thicken toward the viewer and stream down as sp_pos grows.
ground:         ldx     #gd4            ; (lit bits, a block row at a time,
                ldab    #10             ; ... into sp_bits, sp_bits+1)
                tst     sp_sg6
                beq     gr_f1
                ldx     #gd6
                ldab    #15
gr_f1:          stab    sp_n
                ldd     #0
                std     sp_bits
                std     sp_bits+2
gr_b1:          ldd     0,x             ; (a block row: lit?)
                addd    sp_pos
                inx
                inx
                lsra                    ; (bit 8 to carry)
                rol     sp_bits+3       ; (a 32-bit shift register: the
                rol     sp_bits+2       ; ... first row ends up highest)
                rol     sp_bits+1
                rol     sp_bits
                dec     sp_n
                bne     gr_b1
                ldx     #road4          ; the road's shape (or flat)
                ldaa    #$0F            ; ... and the block bits
                tst     sp_sg6
                beq     gr_f6
                ldx     #road6
                ldaa    #$3F
gr_f6:          staa    sp_fm
                tst     sp_road
                bne     gr_f7
                ldx     #roadflat
gr_f7:          stx     sp_dp
                ldx     #GROUND
                tst     sp_sg6
                bne     gr_sg6
                ldd     sp_bits+2       ; SG4: 10 bits, 2 a row; first in
                std     sp_t            ; ... bit 9
                ldab    #6              ; (to bits 15-6 of sp_t)
gr_b0:          asl     sp_t+1
                rol     sp_t
                decb
                bne     gr_b0
                ldaa    #5
                staa    sp_n
gr_b2:          ldaa    sp_color        ; ($80 + color x 16)
                asla
                asla
                asla
                asla
                oraa    #$80
                asl     sp_t+1          ; (upper half: bits 3, 2)
                rol     sp_t
                bcc     gr_f2
                oraa    #$0C
gr_f2:          asl     sp_t+1          ; (lower half: bits 1, 0)
                rol     sp_t
                bcc     gr_f3
                oraa    #$03
gr_f3:          jsr     road_row
                dec     sp_n
                bne     gr_b2
                rts
gr_sg6:         ldd     sp_bits+2       ; SG6: 15 bits, 3 a row; first in
                std     sp_t            ; ... bit 14: to bits 15-1
                asl     sp_t+1
                rol     sp_t
                ldaa    #5
                staa    sp_n
gr_b3:          clr     sp_c            ; (three block rows: bits 5-4,
                ldab    #3              ; ... 3-2, 1-0)
gr_b4:          asl     sp_c
                asl     sp_c
                asl     sp_t+1
                rol     sp_t
                bcc     gr_f5
                ldaa    sp_c
                oraa    #$03
                staa    sp_c
gr_f5:          decb
                bne     gr_b4
                ldaa    sp_color        ; ($80, + $40 for the pair's other
                lsra                    ; ... color)
                ldaa    #$80
                bcc     gr_f4
                oraa    #$40
gr_f4:          oraa    sp_c
                jsr     road_row
                dec     sp_n
                bne     gr_b3
                rts
; road_row: a row of the ground at X: A its cells' byte where wholly in
; the road (color and lit block rows); the road's descriptor at sp_dp
; (see tools/roadgen.py); X and sp_dp on
road_row:       staa    sp_full
                ldab    sp_fm           ; (the color part: a black cell)
                comb
                andb    sp_full
                stab    sp_cb
                anda    sp_fm           ; (the lit blocks)
                staa    sp_rb
                stx     sp_scr
                ldx     sp_dp
                ldab    0,x
                stab    sp_nb
                ldab    1,x
                stab    sp_ne
                inx
                inx
                stx     sp_dp
                ldx     sp_scr
                ldaa    sp_cb           ; black at the left,
                ldab    sp_nb
                bsr     fillb
                bsr     edges           ; ... the left edge,
                ldab    sp_nb           ; ... the road,
                addb    sp_ne
                aslb
                negb
                addb    #32
                ldaa    sp_full
                bsr     fillb
                bsr     edges           ; ... the right edge,
                ldaa    sp_cb           ; ... black at the right
                ldab    sp_nb
; fillb: X: B bytes of A; X on
fillb:          tstb
                beq     fb_r
fb_b1:          staa    0,x
                inx
                decb
                bne     fb_b1
fb_r:           rts
; edges: sp_ne edge cells at X, their masks from sp_dp; X, sp_dp on
edges:          ldab    sp_ne
                beq     fb_r
ed_b1:          stx     sp_scr
                ldx     sp_dp
                ldaa    0,x
                inx
                stx     sp_dp
                anda    sp_rb
                oraa    sp_cb
                ldx     sp_scr
                staa    0,x
                inx
                decb
                bne     ed_b1
                rts

#include "ground_road.inc"

; depths: D / (y + Y0), y a block row's middle scanline from the ground's
; top.  A band and its gap (512 units) span 512 (y + Y0)^2 / D scanlines;
; at the top they must span at least 2.5 block rows or the bands there are
; sampled too coarsely and seem to stream the wrong way (as a wagon wheel
; turns backward on film).  So for each mode: 2.5 block rows at the top
; (15 scanlines in SG4, 10 in SG6); at the bottom 40 scanlines in SG4 and
; 24 in SG6, so SG6's finer blocks show more bands (about 3.9 bands and
; gaps across the ground, to SG4's 2.5).
GD4             function y,265421/(y+86)
GD6             function y,532565/(y+100)
gd4:            fdb     GD4(3),GD4(9),GD4(15),GD4(21),GD4(27)
                fdb     GD4(33),GD4(39),GD4(45),GD4(51),GD4(57)
gd6:            fdb     GD6(2),GD6(6),GD6(10),GD6(14),GD6(18)
                fdb     GD6(22),GD6(26),GD6(30),GD6(34),GD6(38)
                fdb     GD6(42),GD6(46),GD6(50),GD6(54),GD6(58)

;------------------------------------------------------------ the sprites
; The CG6 band is redrawn only while the beam is away from it (from the
; ground event to the next frame's top: 142 scanlines, about 8,000 cycles),
; so the sprites never flicker or tear.  The sky is one color, so a sprite
; carries its own sky: the ship a column each side (it moves up to 4
; pixels a frame, erasing itself); the alien, and the ship shrinking at
; the level's end, skip their sky bytes and have their old place erased
; first.
SHIP_Y          equ     TOP_LINES-2-SHIP_H      ; the ship's top scanline
SHIP_XMAX       equ     84              ; (11 bytes stored from x / 4)
ROAD_IN         equ     (256-ROAD_TOPW)/4       ; the road's top: pixels in
RSHIP_XMIN      equ     ROAD_IN-4               ; ... the ship kept over it
RSHIP_XMAX      equ     128-ROAD_IN-SHIP_W+4    ; ... (its sky columns aside)
EYE_Y           equ     96              ; heights are measured up from here
                                        ; ... (far off, just over the ship)
VICSP           equ     224             ; the speed the ship leaves at

; sprites: the alien (if any) and the ship
sprites:        ldx     #sp_ast         ; the alien
                jsr     obj_erase
                tst     sp_aon
                beq     sr_ship
                ldab    sp_az           ; (its nearness step: size and
                ldx     #pz_size        ; ... 256 / distance)
                abx
                ldaa    0,x
                staa    sp_ok
                ldx     #pz_recip
                abx
                ldaa    0,x
                staa    sp_t
                ldab    sp_awx          ; (across: 64 + x / distance)
                bpl     sr_f1
                negb
sr_f1:          mul
                tst     sp_awx
                bpl     sr_f2
                nega
sr_f2:          adda    #64
                staa    sp_ocx
                ldaa    sp_t            ; (up: EYE_Y - height / distance)
                ldab    sp_awy
                mul
                nega
                adda    #EYE_Y
                staa    sp_ocy
                ldx     #al_desc
                stx     sp_od
                ldx     #sp_ast
                jsr     obj_draw
sr_ship:        tst     sp_vic          ; the ship: leaving?
                bne     sr_vic
                ldaa    #SHIP_Y         ; the ship
                ldab    #32
                mul
                addd    #SCREEN
                std     sp_t
                ldab    sp_sx
                lsrb
                lsrb
                clra
                addd    sp_t
                std     sp_t
                ldab    sp_sx
                andb    #3
                aslb
                ldx     #ship_tab
                abx
                ldx     0,x
                stx     sp_jmp+1
                ldx     sp_t
                jmp     sp_jmp
sr_vic:         ldx     #sp_sst         ; (leaving: shrinking, then gone)
                jsr     obj_erase
                ldaa    sp_vic
                cmpa    #4
                bcc     sr_r
                ldaa    sp_vk
                staa    sp_ok
                ldaa    sp_vx
                staa    sp_ocx
                ldaa    sp_vy
                staa    sp_ocy
                ldx     #sh_desc
                stx     sp_od
                ldx     #sp_sst
                jmp     obj_draw
sr_r:           rts

; obj_erase: X = an object's place (address, bytes, rows; rows 0: none):
; sky there, and none
obj_erase:      stx     sp_os
                ldab    3,x
                beq     oe_r
                stab    sp_n
                ldab    2,x
                stab    sp_c
                ldx     0,x
oe_b1:          ldab    sp_c
                ldaa    #$AA
oe_b2:          staa    0,x
                inx
                decb
                bne     oe_b2
                ldab    #32
                subb    sp_c
                abx
                dec     sp_n
                bne     oe_b1
                ldx     sp_os
                clr     3,x
oe_r:           rts

; obj_draw: X = an object's place (set here); sp_od its sprite (a _desc:
; code, widths, bytes, heights), sp_ok its size, sp_ocx / sp_ocy its
; middle.  Not drawn if its top would be above the screen.
obj_draw:       stx     sp_os
                ldx     sp_od           ; (its left: the middle less half
                ldx     2,x             ; ... its width, at least 0)
                ldab    sp_ok
                abx
                ldaa    sp_ocx
                ldab    0,x
                lsrb
                sba
                bcc     od_f1
                clra
od_f1:          staa    sp_ox
                ldx     sp_od           ; (its top)
                ldx     6,x
                ldab    sp_ok
                abx
                ldab    0,x
                stab    sp_oh
                lsrb
                ldaa    sp_ocy
                sba
                bcs     od_r
                ldab    #32             ; (its address)
                mul
                addd    #SCREEN
                std     sp_s
                ldab    sp_ox
                lsrb
                lsrb
                clra
                addd    sp_s
                std     sp_s
                ldx     sp_os           ; (the place, to erase next time)
                std     0,x
                ldaa    sp_oh
                staa    3,x
                ldx     sp_od
                ldx     4,x
                ldab    sp_ok
                abx
                ldaa    0,x
                ldx     sp_os
                staa    2,x
                ldab    sp_ok           ; (its code: size x 8 + shift x 2)
                aslb
                aslb
                ldaa    sp_ox
                anda    #3
                aba
                asla
                tab
                ldx     sp_od
                ldx     0,x
                abx
                ldx     0,x
                stx     sp_jmp+1
                ldx     sp_s
                jmp     sp_jmp
od_r:           rts

; ------------------------------------------------------------- the physics
; The alien flies on its own in three dimensions: across (sp_awx), height
; (sp_awy) and nearness (sp_az: 8.8 steps, 0 far, 64 upon you); its own
; speed ahead (sp_ava) against yours (sp_speed) sets whether you close on
; it or it gets away: nearness changes by (yours - its) / 2 a frame.  Got
; away, it's a speck on the horizon still to be run down.  Upon you: dead
; ahead you crash; anywhere else it zips past, and comes back from far
; ahead two seconds later.
move:           tst     sp_crash
                beq     mv_nc
                dec     sp_crash        ; crashing: the sky flashes
                ldaa    sp_crash
                anda    #4
                beq     mv_c1
                ldaa    #MODE_CG6|VDG_CSS
                bra     mv_c2
mv_c1:          ldaa    #MODE_CG6
mv_c2:          staa    sp_modes
                tst     sp_crash
                bne     mv_cr
                ldaa    #MODE_CG6
                staa    sp_modes
                jmp     new_round
mv_cr:          rts
mv_nc:          tst     sp_vic
                beq     mv_play
                jmp     victory
mv_play:        ldd     #SHIP_XMAX      ; (the ship's range: over the
                tst     sp_road         ; ... road's top, or the screen)
                beq     mv_f0
                ldd     #(RSHIP_XMIN<<8)|RSHIP_XMAX
mv_f0:          std     sp_xr
                ldab    sp_sx           ; (back in range, if the road
                cmpb    sp_xr           ; ... has just come on)
                bcc     mv_g1
                ldab    sp_xr
mv_g1:          cmpb    sp_xr+1
                bls     mv_g2
                ldab    sp_xr+1
mv_g2:          stab    sp_sx
                ldaa    joy
                bita    #J_LEFT
                beq     mv_f1
                ldab    sp_sx
                subb    #2
                bcs     mv_f1
                cmpb    sp_xr
                bcs     mv_f1
                stab    sp_sx
mv_f1:          bita    #J_RIGHT
                beq     mv_f2
                ldab    sp_sx
                addb    #2
                cmpb    sp_xr+1
                bhi     mv_f2
                stab    sp_sx
mv_f2:          tst     sp_aon          ; the alien
                bne     mv_a1
                dec     sp_atm          ; (gone: back in a while)
                beq     mv_new
                rts
mv_new:         jmp     alien_new
mv_a1:          dec     sp_ait          ; (its own steering)
                bne     mv_a2
                jsr     alien_steer
mv_a2:          ldaa    sp_frame        ; (toward its aims, every other
                lsra                    ; ... frame)
                bcs     mv_a4
                ldaa    sp_awx
                cmpa    sp_atx
                beq     mv_a3
                bgt     mv_h1
                inca
                bra     mv_h2
mv_h1:          deca
mv_h2:          staa    sp_awx
mv_a3:          ldaa    sp_awy
                cmpa    sp_aty
                beq     mv_a4
                bhi     mv_h3
                inca
                bra     mv_h4
mv_h3:          deca
mv_h4:          staa    sp_awy
mv_a4:          ldab    sp_ava          ; (nearness: + (yours - its) / 2)
                clra
                tstb
                bpl     mv_f3
                coma
mv_f3:          std     sp_t
                ldd     sp_speed
                subd    sp_t
                asra
                rorb
                addd    sp_az
                bpl     mv_f4
                ldd     #0              ; (got away: on the horizon)
mv_f4:          std     sp_az
                cmpa    #64
                bcs     mv_r
                ldaa    sp_sx           ; (upon you: dead ahead?)
                adda    #SHIP_W/2
                suba    #64
                suba    sp_awx
                bpl     mv_f5
                nega
mv_f5:          cmpa    #14
                bcc     mv_past
                ldaa    sp_awy
                cmpa    #16
                bcc     mv_past
                ldaa    #60             ; (a crash)
                staa    sp_crash
                clr     sp_aon
                ldd     #0
                std     sp_speed
                rts
mv_past:        clr     sp_aon          ; (it zips past)
                ldaa    #120
                staa    sp_atm
mv_r:           rts

; new_round: the ship in the middle, standing; an alien far off
new_round:      ldaa    #(128-SHIP_W)/2
                staa    sp_sx
                ldd     #0
                std     sp_speed
; alien_new: an alien far ahead
alien_new:      ldaa    #$FF
                staa    sp_aon
                ldd     #0
                std     sp_az
                jsr     rnd
                anda    #63
                suba    #32
                staa    sp_awx
                jsr     rnd
                anda    #31
                adda    #4
                staa    sp_awy
; alien_steer: the alien's new aims: its speed ahead (48-111, or now and
; then -48: it turns on you), a place across and a height, for 40-103
; frames
alien_steer:    jsr     rnd
                anda    #63
                adda    #48
                staa    sp_ava
                jsr     rnd
                cmpa    #24
                bcc     as_f1
                ldaa    #-48
                staa    sp_ava
as_f1:          jsr     rnd
                anda    #63
                suba    #32
                staa    sp_atx
                jsr     rnd
                anda    #31
                adda    #4
                staa    sp_aty
                jsr     rnd
                anda    #63
                adda    #40
                staa    sp_ait
                rts

; victory: the level's end.  1: the ship speeds up on its own; 2: it pulls
; away, shrinking a size every 8 frames, drifting to the middle; 3: at its
; smallest it swoops up, faster and faster, off the top; 4: a pause, then
; a new round.
victory:        ldaa    sp_vic
                cmpa    #1
                bne     vi_2
                ldd     sp_speed        ; 1: up to VICSP
                addd    #4
                std     sp_t
                subd    #VICSP
                bge     vi_1a
                ldd     sp_t
                std     sp_speed
vi_1a:          inc     sp_vt
                ldaa    sp_vt
                cmpa    #40
                bcs     vi_r
                ldaa    #SHIP_Y         ; (to 2: the ship's place now an
                ldab    #32             ; ... object's, to erase)
                mul
                addd    #SCREEN
                std     sp_t
                ldab    sp_sx
                lsrb
                lsrb
                clra
                addd    sp_t
                std     sp_sst
                ldd     #(11<<8)|SHIP_H
                std     sp_sst+2
                ldaa    #4
                staa    sp_vk
                ldaa    sp_sx
                adda    #SHIP_W/2
                staa    sp_vx
                ldaa    #SHIP_Y+SHIP_H/2
                staa    sp_vy
                clr     sp_vt
                inc     sp_vic
vi_r:           rts
vi_2:           cmpa    #2
                bne     vi_3
                inc     sp_vt           ; 2: pulling away
                ldaa    sp_vt
                anda    #7
                bne     vi_2a
                tst     sp_vk
                beq     vi_2b
                dec     sp_vk
vi_2a:          ldaa    sp_vx           ; (to the middle)
                cmpa    #64
                beq     vi_2c
                bhi     vi_2d
                inca
                bra     vi_2e
vi_2d:          deca
vi_2e:          staa    sp_vx
vi_2c:          ldaa    sp_vt           ; (and up a little)
                anda    #3
                bne     vi_r
                dec     sp_vy
                rts
vi_2b:          inc     sp_vic          ; (to 3)
                clr     sp_vt
                rts
vi_3:           cmpa    #3
                bne     vi_4
                inc     sp_vt           ; 3: the swoop: up 1 + t / 4 a
                ldab    sp_vt           ; ... frame
                lsrb
                lsrb
                incb
                ldaa    sp_vy
                sba
                bcs     vi_3a
                cmpa    #4
                bcs     vi_3a
                staa    sp_vy
                rts
vi_3a:          inc     sp_vic          ; (gone: to 4)
                clr     sp_vt
                rts
vi_4:           inc     sp_vt           ; 4: a pause
                ldaa    sp_vt
                cmpa    #90
                bcs     vi_r
                clr     sp_vic
                jmp     new_round

; rnd: A = a pseudo-random byte (an 8-bit LFSR)
rnd:            ldaa    sp_rnd
                bne     rn_f1
                inca
rn_f1:          lsla
                bcc     rn_f2
                eora    #$1D
rn_f2:          staa    sp_rnd
                rts

#include "ground_spr.inc"

; -------------------------------------------------------------- the score
; score: the score line's fields: speed, ground mode, color, CSS
;   "SPEED +000  SG4  COLOR 0  CSS 0 "
score:          ldx     #SCORE+6
                ldaa    #'+'
                ldab    sp_speed
                bpl     sc_f1
                ldaa    #'-'
sc_f1:          bsr     chr
                ldd     sp_speed        ; (|speed|)
                bpl     sc_f2
                coma
                comb
                addd    #1
sc_f2:          ldaa    #'0'-1          ; (hundreds)
sc_b1:          inca
                subb    #100
                bcc     sc_b1
                addb    #100
                bsr     chr
                ldaa    #'0'-1          ; (tens)
sc_b2:          inca
                subb    #10
                bcc     sc_b2
                addb    #10+'0'
                bsr     chr
                tba
                bsr     chr
                ldx     #SCORE+14
                ldaa    #'4'
                tst     sp_sg6
                beq     sc_f3
                ldaa    #'6'
sc_f3:          bsr     chr
                ldx     #SCORE+23
                ldaa    sp_color
                adda    #'0'
                bsr     chr
                ldx     #SCORE+30
                ldaa    #'0'
                tst     sp_css
                beq     sc_f4
                inca
sc_f4:
; chr: the character A at X (6847 internal, dark on green); X on
chr:            anda    #$3F
                oraa    sp_inv
                staa    0,x
                inx
                rts
; text: the string at D (0 ends it) from X
text:           std     sp_s
tx_b1:          stx     sp_t
                ldx     sp_s
                ldaa    0,x
                beq     tx_end
                inx
                stx     sp_s
                ldx     sp_t
                bsr     chr
                bra     tx_b1
tx_end:         rts
s_score:        fcc     "SPEED +000  SG4  COLOR 0  CSS 0 "
                fcb     0
s_cal:          fcc     "PUT THE PICTURE IN PLACE:       "
                fcc     "A S  UP, DOWN A SCANLINE        "
                fcc     "W Z  EARLIER, LATER A CPU CYCLE "
                fcc     "RIGHT: THE BOX AT THE TOP, EDGED"
                fcc     "TO THESE ROWS.  SPACE: GO       "
                fcc     "SPECKS UNDER THIS LINE? HOLD Z  "
                fcb     0

; ------------------------------------------------------------ the pictures
; cal_pic: the CG6 band in BUF: a box edged in red, striped green and
; yellow a scanline at a time (shown in the wrong mode the stripes coarsen)
cal_pic:        ldx     #BUF
                clrb
cp_b1:          ldaa    #$FF            ; (top and bottom: red)
                tstb
                beq     cp_f1
                cmpb    #TOP_LINES-1
                beq     cp_f1
                ldaa    #$00            ; (inside: green or yellow, red at
                bitb    #1              ; ... the sides)
                beq     cp_f0
                ldaa    #$55
cp_f0:          pshb                    ; (the row, then its edges)
                pshx
                bsr     fill32x
                pulx
                ldaa    0,x
                oraa    #$C0
                staa    0,x
                ldaa    31,x
                oraa    #$03
                staa    31,x
                ldab    #32
                abx
                pulb
                bra     cp_f2
cp_f1:          pshb
                bsr     fill32x
                pulb
cp_f2:          incb
                cmpb    #TOP_LINES
                bne     cp_b1
                rts
; fill32x: X: 32 bytes of A (B lost); X on
fill32x:        ldab    #32
fx_b1:          staa    0,x
                inx
                decb
                bne     fx_b1
                rts
; play_pic: the CG6 band in BUF: blue sky down to a yellow horizon
play_pic:       ldx     #BUF
                clrb
pp_b1:          ldaa    #$AA            ; (the sky: blue)
                cmpb    #HORIZON
                bcs     pp_f1
                ldaa    #$55            ; (the horizon: yellow)
                cmpb    #HORIZON
                beq     pp_f1
                clra                    ; (beyond it: green)
pp_f1:          pshb
                bsr     fill32x
                pulb
                incb
                cmpb    #TOP_LINES
                bne     pp_b1
                rts

; show: BUF to the CG6 band, around the ROM's hook (interrupts on: a
; missed event would lose the picture's place)
show:           ldx     #BUF            ; up to the hook
                stx     sp_src
                ldx     #SCREEN
                stx     sp_dst
                ldd     sp_hook
                subd    #SCREEN
                std     sp_n2
                bsr     cpy
                ldd     sp_src          ; past it
                addd    #3
                std     sp_src
                ldd     sp_dst
                addd    #3
                std     sp_dst
                ldd     #SCREEN+TOP_LINES*32
                subd    sp_dst
                std     sp_n2
; cpy: sp_n2 bytes from sp_src to sp_dst
cpy:            ldd     sp_n2
                beq     cy_r
                subd    #1
                std     sp_n2
                ldx     sp_src
                ldaa    0,x
                inx
                stx     sp_src
                ldx     sp_dst
                staa    0,x
                inx
                stx     sp_dst
                bra     cpy
cy_r:           rts

; ------------------------------------------------------------------- keys
; press: C set if key A ('@'-'_') went down since the last look; B its bit
; in sp_kprev
press:          stab    sp_c
                bsr     keydn
                bne     pr_up
                ldaa    sp_kprev        ; (down: new?)
                tab
                orab    sp_c
                stab    sp_kprev
                anda    sp_c
                bne     pr_no
                sec
                rts
pr_up:          ldaa    sp_c            ; (up)
                coma
                anda    sp_kprev
                staa    sp_kprev
pr_no:          clc
                rts
; keydn: Z set if key A ('@'-'_') is down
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
                lsra                    ; (its row: that bit)
                lsra
                lsra
                anda    #3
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

#include "input.asm"

                if      * > BUF
                error   "the code runs into BUF"
                endif
                if      BUF+TOP_LINES*32 > ISR
                error   "BUF runs into the ISR"
                endif

                org     BSS
sp_phase        rmb     1               ; the next event: 0 top, 1 ground,
                                        ; ... 2 score line, 3 border
sp_frame        rmb     1               ; frames (the top events)
sp_modes        rmb     4               ; each band's mode
sp_held         rmb     1               ; frames a key has been held
sp_kprev        rmb     1               ; G K X C R V down last time
sp_sg6          rmb     1               ; $FF: the ground in SG6
sp_css          rmb     1               ; $FF: CSS on the ground band
sp_color        rmb     1               ; the ground's color (0-7)
sp_speed        rmb     2
sp_pos          rmb     2
sp_bits         rmb     4               ; ground: lit block rows
sp_hook         rmb     2
sp_t            rmb     2
sp_s            rmb     2
sp_c            rmb     1
sp_n            rmb     1
sp_n2           rmb     2
sp_src          rmb     2
sp_dst          rmb     2
sp_road         rmb     1               ; $FF: the bands in a road
sp_fm           rmb     1               ; ground: a cell's block bits,
sp_dp           rmb     2               ; ... the road's descriptors,
sp_scr          rmb     2               ; ... the screen,
sp_full         rmb     1               ; ... a cell wholly in the road,
sp_cb           rmb     1               ; ... a black cell,
sp_rb           rmb     1               ; ... the row's lit blocks,
sp_nb           rmb     1               ; ... black cells a side,
sp_ne           rmb     1               ; ... edge cells a side
sp_inv          rmb     1               ; chr: $40 dark on green, 0 inverse
sp_low          rmb     1               ; ground events (the beam leaves CG6)
sp_lw           rmb     1
sp_jmp          rmb     3               ; JMP to a sprite's code
sp_sx           rmb     1               ; the ship's x (pixels)
sp_az           rmb     2               ; the alien: nearness (8.8 steps, 0-63)
sp_awx          rmb     1               ; ... across (signed)
sp_awy          rmb     1               ; ... height
sp_ava          rmb     1               ; ... its own speed ahead (signed)
sp_atx          rmb     1               ; ... its aims: across,
sp_aty          rmb     1               ; ... height,
sp_ait          rmb     1               ; ... frames till new ones
sp_aon          rmb     1               ; ... $FF: in play
sp_atm          rmb     1               ; ... frames till it's back
sp_ast          rmb     4               ; ... its place drawn
sp_sst          rmb     4               ; the ship's place drawn (leaving)
sp_crash        rmb     1               ; frames of a crash left
sp_vic          rmb     1               ; the level's end: its stage (0: none)
sp_vt           rmb     1               ; ... frames into it
sp_vk           rmb     1               ; ... the ship's size,
sp_vx           rmb     1               ; ... middle across,
sp_vy           rmb     1               ; ... and down
sp_od           rmb     2               ; obj_draw: the sprite,
sp_ok           rmb     1               ; ... its size,
sp_ocx          rmb     1               ; ... middle,
sp_ocy          rmb     1
sp_ox           rmb     1               ; ... left,
sp_oh           rmb     1               ; ... height
sp_os           rmb     2               ; ... the place
sp_rnd          rmb     1
sp_xr           rmb     2               ; the ship's range: least, most x
