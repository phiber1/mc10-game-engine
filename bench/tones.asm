; tones.asm: the telephone's tones on the MC-10: DTMF, MF and the call
; progress tones of the North American network, as true sines (or, for
; comparison, as square waves).
;
; SINE: the speaker is one bit, but sent bits fast enough (about 82,000 a
; second) and chosen well it plays a smooth wave, as a 1-bit DAC does.
; Each tone is a loop of bits made ahead of time (tools/tonegen.py,
; tools/sdopt.c: the sum of two sines, noise shaped for this player's own
; timing); sd_play sends them round and round, the loop's length chosen so
; both frequencies fit it in whole cycles: seamless, and in tune to within
; a few cents.
;
; SQUARE: two square waves from 16-bit phase counters, the speaker taking
; the top bit of each in turn, 58 cycles a loop (15,429 a second): 0.24 Hz a
; step.  The harmonics of a square wave alias on so coarse a grid (a hum).
;
; Both play with interrupts off and watch the keyboard inside their loops
; (all columns strobed, the rows read once a pass), so a tone never stops
; to look at the keys: a steady tone stays steady, and a key stops it at
; once (a digit during dial tone dials, as on a telephone).  A digit sounds
; while its key is held, at least as long as the standard asks.
;
;   0-9         DTMF digits (MF digits after M)
;   S  H        DTMF * and # (S star, H hash)
;   A B C D     DTMF's fourth column (1633 Hz)
;   M           DTMF / MF: the digit keys switch between them
;   K  T        MF's KP and ST
;   L           dial tone      350 + 440 Hz, steady (L: the line)
;   R           ringback       440 + 480 Hz, 2 s on, 4 s off
;   U           busy           480 + 620 Hz, 0.5 s on, 0.5 s off
;   O           reorder        480 + 620 Hz, 0.25 s on, 0.25 s off
;   X           2600 Hz, steady
;   Q           sine / square waves
;   SPACE       silence, and a clean slate

#include "layout.inc"

; a frequency (Hz) as the square loop's phase step: f * 65536 * 58 / 894886
STEP            function f,(f*42475+5000)/10000
LOOPS           function ms,(ms*15429+500)/1000  ; a length (ms) in loops
TXT_ON          equ     $40             ; (MC-10 text: bit 6 set shows normally)
ROWS            equ     $3F             ; the keyboard's row bits at KBD

; the loops' own variables: direct page, for their cycle counts
to_a1           equ     $80             ; square: the two voices' phases,
to_a2           equ     $82
to_i1           equ     $84             ; ... voice 1's step (voice 2's: BSS)
to_km           equ     $86             ; the rows the loops watch (0: none),
to_kq           equ     $87             ; ... and what they read when begun
to_st           equ     $88             ; sine: the loop's start (less 1),
to_cnt          equ     $8A             ; ... its groups,
to_sp           equ     $8C             ; ... the stack while it plays,
to_rsp          equ     $8E             ; ... where it stopped (a key): its
to_rx           equ     $90             ; place in the loop, and group count
to_pass         equ     $92             ; ... times round still to go

                org     CODE

start:
                sei
                lds     #STACK_TOP
                clr     VDG             ; the text screen, the speaker low
                clr     P1DAT           ; all columns strobed (key_scan too)
                clr     to_mf
                clr     to_sq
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
                suba    #'0'            ; a digit: its tone
                ldab    #8
                mul
                tst     to_mf
                bne     dk_mf
                addd    #dtmf_dig
                bra     dk_dig
dk_mf:          addd    #mf_dig
dk_dig:         std     to_p
                ldaa    to_was          ; (its key: the digit, shown)
                jsr     show_ch
                ldx     to_p
                jmp     digit
dk_f1:          ldx     #keytab         ; the other keys: their table
dk_b1:          ldab    0,x
                beq     dk_r
                cba
                beq     dk_hit
                inx
                inx
                inx
                bra     dk_b1
dk_hit:         ldx     1,x             ; (a routine; A: the key)
                jmp     0,x
dk_r:           rts

k_star:         ldx     #dtmf_star
                bra     k_dt
k_hash:         ldx     #dtmf_hash
                bra     k_dt
k_a:            ldx     #dtmf_a
                bra     k_dt
k_b:            ldx     #dtmf_b
                bra     k_dt
k_c:            ldx     #dtmf_c
                bra     k_dt
k_d:            ldx     #dtmf_d
k_dt:           tst     to_mf           ; (DTMF only)
                bne     dk_r
                bra     k_show
k_kp:           ldx     #mf_kp
                bra     k_mf
k_st:           ldx     #mf_st
k_mf:           tst     to_mf           ; (MF only)
                beq     dk_r
k_show:         stx     to_p
                cmpa    #'S'            ; (shown: * for S, # for H)
                bne     ks_f1
                ldaa    #'*'
ks_f1:          cmpa    #'H'
                bne     ks_f2
                ldaa    #'#'
ks_f2:          jsr     show_ch
                ldx     to_p
                jmp     digit
k_mode:         com     to_mf
                jmp     draw_mode
k_wave:         com     to_sq
                jmp     draw_mode
k_space:        clr     to_n            ; a clean slate
                jmp     draw_dialed
k_dial:         ldx     #cp_dial
                jmp     cadence
k_ring:         ldx     #cp_ring
                jmp     cadence
k_busy:         ldx     #cp_busy
                jmp     cadence
k_reorder:      ldx     #cp_reorder
                jmp     cadence
k_2600:         ldx     #cp_2600
                jmp     cadence

keytab:         fcb     'S'
                fdb     k_star
                fcb     'H'
                fdb     k_hash
                fcb     'A'
                fdb     k_a
                fcb     'B'
                fdb     k_b
                fcb     'C'
                fdb     k_c
                fcb     'D'
                fdb     k_d
                fcb     'K'
                fdb     k_kp
                fcb     'T'
                fdb     k_st
                fcb     'M'
                fdb     k_mode
                fcb     'Q'
                fdb     k_wave
                fcb     ' '
                fdb     k_space
                fcb     'L'
                fdb     k_dial
                fcb     'R'
                fdb     k_ring
                fcb     'U'
                fdb     k_busy
                fcb     'O'
                fdb     k_reorder
                fcb     'X'
                fdb     k_2600
                fcb     0

; digit: X = a digit's tone (square: two steps, least length in loops; then
; its sine loop): it, while its key is held (or its least length, if longer)
digit:
                clr     to_km           ; the least length: keys not watched
                clr     to_kq
                tst     to_sq
                bne     dg_sq
                ldx     6,x             ; sine
                stx     to_sd
                ldaa    4,x
                staa    to_pass
                jsr     sd_play
dg_b1:          bsr     dg_held         ; then while the rows read as now
                beq     dg_r
                clr     to_pass         ; (256 times round, then again)
                ldx     to_sd
                jsr     sd_play
                bcc     dg_b1
dg_r:           clr     VDG
                rts
dg_sq:          ldd     0,x             ; square
                std     to_i1
                ldd     2,x
                std     to_i2
                ldx     4,x
                jsr     tone2
dg_b2:          bsr     dg_held
                beq     dg_r
                ldx     #$FFFF          ; (4 s at a time)
                jsr     tone2
                bcc     dg_b2
                bra     dg_r
; dg_held: watch the rows as they read now; Z set: no key down
dg_held:        ldaa    #ROWS
                staa    to_km
                ldab    KBD
                andb    #ROWS
                stab    to_kq
                cmpb    #ROWS
                rts

; cadence: X = a call progress tone (square: steps, on and off in loops,
; off 0 steady; then its sine tone, whose time on is in its own record):
; until a key comes, then that key is done
cadence:
                stx     to_cp
                bsr     dg_held         ; (the key that chose it, still down)
cd_b0:          ldx     to_cp
                tst     to_sq
                bne     cd_sq
                ldx     8,x             ; sine: on
                ldaa    4,x
                staa    to_pass
                jsr     sd_play
cd_b1:          bcc     cd_off          ; (its time up)
                jsr     key_new         ; (a key changed)
                bne     cd_key
                ldab    KBD             ; let go (or not one used): go on
                andb    #ROWS
                stab    to_kq
                jsr     sd_resume
                bra     cd_b1
cd_sq:          ldd     0,x             ; square: on
                std     to_i1
                ldd     2,x
                std     to_i2
                ldx     4,x
                bsr     cd_run
cd_off:         ldx     to_cp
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
; cd_run: X = loops of the square voices as set: a key just pressed ends
; the cadence (and is done); a key let go (or one not used) changes nothing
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
cd_key:         lds     #STACK_TOP-2    ; (main's return only: start over)
                clr     VDG             ; (the speaker low)
                jmp     dokey           ; (the new key, as if pressed now)

; sd_play: X = a sine tone (its loop less 1, groups; then times round, not
; used here): to_pass times round its loop (0: 256), while (KBD and to_km)
; = to_kq.  Carry clear: done; set: the keys changed (sd_resume goes on).
; Interrupts must be off: the stack pointer reads the loop (pulb).
;
; The timing is tools/tonegen.py's (it chooses the bits for it): from one
; speaker write to the next 10 cycles within a byte, 12 to the next byte,
; 34 to the next group of 4 bytes, 51 round to the loop's start.
SDBYTE          macro
                pulb                    ; 4
                tba                     ; 2
                anda    #$80            ; 2  (the speaker: bit 7, text mode)
                staa    VDG             ; 4
                rept    7
                aslb                    ; 2
                tba                     ; 2
                anda    #$80            ; 2
                staa    VDG             ; 4
                endm
                endm
sd_play:
                ldd     0,x
                std     to_st
                ldd     2,x
                std     to_cnt
                sts     to_sp
                lds     to_st
                ldx     to_cnt
sd_top:         SDBYTE
                SDBYTE
                SDBYTE
                SDBYTE
                ldaa    KBD             ; 4  (the keys)
                anda    to_km           ; 3
                cmpa    to_kq           ; 3
                bne     sd_key          ; 3
sd_cont:        dex                     ; 3
                beq     sd_wrap         ; 3
                jmp     sd_top          ; 3   (34)
sd_wrap:        lds     to_st           ; 4   the loop again
                ldx     to_cnt          ; 4
                dec     to_pass         ; 6
                beq     sd_done         ; 3
                jmp     sd_top          ; 3   (51)
sd_done:        lds     to_sp
                clc
                rts
sd_key:         sts     to_rsp
                stx     to_rx
                lds     to_sp
                sec
                rts
; sd_resume: on from where sd_play stopped (as sd_play)
sd_resume:      sts     to_sp
                lds     to_rsp
                ldx     to_rx
                jmp     sd_cont

; tone2: X = loops (not 0): the two square voices (to_i1, to_i2), 58 cycles
; a loop, while (KBD and to_km) = to_kq.  Carry clear: the loops done; set:
; the keys changed (X: the loops left).  Voice 1 shows 33 cycles a loop,
; voice 2 25: voice 1 is 2.4 dB louder (DTMF's high group: telephones send
; it about 2 dB hotter).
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
kc_b1:          ldaa    0,x             ; (its column, low)
                beq     kc_r
                staa    P1DAT
                ldab    KBD
                andb    1,x             ; (its row)
                beq     kc_hit
                inx
                inx
                inx
                bra     kc_b1
kc_hit:         ldaa    2,x
                clr     P1DAT           ; (all columns strobed again)
                rts
kc_r:           clr     P1DAT
                rts
; (column strobe, row bit, key): rows 0 @ A-G, 1 H-O, 2 P-W, 3 X Y Z .. SPACE,
; 4 0-7, 5 8 9 ...
scantab:        fcb     $FE,$10,'0', $FD,$10,'1', $FB,$10,'2', $F7,$10,'3'
                fcb     $EF,$10,'4', $DF,$10,'5', $BF,$10,'6', $7F,$10,'7'
                fcb     $FE,$20,'8', $FD,$20,'9'
                fcb     $F7,$04,'S', $FE,$02,'H', $F7,$02,'K', $EF,$04,'T'
                fcb     $FD,$01,'A', $FB,$01,'B', $F7,$01,'C', $EF,$01,'D'
                fcb     $DF,$02,'M', $FD,$04,'Q', $EF,$02,'L', $FB,$04,'R'
                fcb     $DF,$04,'U', $7F,$02,'O', $FE,$08,'X', $7F,$08,' '
                fcb     0

; ---------------------------------------------------------------- the screen
draw:
                ldx     #SCREEN         ; clear (spaces)
                ldaa    #' '&$3F|TXT_ON
dr_b1:          staa    0,x
                inx
                cpx     #SCREEN+512
                bne     dr_b1
                ldx     #lines
dr_b2:          ldd     0,x             ; (where, then the string; 0 ends)
                beq     dr_end
                std     to_d
                ldd     2,x
                inx
                inx
                inx
                inx
                stx     to_l
                ldx     to_d
                jsr     puts
                ldx     to_l
                bra     dr_b2
dr_end:         bsr     draw_mode
                bra     draw_dialed
; draw_mode: the mode line (DTMF/MF, sine/square)
draw_mode:      ldx     #SCREEN+14*32+1
                ldd     #s_dtmf
                tst     to_mf
                beq     dm_f1
                ldd     #s_mf
dm_f1:          jsr     puts
                ldx     #SCREEN+14*32+13
                ldd     #s_sine
                tst     to_sq
                beq     dm_f2
                ldd     #s_square
dm_f2:          jmp     puts
; draw_dialed: the digits dialed: a clean line
draw_dialed:    ldx     #SCREEN+15*32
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

LINE            macro   row,col,text
                fdb     SCREEN+row*32+col, text
                endm
lines:          LINE    0,5,s_title
                LINE    2,1,s_l1
                LINE    3,1,s_l2
                LINE    4,1,s_l3
                LINE    6,1,s_l4
                LINE    7,1,s_l5
                LINE    8,1,s_l6
                LINE    9,1,s_l7
                LINE    11,1,s_l8
                LINE    12,1,s_l9
                fdb     0
s_title:        fcc     "MC-10 TELEPHONE TONES"
                fcb     0
s_l1:           fcc     "0-9  DIGITS    M  DTMF/MF"
                fcb     0
s_l2:           fcc     "S H  DTMF * #  A-D  DTMF A-D"
                fcb     0
s_l3:           fcc     "K T  MF KP ST  X  2600 HZ"
                fcb     0
s_l4:           fcc     "L  DIAL TONE   350+440"
                fcb     0
s_l5:           fcc     "R  RINGBACK    440+480 2/4S"
                fcb     0
s_l6:           fcc     "U  BUSY        480+620 .5/.5"
                fcb     0
s_l7:           fcc     "O  REORDER     480+620 .25/.25"
                fcb     0
s_l8:           fcc     "Q  SINE/SQUARE  SPACE  CLEAR"
                fcb     0
s_l9:           fcc     "ANY KEY STOPS A STEADY TONE"
                fcb     0
s_dtmf:         fcc     "MODE: DTMF"
                fcb     0
s_mf:           fcc     "MODE: MF  "
                fcb     0
s_sine:         fcc     "WAVE: SINE  "
                fcb     0
s_square:       fcc     "WAVE: SQUARE"
                fcb     0

; ---------------------------------------------------------------- the tones
; a digit: the square voices' steps and least length in loops; its sine tone
DTMF            macro   lo,hi,sd
                fdb     STEP(hi), STEP(lo), LOOPS(60), sd  ; (voice 1: high group)
                endm
dtmf_dig:       DTMF    941,1336,sd_dtmf_0
                DTMF    697,1209,sd_dtmf_1
                DTMF    697,1336,sd_dtmf_2
                DTMF    697,1477,sd_dtmf_3
                DTMF    770,1209,sd_dtmf_4
                DTMF    770,1336,sd_dtmf_5
                DTMF    770,1477,sd_dtmf_6
                DTMF    852,1209,sd_dtmf_7
                DTMF    852,1336,sd_dtmf_8
                DTMF    852,1477,sd_dtmf_9
dtmf_star:      DTMF    941,1209,sd_dtmf_star
dtmf_hash:      DTMF    941,1477,sd_dtmf_hash
dtmf_a:         DTMF    697,1633,sd_dtmf_a
dtmf_b:         DTMF    770,1633,sd_dtmf_b
dtmf_c:         DTMF    852,1633,sd_dtmf_c
dtmf_d:         DTMF    941,1633,sd_dtmf_d
MF              macro   a,b,ms,sd
                fdb     STEP(a), STEP(b), LOOPS(ms), sd
                endm
mf_dig:         MF      1300,1500,68,sd_mf_0
                MF      700,900,68,sd_mf_1
                MF      700,1100,68,sd_mf_2
                MF      900,1100,68,sd_mf_3
                MF      700,1300,68,sd_mf_4
                MF      900,1300,68,sd_mf_5
                MF      1100,1300,68,sd_mf_6
                MF      700,1500,68,sd_mf_7
                MF      900,1500,68,sd_mf_8
                MF      1100,1500,68,sd_mf_9
mf_kp:          MF      1100,1700,100,sd_mf_kp
mf_st:          MF      1500,1700,68,sd_mf_st
; a call progress tone: the square voices' steps, on and off in loops; its
; sine tone (its time on there; off as here)
CP              macro   a,b,on,off,sd
                fdb     STEP(a), STEP(b), LOOPS(on), LOOPS(off), sd
                endm
cp_dial:        CP      350,440,4000,0,sd_dial          ; steady
cp_ring:        CP      440,480,2000,4000,sd_ring       ; 2 s on, 4 s off
cp_busy:        CP      480,620,500,500,sd_busy         ; 0.5 s, 0.5 s
cp_reorder:     CP      480,620,250,250,sd_reorder      ; 0.25 s, 0.25 s
cp_2600:        CP      2600,2600,4000,0,sd_2600        ; steady

; the sine tones' loops (14.7K): made by tools/tonegen.py
#include "tones_sd.inc"

                org     BSS
to_mf           rmb     1               ; the digit keys: 0 DTMF, $FF MF
to_sq           rmb     1               ; the waves: 0 sine, $FF square
to_n            rmb     1               ; characters on the dialed line
to_was          rmb     1               ; the key down last time
to_p            rmb     2
to_cp           rmb     2               ; the call progress tone playing
to_sd           rmb     2               ; the sine tone playing
to_s            rmb     2               ; puts: the string,
to_d            rmb     2               ; ... the screen
to_l            rmb     2               ; draw: the line table
to_i2           rmb     2               ; voice 2's step (extended: the loop's
                                        ; cycle count needs it so)
