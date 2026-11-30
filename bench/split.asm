; split.asm: more than the MC-10's 4K picture allows, on an unmodified
; MC-10 (with Tandy's 16K pack: build split20k.c10, CLOADM; or with an
; MCX32-SD: split4k.bin), by changing the VDG's mode part-way down the
; screen.
;
; The VDG sees only the MC-10's 4K of internal RAM, so a 6K screen (CG6,
; RG6) shows its bottom third as a repeat of the top.  But the 6847 makes
; its addresses with a running counter, a row's bytes at a time, so its
; mode can change in mid-picture and the new mode goes on from there: a
; band of CG6 at the top (32 bytes a scanline) over a band of a thriftier
; mode fills the screen with up to 4096 bytes of distinct data:
;
;   1   CG6  64 scanlines over CG3 128 (16 bytes a scanline: 128x2 rows)
;   2   CG6  96 over CG2 96 (32-byte rows, 3 scanlines each)
;   3   CG6 114 over RG1 78 (16-byte rows, 3 scanlines each; 2 colors)
;   4   CG6 120 over text 72 (32 characters a row, 12 scanlines each)
;
; (Text under graphics: how the 6847 starts its 12-scanline character
; rows part-way down the picture isn't documented; the emulator guesses.)
;
; The MC-10 gives the program no sign of where the beam is (the VDG's FS
; isn't connected), but the CPU and the VDG run off the same crystal and a
; frame is exactly FRAME_CYCLES (14,934) CPU cycles, 262 scanlines of 57.
; So the timer's output compare interrupt, once in step with the picture,
; stays in step: two events a frame, the band's mode at the top and the
; next mode at the split.  Where the frame starts relative to the timer is
; down to chance at power-up, so the picture is put in place by eye:
;
;   A / S   held: move the picture up / down, a scanline a frame (57
;           cycles), four a frame after half a second
;   W / Z   held: move it a CPU cycle every few frames (where in the
;           scanline the mode changes: right, it's in the line's blank)
;   1-4     the layouts above (the place set is kept)
;   5       the hook's scanline as a rule, or not (see below)
;   6       the hook: JMP $7E7E or JMP $8000
;
; The picture shows when it's right: red diagonals run straight across
; the split (off by a scanline, they jog 2 pixels there); above it fine
; stripes (a scanline each) fill a red-edged box, exactly the CG6 band;
; below, a box with all four edges (its bottom edge only when right; the
; text layout: six rows of text).  Far off, the stripes coarsen (CG6's
; data shown in the other mode) or the lower box squashes or loses an
; edge.
;
; On a stock ROM the timer's interrupt goes through a hook in internal RAM
; ($4206: in the CG6 band, scanline 16).  sp_isr is copied to $7E7E, so
; the hook is JMP $7E7E: three bytes alike, a dash of 12 pixels (yellow,
; red, red, blue, three times), which the whole scanline repeats as a
; rule with key 5.  In test builds each event writes its mode to
; the debug port, so the emulator's log gives the scanline it happened on.
; Video only: no sound.

#include "layout.inc"

LINE_CYCLES     equ     57              ; a scanline (FRAME_CYCLES / 262)
MODE_CG6        equ     VDG_AG|VDG_GM2|VDG_GM1
MODE_CG3        equ     VDG_AG|VDG_GM2
MODE_CG2        equ     VDG_AG|VDG_GM1
MODE_RG1        equ     VDG_AG|VDG_GM0
MODE_TEXT       equ     0
BUF             equ     CODE+$1000      ; a picture is drawn here (4K), then
                                        ; ... copied to the screen
ISR             equ     $7E7E           ; sp_isr runs here: its hook is then
                                        ; ... JMP $7E7E, three bytes alike
ISR2            equ     $8000           ; ... or here (key 6): JMP $8000,
                                        ; ... only 5 pixels not green

                org     CODE

start:
                sei
                lds     #STACK_TOP
                clr     sp_phase
                clr     sp_held
                clr     sp_frame
                ldaa    #1              ; layout 1 to start
                staa    sp_want
                ldx     #0              ; (no hook yet)
                stx     sp_hook
                clr     sp_rule
                clr     sp_dkey
                ldx     #sp_isr         ; sp_isr to ISR (its branches are
                stx     sp_src          ; ... relative)
                ldx     #ISR
                stx     sp_dst
                ldd     #sp_isr_end-sp_isr
                std     sp_n2
                jsr     cp_b1
                ldx     #sp_isr         ; (and to ISR2)
                stx     sp_src
                ldx     #ISR2
                stx     sp_dst
                ldd     #sp_isr_end-sp_isr
                std     sp_n2
                jsr     cp_b1
                jsr     layout
                ldx     VEC_OCF         ; the RAM hook the ROM's vector uses
                ldaa    #$7E            ; JMP sp_isr (on a stock ROM it is in
                staa    0,x             ; ... the picture: layout redraws it)
                ldd     #ISR
                std     1,x
                stx     sp_hook
                ldaa    #MODE_CG6
                staa    VDG
                ldd     FRC             ; the first event soon
                addd    #1000
                std     OCR
                ldaa    TCSR            ; (clear a stale flag: read, then
                ldd     OCR             ; write OCR)
                std     OCR
                ldaa    #TCSR_EOCI
                staa    TCSR
                cli
; the keys, once a frame: one held moves the picture (the next event, so
; all after it); 1-4 choose the layout
loop:           ldaa    sp_frame        ; (a frame: the next top event)
lp_b1:          cmpa    sp_frame
                beq     lp_b1
                jsr     kbd_read
                jsr     digit_key       ; 1-4: a layout, 5: the rule
                cmpa    sp_dkey         ; (once a press)
                beq     lp_f0
                staa    sp_dkey
                tsta
                beq     lp_f0
                cmpa    #6
                bne     lp_f01
                ldx     sp_hook         ; 6: the hook's other address
                ldd     #ISR2
                subd    1,x
                bne     lp_f02
                ldd     #ISR
                bra     lp_f03
lp_f02:         ldd     #ISR2
lp_f03:         std     1,x             ; (one instruction: no interrupt
                bra     lp_f0           ; ... between its bytes)
lp_f01:         cmpa    #5
                bne     lp_f00
                com     sp_rule
                ldaa    sp_cur
                staa    sp_want
                jsr     layout
                bra     lp_f0
lp_f00:
                cmpa    sp_cur
                beq     lp_f0
                staa    sp_want
                jsr     layout
lp_f0:          ldaa    joy
                anda    #J_LEFT|J_RIGHT|J_UP|J_DOWN
                bne     lp_f1
                clr     sp_held         ; (none held)
                jmp     loop
lp_f1:          inc     sp_held         ; (frames held: to 255)
                bne     lp_f2
                dec     sp_held
lp_f2:          ldab    sp_held
                ldx     #LINE_CYCLES    ; a scanline a frame,
                cmpb    #30
                bcs     lp_f3
                ldx     #4*LINE_CYCLES  ; ... four after half a second
lp_f3:          bita    #J_LEFT         ; A: up
                beq     lp_f4
                stx     sp_t
                ldd     #0
                subd    sp_t
                bra     nudge
lp_f4:          bita    #J_RIGHT        ; S: down
                beq     lp_f5
                stx     sp_t            ; (D = X)
                ldd     sp_t
                bra     nudge
lp_f5:          andb    #3              ; W / Z: a cycle every fourth frame
                cmpb    #1
                beq     lp_f6
                jmp     loop
lp_f6:
                bita    #J_UP           ; W: a cycle earlier
                bne     lp_w
                ldd     #1              ; Z: later
                bra     nudge
lp_w:           ldd     #-1
nudge:          std     sp_t
                sei
                ldd     OCR
                addd    sp_t
                std     OCR
                cli
                jmp     loop

; digit_key: A = 1-6 if that key is down (Z clear), else 0 (Z set)
digit_key:      ldab    #$FD            ; column 1 ('1')
                ldaa    #1
dk_b1:          stab    P1DAT
                pshb
                ldab    KBD
                andb    #$10            ; (row 4: 0-7)
                pulb
                beq     dk_hit
                sec                     ; (the next column, the next digit)
                rolb
                inca
                cmpa    #7
                bne     dk_b1
                clra
dk_hit:         ldab    #$FF
                stab    P1DAT
                tsta
                rts

; the timer's event: the mode for the scanlines from here, and the next
; event.  At the top a new layout (sp_want's numbers) takes over, so the
; two events of a frame always agree.
sp_isr:
                ldaa    TCSR            ; (clearing the flag: read TCSR ...)
                ldab    sp_phase
                bne     si_low
                ldaa    sp_mtop         ; the top of the picture
                staa    VDG
                ldd     OCR             ; (... then write OCR)
                addd    sp_tos
                std     OCR
                inc     sp_phase
                inc     sp_frame
                ldd     sp_tos          ; (this frame's split, for the other
                std     sp_tos_now      ; ... event)
                if      DEBUG
                ldaa    sp_mtop
                DBGA
                endif
                rti
si_low:         ldaa    sp_mlow         ; the split: the lower band's mode
                staa    VDG
                ldd     #FRAME_CYCLES
                subd    sp_tos_now
                addd    OCR
                std     OCR
                clr     sp_phase
                if      DEBUG
                ldaa    sp_mlow
                DBGA
                endif
                rti
sp_isr_end:

; ---------------------------------------------------------------- layouts
; a layout: CG6 scanlines, the lower band's mode, its rows, bytes a row,
; scanlines a row, and its drawing
LAYOUT          macro   lines,mode,rows,bytes,reps,draw
                fcb     lines, mode, rows, bytes, reps
                fdb     draw
                endm
layouts:        LAYOUT  64,MODE_CG3,64,32,2,low_box2
                LAYOUT  96,MODE_CG2,32,32,3,low_box2
                LAYOUT  114,MODE_RG1,26,16,3,low_box1
                LAYOUT  120,MODE_TEXT,6,32,12,low_text

; layout: sp_want's layout: drawn (the interrupts' modes and split set as
; it takes over at the next top).  The interrupts go on all the while: a
; missed event would lose the place (the timer's next match is a whole
; count of 65,536 cycles on, not a whole number of frames).  So the
; picture is drawn in BUF and copied to the screen around the stock ROM's
; hook at $4206.
layout:
                ldaa    sp_want
                staa    sp_cur
                deca
                ldab    #7
                mul
                addd    #layouts
                std     sp_lay
                ldx     sp_lay
                ldab    0,x             ; CG6 scanlines
                stab    sp_lines
                ldaa    #LINE_CYCLES
                mul
                std     sp_tos_new
                ldx     sp_lay
                ldaa    1,x
                staa    sp_mlow_new
                jsr     top_box         ; the CG6 band
                ldx     sp_lay
                ldx     5,x
                jsr     0,x             ; the lower band
                tst     sp_rule         ; the rule: the hook's scanline all
                beq     ly_r0           ; ... $7E (if the hook is in the
                ldd     sp_hook         ; ... screen)
                subd    #SCREEN
                bcs     ly_r0
                cmpa    #$10
                bcc     ly_r0
                andb    #$E0
                addd    #BUF
                std     sp_t
                ldx     sp_t
                ldaa    #$7E
                ldab    #32
ly_r1:          staa    0,x
                inx
                decb
                bne     ly_r1
ly_r0:
                ldx     #SCREEN         ; the copy: up to the hook (if it
                ldd     sp_hook         ; ... lies in the screen),
                subd    #SCREEN
                bcs     ly_f0
                cmpa    #$10
                bcs     ly_f1
ly_f0:          ldd     #$1000          ; (no hook in it: all)
ly_f1:          bsr     copy
                ldd     sp_hook         ; ... and from just past it
                subd    #SCREEN
                bcs     ly_f2
                cmpa    #$10
                bcc     ly_f2
                addd    #3
                std     sp_t
                addd    #SCREEN
                std     sp_s
                ldd     #$1000
                subd    sp_t
                ldx     sp_s
                bsr     copy
ly_f2:          tpa                     ; (the new numbers, together)
                psha
                sei
                ldaa    #MODE_CG6
                staa    sp_mtop
                ldaa    sp_mlow_new
                staa    sp_mlow
                ldd     sp_tos_new
                std     sp_tos
                pula
                tap
                rts
; copy: D bytes from BUF + (X - SCREEN) to X
copy:           std     sp_n2
                stx     sp_dst
                ldd     sp_dst
                subd    #SCREEN
                addd    #BUF
                std     sp_src
cp_b1:          ldd     sp_n2
                beq     cp_r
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
                bra     cp_b1
cp_r:           rts

; top_box: the CG6 band (4 pixels a byte: green, yellow, blue, red): a box
; edged in red, striped green and yellow a scanline at a time; a vernier
; of red diagonals (x = 2y + 64 mod 128), 2 pixels wide
top_box:
                ldx     #BUF
                clrb                    ; (the scanline)
tb_b1:          ldaa    #$FF            ; (the top and bottom edges: red)
                tstb
                beq     tb_f1
                incb
                cmpb    sp_lines
                beq     tb_f0
                decb
                bitb    #1              ; (inside: stripes a scanline high,
                pshb                    ; ... green and yellow, red at the
                beq     tb_g1           ; ... sides: shown in a coarser mode
                ldaa    #$D5            ; ... by mistake, they coarsen)
                ldab    #$57            ; (11 01 01 01, 01 01 01 11)
                bra     tb_g2
tb_g1:          ldaa    #$C0            ; (11 00 00 00, 00 00 00 11)
                ldab    #$03
tb_g2:          jsr     row_mid
                pulb
                bra     tb_f2
tb_f0:          decb
                ldaa    #$FF
tb_f1:          jsr     row32
tb_f2:          incb
                cmpb    sp_lines
                bne     tb_b1
                ldx     #BUF            ; the vernier
                clrb
tb_b5:          pshb
                aslb
                addb    #64
                ldaa    #2
                jsr     plot2
                pulb
                incb
                cmpb    sp_lines
                bne     tb_b5
                rts

; low_box2: a lower band of 2-bit pixels (CG3, CG2: 32-byte rows): a blue
; box edged in yellow; the vernier on (x at its rows' first scanline,
; as wide as a row's step)
low_box2:
                bsr     low_start
                clrb                    ; (the row)
lb_b1:          ldaa    #$55            ; (the top and bottom edges: yellow)
                tstb
                beq     lb_f1
                incb
                cmpb    sp_rows
                beq     lb_f0
                decb
                pshb
                ldaa    #$6A            ; (inside: blue, yellow at the sides:
                ldab    #$A9            ; ... 01 10 10 10, 10 10 10 01)
                jsr     row_mid
                pulb
                bra     lb_f2
lb_f0:          decb
                ldaa    #$55
lb_f1:          jsr     row32
lb_f2:          incb
                cmpb    sp_rows
                bne     lb_b1
                bsr     low_start       ; the vernier
                clrb
lb_b5:          pshb
                bsr     low_x           ; (B: x, A: its width)
                jsr     plot2
                pulb
                incb
                cmpb    sp_rows
                bne     lb_b5
                rts

; low_box1: a lower band of 1-bit pixels (RG1: 16-byte rows, 128 pixels):
; a box edged in green (1), dark inside; the vernier
low_box1:
                bsr     low_start
                clrb
l1_b1:          ldaa    #$FF            ; (the top and bottom edges)
                tstb
                beq     l1_f1
                incb
                cmpb    sp_rows
                beq     l1_f0
                decb
                ldaa    #$80            ; (inside: dark, edged at the sides)
                staa    0,x
                ldaa    #$01
                staa    15,x
                clra
                pshb
                ldab    #14
                inx
l1_b2:          staa    0,x
                inx
                decb
                bne     l1_b2
                inx
                pulb
                bra     l1_f2
l1_f0:          decb
                ldaa    #$FF
l1_f1:          pshb
                ldab    #16
l1_b3:          staa    0,x
                inx
                decb
                bne     l1_b3
                pulb
l1_f2:          incb
                cmpb    sp_rows
                bne     l1_b1
                bsr     low_start       ; the vernier
                clrb
l1_b5:          pshb
                bsr     low_x
                jsr     plot1
                pulb
                incb
                cmpb    sp_rows
                bne     l1_b5
                rts

; low_start: X = the lower band's first byte; sp_rows, sp_bytes, sp_reps
low_start:      ldx     sp_lay
                ldaa    2,x
                staa    sp_rows
                ldaa    3,x
                staa    sp_bytes
                ldaa    4,x
                staa    sp_reps
                ldab    sp_lines        ; (BUF + 32 x the CG6 scanlines)
                ldaa    #32
                mul
                addd    #BUF
                std     sp_t
                ldx     sp_t
                rts
; low_x: B = a lower row: B = the vernier's x at its first scanline
; (2 x (CG6 scanlines + row x scanlines a row) + 64), A = its width (2 x
; scanlines a row)
low_x:          ldaa    sp_reps
                mul                     ; (B: row x reps, fits a byte here)
                addb    sp_lines
                aslb
                addb    #64
                ldaa    sp_reps
                asla
                rts

; low_text: six rows of text under the CG6 band
low_text:
                bsr     low_start
                ldd     #s_text
                std     sp_s
lt_b1:          stx     sp_t
                ldx     sp_s
                ldaa    0,x
                beq     lt_r
                inx
                stx     sp_s
                ldx     sp_t
                anda    #$3F            ; (6847 internal characters, shown
                oraa    #$40            ; ... dark on green)
                staa    0,x
                inx
                bra     lt_b1
lt_r:           rts
s_text:         fcc     "  TEXT ROWS UNDER THE CG6 BAND  "
                fcc     "  32 CHARACTERS, 12 SCANLINES   "
                fcc     "  EACH: 6 ROWS COST 192 BYTES   "
                fcc     "  SO CG6 GETS 120 SCANLINES     "
                fcc     "  A S  W Z  MOVE   1-4 LAYOUTS  "
                fcc     "--------------------------------"
                fcb     0

; row32: X: 32 bytes of A; X on
row32:          pshb
                ldab    #32
r3_b1:          staa    0,x
                inx
                decb
                bne     r3_b1
                pulb
                rts
; row_mid: X: a 32-byte row inside a box: A (its left edge byte), 30 of
; its inside (A's last pixel's color throughout), B (its right edge); X on
row_mid:        staa    0,x
                stab    31,x
                anda    #$03
                staa    sp_c
                asla
                asla
                oraa    sp_c
                staa    sp_c
                asla
                asla
                asla
                asla
                oraa    sp_c
                ldab    #30
                inx
rm_b1:          staa    0,x
                inx
                decb
                bne     rm_b1
                inx
                rts

; plot2: in the 32-byte row at X (2-bit pixels), A red pixels from B (mod
; 128); X on to the next row (sp_bytes on in a lower band, 32 above)
plot2:          stx     sp_t
                staa    sp_n
p2_b0:          pshb
                andb    #127
                pshb
                lsrb
                lsrb
                abx
                pulb
                andb    #3
                ldaa    #$C0
p2_b1:          tstb
                beq     p2_f1
                lsra
                lsra
                decb
                bra     p2_b1
p2_f1:          oraa    0,x
                staa    0,x
                ldx     sp_t
                pulb
                incb
                dec     sp_n
                bne     p2_b0
                ldab    #32
                abx
                rts
; plot1: in the 16-byte row at X (1-bit pixels), A lit pixels from B (mod
; 128); X on 16
plot1:          stx     sp_t
                staa    sp_n
p1_b0:          pshb
                andb    #127
                pshb
                lsrb
                lsrb
                lsrb
                abx
                pulb
                andb    #7
                ldaa    #$80
p1_b1:          tstb
                beq     p1_f1
                lsra
                decb
                bra     p1_b1
p1_f1:          oraa    0,x
                staa    0,x
                ldx     sp_t
                pulb
                incb
                dec     sp_n
                bne     p1_b0
                ldab    #16
                abx
                rts

#include "input.asm"

                org     BSS
sp_phase        rmb     1               ; the next event: 0 the top, 1 the split
sp_held         rmb     1               ; frames a key has been held
sp_frame        rmb     1               ; frames (the top events)
sp_want         rmb     1               ; the layout asked for (1-4)
sp_cur          rmb     1               ; the layout drawn
sp_lay          rmb     2               ; its numbers
sp_lines        rmb     1               ; its CG6 scanlines
sp_rows         rmb     1               ; its lower band: rows,
sp_bytes        rmb     1               ; ... bytes a row,
sp_reps         rmb     1               ; ... scanlines a row
sp_mtop         rmb     1               ; the interrupts: the top's mode,
sp_mlow         rmb     1               ; ... the split's,
sp_tos          rmb     2               ; ... cycles from the top to the split
sp_tos_now      rmb     2               ; ... (this frame's)
sp_tos_new      rmb     2
sp_mlow_new     rmb     1
sp_hook         rmb     2               ; the ROM's interrupt hook
sp_t            rmb     2
sp_s            rmb     2
sp_c            rmb     1
sp_n            rmb     1
sp_n2           rmb     2               ; copy
sp_src          rmb     2
sp_dst          rmb     2
sp_rule         rmb     1               ; $FF: the hook's scanline a rule
sp_dkey         rmb     1               ; the digit key down last frame
