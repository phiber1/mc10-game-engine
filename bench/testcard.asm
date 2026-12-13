; testcard.asm: an RG6 artifact-color test card: 48 swatches of byte
; patterns, for photos on real displays (TVs, composite monitors,
; CoCoVGA, HDMI), to learn which dithers and patterns each shows, and as
; what.  Each swatch is labelled with its bytes: "AA" every line AA,
; "1144" the even lines 11, the odd lines 44.  SPACE: the other color set
; (CSS 1, then 0).  make run-testcard; build/testcard.bin from an SD card
; or by any other means (it runs on a stock ROM too)
;
; The rows: solids, a byte of all four colors each way, wide stripes;
; two colors alternating along the line (both phases, two rows); pair
; checkerboards; alternate lines and diagonals; one pair in four.  On a
; TV the dots blend (finer patterns: grays and tints); a digital adapter
; shows them its own way: the photos tell
#include "layout.inc"
                org     CODE
start:          sei
                lds     #STACK_TOP
                jsr     gfx_init
                jsr     frame_init
                ldaa    #1
                staa    css
                jsr     card
tc_b1:          jsr     frame_wait      ; SPACE: the other color set
                jsr     kbd_read
                ldaa    joy
                anda    #J_FIRE
                cmpa    held
                beq     tc_b1
                staa    held
                tsta
                beq     tc_b1
                ldaa    css
                eora    #1
                staa    css
                jsr     gfx_css
                jsr     title
                bra     tc_b1
; card: the title, then each swatch: its label, 20 lines of its bytes
card:           jsr     title
                ldx     #swatches
                stx     sw
                ldd     #TXT_AT(9,0)    ; (the first label's place)
                std     lab
                clr     col
cd_b1:          ldx     sw
                ldaa    0,x
                staa    even
                ldaa    1,x
                staa    odd
                inx
                inx
                stx     sw
                ldaa    #TXT_WHITE      ; (the label: 4 characters,
                ldab    col             ; ... white and orange in turn,
                                        ; ... to tell them apart)
                andb    #1
                beq     cd_f2
                ldaa    #TXT_ORANGE
cd_f2:          staa    txt_col
                ldab    #4
cd_b2:          pshb
                ldx     sw
                ldaa    0,x
                inx
                stx     sw
                ldx     lab
                jsr     txt_char
                stx     lab
                pulb
                decb
                bne     cd_b2
                ldd     lab             ; (the swatch: 8 lines down, back
                addd    #8*ROW_BYTES-4  ; ... at the label's start: line 16
                                        ; ... left alone, the stock ROM's
                                        ; ... interrupt hook is in it)
                std     spt
                ldab    #20
cd_b3:          pshb
                ldx     spt
                ldaa    even
                bitb    #1              ; (lines alternate: B counts down
                bne     cd_f1           ; ... from 20: even lines when B
                ldaa    odd             ; ... is even)
cd_f1:          staa    0,x
                staa    1,x
                staa    2,x
                ldab    #ROW_BYTES
                abx
                stx     spt
                pulb
                decb
                bne     cd_b3
                inc     col             ; (the next slot: 8 a row, 30 lines
                ldaa    col             ; ... a row)
                cmpa    #48
                beq     cd_r
                anda    #7
                bne     cd_nx
                ldd     lab
                addd    #30*ROW_BYTES-32
                std     lab
cd_nx:          jmp     cd_b1
cd_r:           rts
title:          ldaa    #TXT_WHITE
                staa    txt_col
                ldx     #TXT_AT(1,0)
                ldd     #s_title
                jsr     txt_str
                ldaa    css
                adda    #'0'
                jmp     txt_char
s_title:        fcc     "RG6 ARTIFACT TEST CARD  CSS "
                fcb     0
css:            fcb     0
held:           fcb     0
col:            fcb     0
even:           fcb     0
odd:            fcb     0
sw:             fdb     0
lab:            fdb     0
spt:             fdb     0
swatches:                               ; each: the even lines' byte, the
                                        ; ... odd lines', its label
                fcb     $00, $00
                fcc     "00  "
                fcb     $55, $55
                fcc     "55  "
                fcb     $AA, $AA
                fcc     "AA  "
                fcb     $FF, $FF
                fcc     "FF  "
                fcb     $1B, $1B
                fcc     "1B  "
                fcb     $E4, $E4
                fcc     "E4  "
                fcb     $F0, $F0
                fcc     "F0  "
                fcb     $0F, $0F
                fcc     "0F  "
                fcb     $11, $11
                fcc     "11  "
                fcb     $44, $44
                fcc     "44  "
                fcb     $22, $22
                fcc     "22  "
                fcb     $88, $88
                fcc     "88  "
                fcb     $33, $33
                fcc     "33  "
                fcb     $CC, $CC
                fcc     "CC  "
                fcb     $66, $66
                fcc     "66  "
                fcb     $99, $99
                fcc     "99  "
                fcb     $77, $77
                fcc     "77  "
                fcb     $DD, $DD
                fcc     "DD  "
                fcb     $BB, $BB
                fcc     "BB  "
                fcb     $EE, $EE
                fcc     "EE  "
                fcb     $3C, $3C
                fcc     "3C  "
                fcb     $C3, $C3
                fcc     "C3  "
                fcb     $1E, $1E
                fcc     "1E  "
                fcb     $E1, $E1
                fcc     "E1  "
                fcb     $11, $44
                fcc     "1144"
                fcb     $22, $88
                fcc     "2288"
                fcb     $33, $CC
                fcc     "33CC"
                fcb     $66, $99
                fcc     "6699"
                fcb     $77, $DD
                fcc     "77DD"
                fcb     $BB, $EE
                fcc     "BBEE"
                fcb     $F0, $0F
                fcc     "F00F"
                fcb     $3C, $C3
                fcc     "3CC3"
                fcb     $00, $55
                fcc     "0055"
                fcb     $00, $AA
                fcc     "00AA"
                fcb     $00, $FF
                fcc     "00FF"
                fcb     $55, $AA
                fcc     "55AA"
                fcb     $55, $FF
                fcc     "55FF"
                fcb     $AA, $FF
                fcc     "AAFF"
                fcb     $88, $44
                fcc     "8844"
                fcb     $11, $22
                fcc     "1122"
                fcb     $01, $01
                fcc     "01  "
                fcb     $02, $02
                fcc     "02  "
                fcb     $03, $03
                fcc     "03  "
                fcb     $56, $56
                fcc     "56  "
                fcb     $57, $57
                fcc     "57  "
                fcb     $AB, $AB
                fcc     "AB  "
                fcb     $FD, $FD
                fcc     "FD  "
                fcb     $FE, $FE
                fcc     "FE  "
#include "gfx.asm"
#include "frame.asm"
#include "text.asm"
#include "input.asm"
