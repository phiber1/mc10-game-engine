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

; the square loop: L cycles a time round (58 + a pad, chosen per tone so
; its harmonics' aliases fall clear of its tones: tn_pad); a frequency (Hz)
; as its phase step (f * 65536 * L / 894886), a length (ms) in its loops
STEP            function f,L,(f*L*7323363+50000000)/100000000
LOOPS           function ms,L,(ms*8949/L+5)/10
; tn_pad's displacement for a loop of L cycles (61, 63-68)
PAD             function L,(L=61)*10+(L=63)*9+(L=64)*3+(L=65)*8+(L=66)*2+(L=67)*7+(L=68)*1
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
to_pass         equ     $8E             ; ... times round still to go,
to_rel          equ     $8F             ; ... a key let go goes on (not 0),
to_list         equ     $90             ; ... the play list's next entry,
to_stop         equ     $92             ; ... the list if a key stops it,
to_least        equ     $94             ; ... least times round first,
to_lp           equ     $95             ; (sd_chain: the entry)
to_hand         equ     $98             ; sd_chain: its bit ($80 or 0)
to_tailv        equ     $9B             ; the tone's fade out's groups
to_stopf        equ     $9D             ; ... to come ($FF), or not (0)
to_first        equ     $9E             ; the first time round's start,
to_fcnt         equ     $A0             ; ... its groups
to_wbit         equ     $A2             ; the loop's wrap bit ($80 or 0)
to_stab         equ     $A3             ; its fade outs: a table (from its end,
to_smax         equ     $A5             ; ... every 32 groups), the last one
to_tmp          equ     $A7             ; where it stopped (X)
to_tmp2         equ     $A9

                org     CODE

start:
                sei
                lds     #STACK_TOP
                clr     VDG             ; the text screen, the speaker low
                clr     P1DAT           ; all columns strobed (key_scan too)
                clr     to_mf
                clr     to_sq
                clr     to_up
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
                ldab    #9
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

; SINE: a sound is a play list (tools/tonegen.py writes them: see
; tones_sd.inc) of loops of bits, each played some times round: a tone
; (its fade in, from the speaker off, where it rests, to the tone around
; the middle, played as part of its first time round; its loop; its fade
; out back to off, run on into after its last); a cadence's quiet is a
; loop of the speaker off.  sd_run plays a list from start to end without
; a pause: from one loop to the next, and when a key comes, within its own
; loop (a pause would leave the speaker at its last bit: a click).
;
; SQUARE: tone2, started and stopped as it is (as Geode Runner's jingle).

; digit: X = a digit's tone (square: two steps, least length in loops; then
; its play list): it, while its key is held (or its least length, if longer)
digit:
                tst     to_sq
                bne     dg_sq
                ldx     6,x             ; sine: its list
                ldab    KBD
                andb    #ROWS
                cmpb    #ROWS
                beq     dg_s1           ; (its key up already: the least)
                ldab    #SDD_HELD       ; (held: while held)
                abx
dg_s1:          jmp     sd_run
dg_sq:          stx     to_p            ; square
                jsr     snd_up
                ldx     to_p
                ldaa    8,x             ; (its loop's length)
                staa    tn_pad+1
                clr     to_km           ; (the least length: keys not watched)
                clr     to_kq
                ldd     0,x
                std     to_i1
                ldd     2,x
                std     to_i2
                ldx     4,x
                jsr     tone2
dg_b2:          bsr     dg_held         ; then while the rows read as now
                beq     dg_end
                ldx     #$FFFF          ; (4 s at a time)
                jsr     tone2
                bcc     dg_b2
dg_end:         jmp     snd_dn
; dg_held: watch the rows as they read now; Z set: no key down
dg_held:        ldaa    #ROWS
                staa    to_km
                ldab    KBD
                andb    #ROWS
                stab    to_kq
                cmpb    #ROWS
                rts

; cadence: X = a call progress tone (square: steps, on in loops, off in
; loops; then its play list): until a key is pressed, then that key is done
cadence:
                tst     to_sq
                bne     cd_sq
                ldx     8,x             ; sine
                jsr     sd_run          ; (until a key stops it)
                bra     cd_key
cd_sq:          stx     to_cp           ; square
                ldaa    10,x            ; (its loop's length)
                staa    tn_pad+1
                jsr     snd_up
                bsr     dg_held         ; (the key that chose it, still down?)
cd_b0:          ldx     to_cp
                ldd     0,x             ; on
                std     to_i1
                ldd     2,x
                std     to_i2
                ldx     4,x
cd_b1:          jsr     tone2
                bcc     cd_off          ; (its time up)
                bsr     cd_chg
                bra     cd_b1
cd_off:         ldx     to_cp
                ldx     6,x             ; off (0: steady)
                beq     cd_b0
                stx     to_off
                jsr     snd_dn
                clra
                clrb
                std     to_i1           ; (silence: steps 0, phases 0)
                std     to_i2
                std     to_a1
                std     to_a2
                ldx     to_off
cd_b2:          jsr     tone2
                bcc     cd_up
                bsr     cd_chg
                cpx     #0
                bne     cd_b2
cd_up:          jsr     snd_up
                jmp     cd_b0
; cd_chg: the keys changed: one let go, on; one pressed, the cadence ends
cd_chg:         ldab    KBD
                andb    #ROWS
                cmpb    #ROWS
                bne     cq_stop         ; (one pressed)
                stab    to_kq           ; (let go: on)
                rts
cq_stop:        bsr     key_grab        ; (which, at once: it may be a tap)
                jsr     snd_dn
                lds     #STACK_TOP-2    ; (main's return only: start over)
                jsr     key_got         ; (the key pressed, done as if now)
                staa    to_was
                jmp     dokey
cd_key:         jsr     key_grab        ; (sine: which, now, still down)
                lds     #STACK_TOP-2
                jsr     key_got
                staa    to_was
                jmp     dokey

; key_grab: the first column with a key down, and its rows, kept for key_got
key_grab:       ldaa    #$FE
kg_b1:          staa    P1DAT
                ldab    KBD
                andb    #ROWS
                cmpb    #ROWS
                bne     kg_hit
                sec                     ; (the next column)
                rola
                bcs     kg_b1
kg_hit:         staa    to_kcol         ; ($FF: none)
                stab    to_krow
                clr     P1DAT
                rts
; key_got: A = the key key_grab found (ASCII), 0 if none of ours
key_got:        ldx     #scantab
kt_b1:          ldaa    0,x
                beq     kt_r
                cmpa    to_kcol
                bne     kt_f1
                ldab    1,x
                andb    to_krow
                beq     kt_hit          ; (its row low: down)
kt_f1:          inx
                inx
                inx
                bra     kt_b1
kt_hit:         ldaa    2,x
kt_r:           rts

; snd_up, snd_dn (square): a square tone starts and stops as it is (its
; own harmonics cover the step); snd_dn leaves the speaker off
snd_up:         rts
snd_dn:         clr     VDG
                rts

; sd_run: X = a play list: it, start to end (the speaker off at the end).
; Interrupts must be off: the stack pointer reads the loops (pulb).
;
; The timing is tools/tonegen.py's (it chooses the bits for it): from one
; speaker write to the next 10 cycles within a byte, 12 to the next byte,
; 34 to the next group of 4 bytes; at the loop's end 35 to the wrap bit,
; 23 on to the loop's start (67 on into a fade out); from one loop to
; the next, the wrap bit, then sd_chain's writes (tonegen.py's HAND).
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
sd_run:
                sts     to_sp
                stx     to_list
                ldaa    3,x             ; the keys as now: what to watch for
                anda    KBD             ; ... a change from (kept from loop to
                staa    to_kq           ; ... loop: a key pressed is pressed)
                clr     to_hand         ; (at rest before it)
                jmp     sd_chain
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
; sd_wrap: the loop again.  Its last bit is held 35 cycles, then one more,
; the loop's own (to_wbit, chosen with its bits), 23 to the loop's first.
sd_wrap:        dec     to_pass         ; 6
                beq     sd_last         ; 3
                ldaa    to_wbit         ; 3
                staa    VDG             ; 4   (35)
                lds     to_st           ; 4
                ldx     to_cnt          ; 4
                jmp     sd_top          ; 3   (23)
; sd_last: its times round done (its last bit and to_wbit as at a wrap):
; if it is to fade out (to_stopf: stopped, or a cadence's tone at its
; end) its fade out (after its end in memory, or one every 32 groups back
; from it) is played on; else, or after it, the next entry (to_wbit held
; 15 to the handover's first)
sd_last:        ldaa    to_wbit         ; 3
                staa    VDG             ; 4   (35)
                tst     to_stopf        ; 6
                beq     sl_ch           ; 3
                clr     to_stopf        ; 6
                ldd     to_tmp          ; 4   which fade out: groups left
                subd    #1              ; 4   ... after where it stopped, / 32
                asld                    ; 3
                asld                    ; 3
                asld                    ; 3
                cmpa    to_smax         ; 3
                bls     sl_ok           ; 3
                ldaa    to_smax         ; 2   (in its fade in: the nearest)
sl_ok:          tab                     ; 2
                aslb                    ; 2
                aba                     ; 2
                tab                     ; 2   (3 bytes each)
                ldx     to_stab         ; 4
                abx                     ; 3
                ldaa    2,x             ; 4   its first bit, written early
                staa    VDG             ; 4   (to_wbit held 61)
                lds     0,x             ; 5
                ldx     to_tailv        ; 4   (its groups)
                inc     to_pass         ; 6   (once more round: the tail)
                clr     to_wbit         ; 6   (after it: at rest)
                jmp     sd_top          ; 3   (that bit held 36)
sl_ch:          jmp     sd_chain        ; 3
; sd_key: the keys changed (A: the rows as now).  A key let go, where that
; goes on: watched as now.  Else the list stops: this time round finished
; (or its least times round), then its stop list; and which key it was is
; found, one column a group of bytes (to_kq made $FF: sd_key every group),
; for key_got (a tap may be over before the sound is).  All within the
; loop: a few cycles' hold of a bit now and then, never a pause.
sd_key:         tst     to_rel
                beq     sk_stop
                cmpa    #ROWS
                bne     sk_stop
                staa    to_kq           ; (let go: on)
                jmp     sd_cont
sk_stop:        ldd     #0              ; (no more watching)
                std     to_km
                ldd     to_stop         ; its stop list next
                std     to_list
                ldaa    to_tailv+1      ; (its fade out to come: if it has
                beq     sk_nf           ; ... one, not the quiet's loop)
                ldaa    #$FF
sk_nf:          staa    to_stopf
                ldab    to_pass         ; times round done: 0 - left (a
                negb                    ; ... list's tone plays 256: 0)
                cmpb    to_least
                bcs     sk_late         ; (not yet its least)
                stx     to_tmp          ; this time round cut short at the
                ldab    to_tmp+1        ; ... next of its fade outs (every 32
                decb                    ; ... groups back from its end: the
                andb    #31             ; ... groups left after this, mod 32;
                incb                    ; ... sd_last finds which from to_tmp)
                clra
                std     to_tmp2
                ldx     to_tmp2
                ldaa    #1
                staa    to_pass
                jmp     sd_cont
sk_late:        ldaa    to_least        ; (the rest of its least, then its
                sba                     ; ... end's fade out)
                staa    to_pass
                ldd     #1
                std     to_tmp
                jmp     sd_cont

; sd_chain: on to the list's next entry (only ever where the sound is at
; rest or faded out).  The speaker isn't left at one level while it works:
; the last bit (always 0, held HAND_LAST) is followed by alternating
; writes (HON: to_hand, 1 within a sound, 0 at rest; HOFF: 0).  tonegen.py
; reads the cycles below (the comments) for its HAND list: keep them true.
HON             macro                   ; 7: a 1 (within a sound)
                ldaa    to_hand
                staa    VDG
                endm
HOFF            macro                   ; 6: a 0
                clr     VDG
                endm
; HANDOVER BEGIN (12 cycles from the last write to here)
sd_chain:       HON                     ; 7
                ldx     to_list         ; 4
sc_b1:          ldd     0,x             ; 5
                beq     sc_end          ; 3
                cmpa    #$FF            ; 2
                bne     sc_ent          ; 3
                ldx     2,x             ; (a jump: to another list)
                bra     sc_b1
sc_end:         jmp     sd_end          ; (the list's end: not timed)
sc_ent:         HOFF                    ; 6
                ldaa    2,x             ; 4  times round
                staa    to_pass         ; 3
                HON                     ; 7
                ldaa    3,x             ; 4  the keys watched
                staa    to_km           ; 3
                ldaa    4,x             ; 4  let go: on?
                staa    to_rel          ; 3
                HOFF                    ; 6
                ldaa    7,x             ; 4  least times round
                staa    to_least        ; 3
                HON                     ; 7
                ldd     5,x             ; 5  if stopped
                std     to_stop         ; 4
                HOFF                    ; 6
                ldaa    9,x             ; 4  its fade out at its end?
                staa    to_stopf        ; 3
                HON                     ; 7
                stx     to_lp           ; 4
                ldx     0,x             ; 5  its loop
                HOFF                    ; 6
                ldd     4,x             ; 5
                std     to_st           ; 4
                HON                     ; 7
                ldd     6,x             ; 5
                std     to_cnt          ; 4
                HOFF                    ; 6
                ldd     8,x             ; 5  the tail
                std     to_tailv        ; 4
                ldd     #1              ; 3  (at its end: the first fade out)
                std     to_tmp          ; 4
                HON                     ; 7
                ldd     0,x             ; 5  the first time round
                std     to_first        ; 4
                HOFF                    ; 6
                ldd     2,x             ; 5
                std     to_fcnt         ; 4
                HON                     ; 7
                ldaa    10,x            ; 4  the loop's own wrap bit
                staa    to_wbit         ; 3
                ldd     11,x            ; 5  its fade outs
                std     to_stab         ; 4
                HOFF                    ; 6
                ldaa    13,x            ; 4
                staa    to_smax         ; 3
                ldx     to_lp           ; 4
                ldab    8,x             ; 4  its handover's bit (at its end)
                HOFF                    ; 6
                stab    to_hand         ; 3
                ldab    #10             ; 2  (an entry: 10 bytes)
                abx                     ; 3
                stx     to_list         ; 4
                HON                     ; 7
                lds     to_first        ; 4
                ldx     to_fcnt         ; 4
                jmp     sd_top          ; 3
; HANDOVER END (12 cycles from here to the next write)
sd_end:         lds     to_sp
                clr     VDG
                rts
; tone2: X = loops (not 0): the two square voices (to_i1, to_i2), L cycles
; a loop (tn_pad set), while (KBD and to_km) = to_kq.  Carry clear: the
; loops done; set: the keys changed (X: the loops left).  Voice 1 (the
; higher) shows 33 cycles a loop, voice 2 the rest.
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
tn_pad:         bra     tn_end          ; 3  (patched: PAD(L), into one of
tn_s2:          nop                     ;    ... two runs: 0, 2-7 cycles
                nop                     ;    ... more)
                nop
                bra     tn_end
tn_s1:          brn     *
                nop
                nop
                nop
tn_end:         dex                     ; 3
                bne     tn_b1           ; 3   (58 + the pad)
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
; a digit: the square voices' steps (the higher first) and least length in
; loops, its play list, its square loop's pad
DTMF            macro   lo,hi,L,sd
                fdb     STEP(hi,L), STEP(lo,L), LOOPS(60,L), sd
                fcb     PAD(L)
                endm
dtmf_dig:       DTMF    941,1336,64,sdd_dtmf_0
                DTMF    697,1209,68,sdd_dtmf_1
                DTMF    697,1336,63,sdd_dtmf_2
                DTMF    697,1477,66,sdd_dtmf_3
                DTMF    770,1209,68,sdd_dtmf_4
                DTMF    770,1336,63,sdd_dtmf_5
                DTMF    770,1477,67,sdd_dtmf_6
                DTMF    852,1209,67,sdd_dtmf_7
                DTMF    852,1336,63,sdd_dtmf_8
                DTMF    852,1477,68,sdd_dtmf_9
dtmf_star:      DTMF    941,1209,66,sdd_dtmf_star
dtmf_hash:      DTMF    941,1477,67,sdd_dtmf_hash
dtmf_a:         DTMF    697,1633,65,sdd_dtmf_a
dtmf_b:         DTMF    770,1633,65,sdd_dtmf_b
dtmf_c:         DTMF    852,1633,63,sdd_dtmf_c
dtmf_d:         DTMF    941,1633,64,sdd_dtmf_d
MF              macro   a,b,ms,L,sd
                fdb     STEP(b,L), STEP(a,L), LOOPS(ms,L), sd
                fcb     PAD(L)
                endm
mf_dig:         MF      1300,1500,68,67,sdd_mf_0
                MF      700,900,68,67,sdd_mf_1
                MF      700,1100,68,63,sdd_mf_2
                MF      900,1100,68,64,sdd_mf_3
                MF      700,1300,68,63,sdd_mf_4
                MF      900,1300,68,66,sdd_mf_5
                MF      1100,1300,68,66,sdd_mf_6
                MF      700,1500,68,66,sdd_mf_7
                MF      900,1500,68,66,sdd_mf_8
                MF      1100,1500,68,65,sdd_mf_9
mf_kp:          MF      1100,1700,100,61,sdd_mf_kp
mf_st:          MF      1500,1700,68,68,sdd_mf_st
; a call progress tone: the square voices' steps (the higher first), on and
; off in loops, its play list, its square loop's pad
CP              macro   a,b,on,off,L,list
                fdb     STEP(b,L), STEP(a,L), LOOPS(on,L), LOOPS(off,L), list
                fcb     PAD(L)
                endm
cp_dial:        CP      350,440,4000,0,66,sdc_dial      ; steady
cp_ring:        CP      440,480,2000,4000,65,sdc_ring   ; 2 s on, 4 s off
cp_busy:        CP      480,620,500,500,68,sdc_busy     ; 0.5 s, 0.5 s
cp_reorder:     CP      480,620,250,250,68,sdc_reorder  ; 0.25 s, 0.25 s
cp_2600:        CP      2600,2600,4000,0,67,sdc_2600    ; steady

; the sine tones and their loops (20K, some in the low segment): made by
; tools/tonegen.py
#include "tones_sd.inc"

                org     BSS
to_mf           rmb     1               ; the digit keys: 0 DTMF, $FF MF
to_sq           rmb     1               ; the waves: 0 sine, $FF square
to_n            rmb     1               ; characters on the dialed line
to_was          rmb     1               ; the key down last time
to_p            rmb     2
to_cp           rmb     2               ; the call progress tone playing
to_s            rmb     2               ; puts: the string,
to_d            rmb     2               ; ... the screen
to_l            rmb     2               ; draw: the line table
to_up           rmb     1               ; the sound up ($FF) or off (0)
to_kk           rmb     2               ; the ramps: to_km and to_kq, kept
to_off          rmb     2               ; a cadence's off
to_kcol         rmb     1               ; key_grab, sd_key: the column,
to_krow         rmb     1               ; ... its rows
to_i2           rmb     2               ; voice 2's step (extended: the loop's
                                        ; cycle count needs it so)
