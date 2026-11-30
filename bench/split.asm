; split.asm: a full-height picture on a stock (4K) MC-10, a CG6 band over a
; CG3 one, by changing the VDG's mode part-way down the screen.
;
; The VDG sees only the MC-10's 4K of internal RAM, so a 6K screen (CG6,
; RG6) shows its bottom third as a repeat of the top.  But the 6847 makes
; its addresses with a running counter, a row's bytes at a time, so its
; mode can change in mid-picture and the new mode goes on from there: 64
; scanlines of CG6 (32 bytes each: 2K) and then 128 of CG3 (32 bytes every
; second scanline: 2K) fill the screen with 4K of distinct data.
;
; The MC-10 gives the program no sign of where the beam is (the VDG's FS
; isn't connected), but the CPU and the VDG run off the same crystal and a
; frame is exactly FRAME_CYCLES (14,934) CPU cycles, 262 scanlines of 57.
; So the timer's output compare interrupt, once in step with the picture,
; stays in step: two events a frame, CG6 at the top and CG3 64 scanlines
; later.  Where the frame starts relative to the timer is down to chance at
; power-up, so the split is put in place by eye:
;
;   A / S   held: move the picture up / down, a scanline a frame (57
;           cycles), four a frame after half a second
;   W / Z   held: move it a CPU cycle every few frames (where in the
;           scanline the mode changes: right, it's in the line's blank)
;
; The picture shows when it's right: red diagonals run straight across
; the split (off by a scanline, they jog 2 pixels there); above it fine
; stripes (a scanline each) fill a red-edged box, exactly the top third;
; below, a blue box with all four yellow edges.  Far off, the stripes
; coarsen (CG6's data shown in CG3) or the blue box squashes or loses an
; edge.
;
; In test builds each event writes its mode to the debug port, so the
; emulator's log gives the scanline it happened on.  Video only: no sound.

#include "layout.inc"

LINE_CYCLES     equ     57              ; a scanline (FRAME_CYCLES / 262)
SPLIT_LINES     equ     64              ; scanlines of CG6 at the top
TO_CG3          equ     SPLIT_LINES*LINE_CYCLES
TO_CG6          equ     FRAME_CYCLES-TO_CG3
MODE_CG6        equ     VDG_AG|VDG_GM2|VDG_GM1
MODE_CG3        equ     VDG_AG|VDG_GM2

                org     CODE

start:
                sei
                lds     #STACK_TOP
                jsr     fill
                ldx     VEC_OCF         ; the RAM hook the ROM's vector uses
                ldaa    #$7E            ; JMP sp_isr
                staa    0,x
                ldd     #sp_isr
                std     1,x
                clr     sp_phase
                clr     sp_held
                clr     sp_frame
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
; all after it)
loop:           ldaa    sp_frame        ; (a frame: the next CG6 event)
lp_b1:          cmpa    sp_frame
                beq     lp_b1
                jsr     kbd_read
                ldaa    joy
                anda    #J_LEFT|J_RIGHT|J_UP|J_DOWN
                bne     lp_f1
                clr     sp_held         ; (none held)
                bra     loop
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
                bne     loop
                ldd     #-1
                bita    #J_UP           ; W: a cycle earlier
                bne     nudge
                ldd     #1              ; Z: later
nudge:          std     sp_t
                sei
                ldd     OCR
                addd    sp_t
                std     OCR
                cli
                bra     loop

; the timer's event: the mode for the scanlines from here, and the next event
sp_isr:
                ldaa    TCSR            ; (clearing the flag: read TCSR ...)
                ldab    sp_phase
                bne     si_cg3
                ldaa    #MODE_CG6       ; the top of the picture: CG6
                staa    VDG
                ldd     OCR             ; (... then write OCR)
                addd    #TO_CG3
                std     OCR
                inc     sp_phase
                inc     sp_frame
                if      DEBUG
                ldaa    #MODE_CG6
                DBGA
                endif
                rti
si_cg3:         ldaa    #MODE_CG3       ; 64 scanlines on: CG3
                staa    VDG
                ldd     OCR
                addd    #TO_CG6
                std     OCR
                clr     sp_phase
                if      DEBUG
                ldaa    #MODE_CG3
                DBGA
                endif
                rti

; the picture: CG6 (4 pixels a byte, colors 0-3: green, yellow, blue, red)
; in the top 2K, 64 scanlines: a box edged in red, striped green and yellow
; a scanline at a time; CG3 in the next 2K, 64 rows of 2 scanlines: a blue
; box edged in yellow
fill:
                ldx     #SCREEN
                clrb                    ; (the scanline)
fl_b1:          ldaa    #$FF            ; (the top and bottom edges: red)
                tstb
                beq     fl_f1
                cmpb    #SPLIT_LINES-1
                beq     fl_f1
                bitb    #1              ; (inside: stripes a scanline high,
                pshb                    ; ... green and yellow, red at the
                beq     fl_g1           ; ... sides: shown in CG3 by mistake
                ldaa    #$D5            ; ... they'd be twice as coarse)
                ldab    #$57            ; (11 01 01 01, 01 01 01 11)
                bra     fl_g2
fl_g1:          ldaa    #$C0            ; (11 00 00 00, 00 00 00 11)
                ldab    #$03
fl_g2:          bsr     fl_mid
                pulb
                bra     fl_f2
fl_f1:          jsr     fl_row
fl_f2:          incb
                cmpb    #SPLIT_LINES
                bne     fl_b1
                clrb                    ; (the CG3 row)
fl_b2:          ldaa    #$55            ; (the top and bottom edges: yellow)
                tstb
                beq     fl_f3
                cmpb    #63
                beq     fl_f3
                pshb
                ldaa    #$6A            ; (inside: blue, yellow at the sides:
                ldab    #$A9            ; ... 01 10 10 10, 10 10 10 01)
                jsr     fl_mid
                pulb
                bra     fl_f4
fl_f3:          jsr     fl_row
fl_f4:          incb
                cmpb    #64
                bne     fl_b2
; a vernier: red diagonals across both bands, 2 pixels on a scanline
; (x = 2y + 64 mod 128, so they cross the split mid-picture): straight
; when the split is right, a jog of 2 pixels a scanline off when it isn't
                ldx     #SCREEN         ; CG6: scanline y, x = 2y + 64
                clrb
fl_b5:          pshb
                aslb
                addb    #64
                ldaa    #2              ; (2 pixels wide)
                jsr     fl_plot
                pulb
                incb
                cmpb    #SPLIT_LINES
                bne     fl_b5
                clrb                    ; CG3: row r is scanlines 64 + 2r
fl_b6:          pshb                    ; ... and 65 + 2r: x = 4r + 64
                aslb
                aslb
                addb    #64
                ldaa    #4              ; (4 wide: it steps 4 a row)
                jsr     fl_plot
                pulb
                incb
                cmpb    #64
                bne     fl_b6
                rts
; fl_plot: in the row at X, A red pixels from B (mod 128); X on to the
; next row
fl_plot:        stx     sp_t
                staa    sp_n
fp_b0:          bsr     fp_one
                incb
                dec     sp_n
                bne     fp_b0
                ldx     sp_t
                ldab    #32
                abx
                rts
fp_one:         pshb
                andb    #127
                pshb
                lsrb                    ; (its byte)
                lsrb
                abx
                pulb
                andb    #3              ; (its place in it)
                ldaa    #$C0
fp_b1:          tstb
                beq     fp_f1
                lsra
                lsra
                decb
                bra     fp_b1
fp_f1:          oraa    0,x
                staa    0,x
                ldx     sp_t
                pulb
                rts
; fl_mid: X: a row inside a box: A (its left edge byte), 30 of its inside
; (A's last pixel's color throughout), B (its right edge)
fl_mid:         staa    0,x
                stab    31,x
                anda    #$03            ; (the inside's color: the left
                staa    sp_t            ; ... byte's last pixel, four times)
                asla
                asla
                oraa    sp_t
                staa    sp_t
                asla
                asla
                asla
                asla
                oraa    sp_t
                ldab    #30
                inx
fm_b1:          staa    0,x
                inx
                decb
                bne     fm_b1
                inx
                rts
fl_row:         pshb                    ; X: 32 bytes of A
                ldab    #32
fr_b1:          staa    0,x
                inx
                decb
                bne     fr_b1
                pulb
                rts

#include "input.asm"

                org     BSS
sp_phase        rmb     1               ; the next event: 0 CG6, 1 CG3
sp_held         rmb     1               ; frames a key has been held
sp_frame        rmb     1               ; frames (the CG6 events)
sp_t            rmb     2
sp_n            rmb     1
