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
;   A / S   move the split up / down a scanline (57 cycles)
;   W / Z   move it a CPU cycle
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
                clr     sp_keys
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
; the keys: a press moves the split (the next event, so all after it)
loop:
                jsr     kbd_read
                ldab    joy
                tba
                eora    sp_keys         ; (just pressed)
                anda    joy
                stab    sp_keys
                ldx     #-LINE_CYCLES
                bita    #J_LEFT         ; A: up a scanline
                bne     nudge
                ldx     #LINE_CYCLES
                bita    #J_RIGHT        ; S: down
                bne     nudge
                ldx     #-1
                bita    #J_UP           ; W: a cycle earlier
                bne     nudge
                ldx     #1
                bita    #J_DOWN         ; Z: a cycle later
                beq     loop
nudge:          stx     sp_t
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
; in the top 2K, one-pixel stripes of all four colors with a red line every
; eighth scanline; CG3 in the next 2K, a checkerboard of blue and red
; blocks 4 bytes (16 pixels) wide and 4 rows (8 scanlines) high
fill:
                ldx     #SCREEN
                clrb                    ; (the scanline)
fl_b1:          ldaa    #$1B            ; 00 01 10 11: the four colors
                bitb    #7
                bne     fl_f1
                ldaa    #$FF            ; (a red line)
fl_f1:          bsr     fl_row
                incb
                cmpb    #SPLIT_LINES
                bne     fl_b1
                clrb                    ; (the CG3 row)
fl_b2:          pshb
                stx     sp_t
                ldaa    #$AA            ; blue
                bitb    #4
                beq     fl_f2
                ldaa    #$FF            ; red
fl_f2:          ldab    #8              ; 8 blocks of 4 bytes
fl_b3:          staa    0,x
                staa    1,x
                staa    2,x
                staa    3,x
                inx
                inx
                inx
                inx
                eora    #$55            ; (blue <-> red)
                decb
                bne     fl_b3
                pulb
                incb
                cmpb    #64
                bne     fl_b2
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
sp_keys         rmb     1               ; the keys down last time
sp_t            rmb     2
