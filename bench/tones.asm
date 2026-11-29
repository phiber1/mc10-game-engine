; tones.asm: the telephone's tones on the MC-10: DTMF, MF and the call
; progress tones of the North American network, all made (not sampled) by
; two square waves at once.
;
; The two-voice loop is Geode Runner's jingle's: two 16-bit phase
; counters, the speaker taking the top bit of each in turn, 58 cycles a
; loop (15,429 a second), so a voice's frequency is steps * 15,429 / 65,536:
; 0.24 Hz a step.  The tones play with interrupts off.  The keyboard is
; watched inside the loop itself (all columns strobed, one read of the rows
; a loop), so a tone never stops to look at the keys: a steady tone stays
; steady, and a key stops it at once (a digit during dial tone dials, as on
; a telephone).  A digit sounds while its key is held, at least as long as
; the standard asks.
;
;   0-9         DTMF digits (MF digits after M)
;   S  H        DTMF * and # (S star, H hash)
;   M           DTMF / MF: the digit keys switch between them
;   K  T        MF's KP and ST
;   D           dial tone      350 + 440 Hz, steady
;   R           ringback       440 + 480 Hz, 2 s on, 4 s off
;   B           busy           480 + 620 Hz, 0.5 s on, 0.5 s off
;   O           reorder        480 + 620 Hz, 0.25 s on, 0.25 s off
;   X           2600 Hz, steady
;   SPACE       silence, and a clean slate

#include "layout.inc"

; a frequency (Hz) as the loop's phase step: f * 65536 * 58 / 894886
STEP            function f,(f*42475+5000)/10000
LOOPS           function ms,(ms*15429+500)/1000  ; a length (ms) in loops
TXT_ON          equ     $40             ; (MC-10 text: bit 6 set shows normally)
ROWS            equ     $3F             ; the keyboard's row bits at KBD

; the loop's own variables: direct page, for its cycle count
to_a1           equ     $80             ; the two voices' phases,
to_a2           equ     $82
to_i1           equ     $84             ; ... voice 1's step (voice 2's: BSS)
to_km           equ     $86             ; the rows the loop watches (0: none),
to_kq           equ     $87             ; ... and what they read when it began

                org     CODE

start:
                sei
                lds     #STACK_TOP
                clr     VDG             ; the text screen, the speaker low
                clr     P1DAT           ; all columns strobed (key_scan too)
                clr     to_mf
                clr     to_n
                clr     to_was
                jsr     draw
main:           jsr     key_new         ; A: a key just pressed (0: none)
                beq     main
                jsr     dokey
                bra     main

; dokey: A = a key (ASCII): do what it does; a continuous tone runs until
; another key comes, and that key is done next
dokey:
                cmpa    #'0'
                bcs     dk_f1
                cmpa    #'9'
                bhi     dk_f1
                tst     to_mf
                bne     dk_mf
                suba    #'0'            ; DTMF: the digit's pair
                ldab    #6
                mul
                addd    #dtmf_dig
                bra     dk_beep
dk_mf:          suba    #'0'            ; MF: the digit's pair
                ldab    #6
                mul
                addd    #mf_dig
                bra     dk_beep
dk_f1:          ldx     #keytab         ; the other keys: their table
dk_b1:          ldab    0,x
                beq     dk_r
                cba
                beq     dk_hit
                inx
                inx
                inx
                bra     dk_b1
dk_hit:         ldx     1,x             ; (a routine)
                jmp     0,x
dk_r:           rts
dk_beep:        std     to_p            ; a digit's tone (the digit shown)
                ldaa    to_was          ; (its key: the digit)
                jsr     show_ch
                ldx     to_p
                jmp     beep

k_star:         ldaa    #'*'
                ldx     #dtmf_star
                bra     k_dt
k_hash:         ldaa    #'#'
                ldx     #dtmf_hash
k_dt:           tst     to_mf           ; (DTMF only)
                bne     dk_r
                stx     to_p
                jsr     show_ch
                ldx     to_p
                jmp     beep
k_kp:           ldaa    #'K'
                ldx     #mf_kp
                bra     k_mf
k_st:           ldaa    #'S'
                ldx     #mf_st
k_mf:           tst     to_mf           ; (MF only)
                beq     dk_r
                stx     to_p
                jsr     show_ch
                ldx     to_p
                jmp     beep
k_mode:         com     to_mf
                jmp     draw_mode
k_space:        clr     to_n            ; a clean slate
                jmp     draw_dialed
k_dial:         ldx     #cp_dial
                bra     cadence
k_ring:         ldx     #cp_ring
                bra     cadence
k_busy:         ldx     #cp_busy
                bra     cadence
k_reorder:      ldx     #cp_reorder
                bra     cadence
k_2600:         ldx     #cp_2600
                bra     cadence

keytab:         fcb     'S'
                fdb     k_star
                fcb     'H'
                fdb     k_hash
                fcb     'K'
                fdb     k_kp
                fcb     'T'
                fdb     k_st
                fcb     'M'
                fdb     k_mode
                fcb     ' '
                fdb     k_space
                fcb     'D'
                fdb     k_dial
                fcb     'R'
                fdb     k_ring
                fcb     'B'
                fdb     k_busy
                fcb     'O'
                fdb     k_reorder
                fcb     'X'
                fdb     k_2600
                fcb     0

; beep: X = a tone (two steps, then its least length in loops): it, while
; its key is held (or the least length, if longer)
beep:
                ldd     0,x
                std     to_i1
                ldd     2,x
                std     to_i2
                ldx     4,x
                clr     to_km           ; the least length: keys not watched
                clr     to_kq
                jsr     tone2
                ldaa    #ROWS           ; then while the rows read as now
                staa    to_km
bp_b1:          ldab    KBD
                andb    #ROWS
                stab    to_kq
                cmpb    #ROWS
                beq     bp_r            ; (no key down: done)
                ldx     #$FFFF          ; (4 s at a time)
                jsr     tone2
                bcc     bp_b1
bp_r:           clr     VDG
                rts

; cadence: X = a call progress tone (steps, then on and off in loops; off 0:
; steady): until a key comes, then that key is done
cadence:
                stx     to_cp
                ldaa    #ROWS
                staa    to_km
                ldab    KBD             ; (the key that chose it, still down)
                andb    #ROWS
                stab    to_kq
cd_b0:          ldx     to_cp
                ldd     0,x             ; on: the tone
                std     to_i1
                ldd     2,x
                std     to_i2
                ldx     4,x
                bsr     cd_run
                ldx     to_cp
                ldx     6,x             ; off: quiet (0: steady)
                beq     cd_b0
                clra
                clrb
                std     to_i1           ; (steps 0, phases 0: the speaker low)
                std     to_i2
                std     to_a1
                std     to_a2
                bsr     cd_run
                bra     cd_b0
; cd_run: X = loops of the voices as set: a key just pressed ends the
; cadence (and is done); a key let go (or one not used) changes nothing
cd_run:         jsr     tone2
                bcc     cr_r            ; (its time up)
                stx     to_p            ; (the loops left)
                jsr     key_new
                bne     cd_key
                ldab    KBD             ; the rows as now: go on
                andb    #ROWS
                stab    to_kq
                ldx     to_p
                bne     cd_run
cr_r:           rts
cd_key:         ins                     ; (cd_run's return)
                ins
                clr     VDG             ; (the speaker low)
                jmp     dokey           ; (the new key, as if pressed now)

; tone2: X = loops (not 0): the two voices (to_i1, to_i2), 58 cycles a loop,
; while (KBD and to_km) = to_kq.  Carry clear: the loops done; set: the keys
; changed (X: the loops left).  Voice 1 shows 33 cycles a loop, voice 2
; 25: voice 1 is 2.4 dB louder (DTMF's high group: telephones send it
; about 2 dB hotter).
tone2:
tn_b1:          ldd     to_a1           ; 4
                addd    to_i1           ; 5
                std     to_a1           ; 4
                anda    #$80            ; 2  (the speaker: bit 7, text mode)
                staa    VDG             ; 4
                ldaa    KBD             ; 4  (the keys: all columns strobed)
                anda    to_km           ; 3
                cmpa    to_kq           ; 3
                bne     tn_key          ; 3
                ldd     to_a2           ; 4
                addd    to_i2           ; 6  (extended)
                std     to_a2           ; 4
                anda    #$80            ; 2
                staa    VDG             ; 4
                dex                     ; 3
                bne     tn_b1           ; 3   (58)
                clc
                rts
tn_key:         sec
                rts

; key_new: A = a key just pressed (ASCII), 0 if none (Z set then)
key_new:
                bsr     key_scan
                cmpa    to_was
                beq     kn_none
                staa    to_was
                tsta
                rts
kn_none:        clra
                rts

; key_scan: A = the first key down of those the program uses, 0 if none
key_scan:
                ldx     #scantab
ks_b1:          ldaa    0,x             ; (its column, low)
                beq     ks_r
                staa    P1DAT
                ldab    KBD
                andb    1,x             ; (its row)
                beq     ks_hit
                inx
                inx
                inx
                bra     ks_b1
ks_hit:         ldaa    2,x
                clr     P1DAT           ; (all columns strobed again)
                rts
ks_r:           clr     P1DAT
                rts
; (column strobe, row bit, key): rows 0 @ A-G, 1 H-O, 2 P-W, 3 X Y Z .. SPACE,
; 4 0-7, 5 8 9 ...
scantab:        fcb     $FE,$10,'0', $FD,$10,'1', $FB,$10,'2', $F7,$10,'3'
                fcb     $EF,$10,'4', $DF,$10,'5', $BF,$10,'6', $7F,$10,'7'
                fcb     $FE,$20,'8', $FD,$20,'9'
                fcb     $F7,$04,'S', $FE,$02,'H', $F7,$02,'K', $EF,$04,'T'
                fcb     $DF,$02,'M', $EF,$01,'D', $FB,$04,'R', $FB,$01,'B'
                fcb     $7F,$02,'O', $FE,$08,'X', $7F,$08,' '
                fcb     0

; ---------------------------------------------------------------- the screen
draw:
                ldx     #SCREEN         ; clear (spaces)
                ldaa    #' '&$3F|TXT_ON
dr_b1:          staa    0,x
                inx
                cpx     #SCREEN+512
                bne     dr_b1
                ldx     #SCREEN+0*32+5
                ldd     #s_title
                jsr     puts
                ldx     #SCREEN+2*32+1
                ldd     #s_l1
                jsr     puts
                ldx     #SCREEN+3*32+1
                ldd     #s_l2
                jsr     puts
                ldx     #SCREEN+4*32+1
                ldd     #s_l3
                jsr     puts
                ldx     #SCREEN+6*32+1
                ldd     #s_l4
                jsr     puts
                ldx     #SCREEN+7*32+1
                ldd     #s_l5
                jsr     puts
                ldx     #SCREEN+8*32+1
                ldd     #s_l6
                jsr     puts
                ldx     #SCREEN+9*32+1
                ldd     #s_l7
                jsr     puts
                ldx     #SCREEN+10*32+1
                ldd     #s_l8
                jsr     puts
                ldx     #SCREEN+12*32+1
                ldd     #s_l9
                jsr     puts
draw_mode:      ldx     #SCREEN+14*32+1
                ldd     #s_dtmf
                tst     to_mf
                beq     dm_f1
                ldd     #s_mf
dm_f1:          jsr     puts
draw_dialed:    ldx     #SCREEN+15*32   ; the digits dialed: a clean line
                ldaa    #' '&$3F|TXT_ON
dd_b1:          staa    0,x
                inx
                cpx     #SCREEN+16*32
                bne     dd_b1
                rts

; show_ch: A = a character: on the dialed line (it starts again when full)
show_ch:        ldab    to_n
                cmpb    #31
                bcs     sc_f1
                psha
                jsr     draw_dialed
                pula
                clrb
                clr     to_n
sc_f1:          ldx     #SCREEN+15*32+1
                abx
                anda    #$3F
                oraa    #TXT_ON
                staa    0,x
                inc     to_n
                rts

; puts: X = where, D = a string (0 ends it)
puts:           std     to_s
ps_b1:          stx     to_d
                ldx     to_s
                ldaa    0,x
                beq     ps_r
                inx
                stx     to_s
                ldx     to_d
                anda    #$3F
                oraa    #TXT_ON
                staa    0,x
                inx
                bra     ps_b1
ps_r:           rts

s_title:        fcc     "MC-10 TELEPHONE TONES"
                fcb     0
s_l1:           fcc     "0-9  DIGITS    M  DTMF/MF"
                fcb     0
s_l2:           fcc     "S H  DTMF * #  K T  MF KP ST"
                fcb     0
s_l3:           fcc     "X    2600 HZ   SPACE  CLEAR"
                fcb     0
s_l4:           fcc     "D  DIAL TONE   350+440"
                fcb     0
s_l5:           fcc     "R  RINGBACK    440+480 2/4S"
                fcb     0
s_l6:           fcc     "B  BUSY        480+620 .5/.5"
                fcb     0
s_l7:           fcc     "O  REORDER     480+620 .25/.25"
                fcb     0
s_l8:           fcc     "ANY KEY STOPS A STEADY TONE"
                fcb     0
s_l9:           fcc     "TWO SQUARE WAVES, 0.24 HZ STEPS"
                fcb     0
s_dtmf:         fcc     "MODE: DTMF"
                fcb     0
s_mf:           fcc     "MODE: MF  "
                fcb     0

; ---------------------------------------------------------------- the tones
; a tone: its two steps, then its least length in loops
DTMF            macro   lo,hi
                fdb     STEP(hi), STEP(lo), LOOPS(60)   ; (voice 1: the high group)
                endm
dtmf_dig:       DTMF    941,1336        ; 0
                DTMF    697,1209        ; 1
                DTMF    697,1336        ; 2
                DTMF    697,1477        ; 3
                DTMF    770,1209        ; 4
                DTMF    770,1336        ; 5
                DTMF    770,1477        ; 6
                DTMF    852,1209        ; 7
                DTMF    852,1336        ; 8
                DTMF    852,1477        ; 9
dtmf_star:      DTMF    941,1209
dtmf_hash:      DTMF    941,1477
MF              macro   a,b,ms
                fdb     STEP(a), STEP(b), LOOPS(ms)
                endm
mf_dig:         MF      1300,1500,68    ; 0
                MF      700,900,68      ; 1
                MF      700,1100,68     ; 2
                MF      900,1100,68     ; 3
                MF      700,1300,68     ; 4
                MF      900,1300,68     ; 5
                MF      1100,1300,68    ; 6
                MF      700,1500,68     ; 7
                MF      900,1500,68     ; 8
                MF      1100,1500,68    ; 9
mf_kp:          MF      1100,1700,100
mf_st:          MF      1500,1700,68
; a call progress tone: its two steps, then on and off in loops
CP              macro   a,b,on,off
                fdb     STEP(a), STEP(b), LOOPS(on), LOOPS(off)
                endm
cp_dial:        CP      350,440,4000,0  ; steady
cp_ring:        CP      440,480,2000,4000       ; 2 s on, 4 s off
cp_busy:        CP      480,620,500,500 ; 0.5 s, 0.5 s
cp_reorder:     CP      480,620,250,250 ; 0.25 s, 0.25 s
cp_2600:        CP      2600,2600,4000,0        ; steady

                org     BSS
to_mf           rmb     1               ; the digit keys: 0 DTMF, $FF MF
to_n            rmb     1               ; characters on the dialed line
to_was          rmb     1               ; the key down last time
to_p            rmb     2
to_cp           rmb     2               ; the call progress tone playing
to_s            rmb     2               ; puts: the string,
to_d            rmb     2               ; ... the screen
to_i2           rmb     2               ; voice 2's step (extended: the loop's
                                        ; cycle count needs it so)
