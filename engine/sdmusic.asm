; sdmusic.asm: music in two sine voices, in the foreground.
;
; sdm_play      X = a tune (from tools/sdmusic.py): play it to its end, or
;               till a key is pressed (the note playing then finishes its
;               time round and fades out: no click).  Carry set if a key
;               stopped it.  Takes the whole CPU, interrupts off, for as
;               long as it plays: nothing else runs (no frame ticks, no
;               sound effects).  The screen stays in its mode (vdg_shadow).
;               Needs frame.asm and sound.asm: a sound effect playing is
;               stopped first, and the frame tick starts anew after
;               (frame_init: frame_count from 0; a game timing its
;               updates by it starts its count again).
;               Uses A, B, X; returns with interrupts on.
;               #define SDM_NOSKIP: no key stops it (a tune that must
;               play whole: keys held or pressed in play go on unheard).
;               #define SDM_HOLD: sdm_hold, a byte: not 0, no key stops
;               it (some tunes skippable, some not: set it, then clear it).
;
; The speaker is one bit.  A sine is made of many bits a second, chosen
; ahead of time (tools/sdmusic.py, tools/sdopt.c) so that their sound below
; a few kHz is nearest the notes (noise shaping, as a 1-bit DAC does).  The
; player sends one about every 10 cycles, ~80,000 a second: there is no
; time for anything else.  Use it where the game can stop: a title, a
; level's end, a game over.
;
; Each note (one pitch or two together) is a loop of bits played some
; times round, a fade in before it and a fade out after it (each ~8 ms),
; chosen with the loop's bits so the joins are seamless; notes and rests
; meet at silence.  A loop's length fits both its pitches' cycles to
; within a few cents, so it repeats in tune.
;
; THE TIMING: tools/sdmusic.py chooses the bits knowing how long the
; player holds each one, in cycles from one speaker write to the next.
; It reads them from the comments marked SDM_T below: keep them true.
;
; A tune:  fdb NOTE ; fcb TIMES   each entry: a note's record and its
;          ...                    times round its loop (1-255)
;          fdb 0                  the end
; A note's record: fdb FIRST-1, FCNT (its fade in and first time round:
; start, groups of 4 bytes), LOOP-1, CNT (the loop), TAIL-1, TCNT (the fade
; out, just after the loop); fcb WBIT (the bit the player writes at each
; wrap, $80 or 0: chosen with the loop's bits).

; SDBYTE: a byte's 8 bits, the top first.  Each write keeps the screen's
; mode: A = the mode * 2 (patched in at the start), the bit rotated into
; its top (bit 7: the speaker).  sdm_play patches the 32 immediates of the
; group in sdm_top: keep this layout (1 + 8 * 7 bytes a byte).
SDBYTE          macro
                pulb                    ; 4
                rept    8
                aslb                    ; 2
                ldaa    #0              ; 2  (patched: the mode * 2)
                rora                    ; 2
                staa    VDG             ; 4
                endm
                endm
SDM_BYTE        equ     57              ; (one SDBYTE's size)
SDM_ROWS        equ     $3F             ; (the keyboard's rows)

sdm_play:       stx     sdm_list
                sts     sdm_sp
                ldaa    vdg_shadow      ; (the mode, less the speaker, * 2:
                anda    #~VDG_SND&$FF   ; ... into the group's 32 immediates)
                asla
                ldx     #sdm_top+3
                ldab    #32
sp_b1:          staa    0,x
                pshb
                ldab    #7
                abx
                pulb
                decb
                bitb    #7              ; (a byte's 8 done: past its pulb)
                bne     sp_f1
                inx
sp_f1:          tstb
                bne     sp_b1
                jsr     snd_stop        ; (no sound effect over it)
                sei                     ; (the stack reads the bits)
                clr     P1DAT           ; (every key column: any key)
                ldaa    KBD
                anda    #SDM_ROWS
                staa    sdm_kq          ; (keys down now: not a press)
                clr     sdm_quit
                jmp     sdm_next
; the loop: a group of 4 bytes, the keys, the next group
sdm_top:        SDBYTE
                SDBYTE
                SDBYTE
                SDBYTE
; SDM_T BIT 10 (aslb ldaa rora staa)
; SDM_T NEXT 14 (pulb aslb ldaa rora staa)
; SDM_T GROUP 36 (the keys, dex beq jmp: 22; NEXT)
                ldaa    KBD             ; 4
                anda    #SDM_ROWS       ; 2
                cmpa    sdm_kq          ; 4
                bne     sdm_key         ; 3
sdm_cont:       dex                     ; 3
                beq     sdm_wrap        ; 3
                jmp     sdm_top         ; 3
; a loop's end: again (its wrap bit, then its start), or into its fade out
; (its wrap bit, then the fade out, after it in memory), or the note done
; SDM_T WRAP_A 45 (the keys 13, dex beq 6, tst beq 9, dec beq 9, ldaa staa 8)
; SDM_T WRAP_B 27 (lds ldx jmp 13; NEXT)
; SDM_T TAIL_A 45 (as WRAP_A)
; SDM_T TAIL_B 27 (as WRAP_B)
sdm_wrap:       tst     sdm_pass        ; 6  (0: the fade out's done)
                beq     sdm_next        ; 3
                dec     sdm_pass        ; 6
                beq     sdm_tail        ; 3
                ldaa    sdm_wbit        ; 4
                staa    VDG             ; 4
                lds     sdm_st          ; 5
                ldx     sdm_cnt         ; 5
                jmp     sdm_top         ; 3
sdm_tail:       ldaa    sdm_wbit        ; 4
                staa    VDG             ; 4
                lds     sdm_tl          ; 5
                ldx     sdm_tcnt        ; 5
                jmp     sdm_top         ; 3
; sdm_key: the keys changed (A: the rows now).  A key let go: watched as
; now.  A key pressed: this time round the loop is its last (then its fade
; out), and the tune ends after it.  (A few cycles' hold of a bit, once.)
sdm_key:        tab
                eorb    sdm_kq          ; (rows that changed)
                andb    sdm_kq          ; (of them, those that were up)
                staa    sdm_kq
#ifdef SDM_NOSKIP
                bra     sdm_cont        ; (no key stops it: watched only)
#else
#ifdef SDM_HOLD
                tst     sdm_hold        ; (held: no key stops it)
                bne     sdm_cont
#endif
                tstb
                beq     sdm_cont        ; (only let go)
#endif
                stab    sdm_quit
                tst     sdm_pass        ; (in its fade out already: as is)
                beq     sdm_cont
                ldab    #1
                stab    sdm_pass
                bra     sdm_cont
; sdm_next: the next entry (the speaker at rest: not timed)
sdm_next:       ldaa    sdm_top+3       ; (at rest: the mode, speaker off)
                lsra
                staa    VDG
                tst     sdm_quit        ; (a key: the end)
                bne     sdm_end
                ldx     sdm_list
                ldd     0,x             ; (its record; 0: the end)
                beq     sdm_end
                std     sdm_rec
                ldaa    2,x             ; (its times round)
                staa    sdm_pass
                inx
                inx
                inx
                stx     sdm_list
                ldx     sdm_rec
                ldd     4,x             ; (the loop, the fade out)
                std     sdm_st
                ldd     6,x
                std     sdm_cnt
                ldd     8,x
                std     sdm_tl
                ldd     10,x
                std     sdm_tcnt
                ldab    sdm_top+3       ; (its wrap bit, in the mode)
                lsrb
                orab    12,x
                stab    sdm_wbit
                lds     0,x             ; (its fade in and first time round)
                ldx     2,x
                jmp     sdm_top
sdm_end:        lds     sdm_sp
                jsr     frame_init      ; (the tick anew: interrupts on)
                ldaa    sdm_quit        ; (carry: a key stopped it)
                adda    #$FF
                rts

; its variables: here, not in the direct page (the cycles above are for
; extended addresses)
sdm_list:       fdb     0               ; the tune's next entry
sdm_sp:         fdb     0               ; the stack, as it was
sdm_rec:        fdb     0               ; the note's record
sdm_st:         fdb     0               ; its loop (less 1), groups
sdm_cnt:        fdb     0
sdm_tl:         fdb     0               ; its fade out (less 1), groups
sdm_tcnt:       fdb     0
sdm_pass:       fcb     0               ; times round left (0: in the fade out)
sdm_wbit:       fcb     0               ; the wrap bit, in the mode
#ifdef SDM_HOLD
sdm_hold:       fcb     0               ; not 0: no key stops it (set, clear)
#endif
sdm_kq:         fcb     0               ; the keys' rows, as last seen
sdm_quit:       fcb     0               ; a key pressed: the end
