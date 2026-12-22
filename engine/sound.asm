; sound.asm: the sound effect sequencer (the interrupt is in frame.asm).
;
; snd_play      X = effect, A = priority: start the effect unless one of
;               higher priority is playing.  Uses A, B, X.
; snd_frame     call once per frame (after frame_wait): steps the effect.
;               Uses A, B, X.  With SND_CLOCK (a compile-time option, n):
;               call it once an update; it steps the effect once every n
;               frames of the clock (frame_count), as many times as are
;               due: a slow update (a full scroll, say) doesn't stretch an
;               effect, its segments, slides and decays.  (A gap of 8
;               steps or more, as when sine music restarts the count:
;               one step.)  n: the game's frames an update (2 at 30 a
;               second), so its effects are written in updates as ever.
; snd_stop      silence.
;
; An effect is a list of segments, ended by a 0 byte:
;
;   fcb  FRAMES, MODE       MODE: SND_TONE, SND_NOISE or SND_REST
;   fdb  HALF, SWEEP        HALF: speaker half-period in E cycles (tone:
;                           frequency = 447443 / HALF Hz; noise: one random
;                           bit every HALF cycles).  SWEEP: added to HALF
;                           every frame (signed), for slides.
;   ...
;   fcb  0
;
; With SND_PW (a compile-time option, 1), a tone can have a width:
;
;   fcb  FRAMES, SND_TONE|SND_PWM
;   fdb  HALF, SWEEP
;   fcb  WIDTH, WSTEP       WIDTH: the speaker's on time, of 256ths of the
;                           period (128: half, a square, the loudest; 64:
;                           a quarter; to 1).  WSTEP: added every frame
;                           (signed), the width kept within 1 .. 128.
;                           A decay (WSTEP < 0) falls silent at its floor
;                           (the on time at SND_PW_MIN: see below).
;
; The speaker has one loudness, but a narrower pulse at the same pitch is
; quieter (its fundamental falls as sin(pi * WIDTH / 256): 64 is about
; -3 dB, 32 -8 dB, 16 -14 dB, 8 -20 dB), and thinner.  A width falling
; every frame is a decay (a pluck, a bell); rising, a swell.  The period
; stays the same: the same interrupts, the same cost.  The on time is
; kept to SND_PW_MIN (400 cycles) at least; a decay that reaches that
; floor stops there, silent for the rest of its segment.  Why 400: a
; speaker event can land up to ~170 cycles late (the interrupt's own
; time, a frame tick beside it); a square hides that, a short pulse
; doesn't: shorter on times crackle.  So this is for low notes: a bass
; decays far before the floor (D2: to a width of 8, -20 dB), the middle
; less (A3: 25, -10 dB; C5: 60, -3.5 dB), a high note hardly at all (E5:
; 75, -2 dB; above, none): those it silences at the floor, rather than a
; thin tail ringing on.
;
; With SND_MIX (a compile-time option, 1), noise can carry a tone (two
; voices on the one speaker):
;
;   fcb  FRAMES, SND_NOISE|SND_MIXT
;   fdb  HALF, SWEEP
;   fcb  K, 0               K: the tone's half-period in speaker events
;                           (1-255): frequency = 447443 / (HALF * K) Hz
;
; The events take turns: one the tone's level, the next a random bit,
; each held HALF cycles, so each voice is heard at about half its
; strength (a buzz with a pitch in it: a zap, an electrocution).  Not
; the two XORed: a random bit XOR anything is still just noise.  The
; SWEEP slides both (the tone keeps its place in the noise).  The cost
; of noise at the same HALF.
;
; Keep HALF >= SND_MIN_HALF: the interrupt costs ~128 cycles, so very
; short half-periods eat the CPU (~85% at SND_MIN_HALF).

SND_REST        equ     0
SND_TONE        equ     1
SND_NOISE       equ     $80
SND_PWM         equ     $40             ; (with SND_PW: a width follows)
SND_MIXT        equ     $20             ; (with SND_MIX, on noise: a tone in it)
SND_MIN_HALF    equ     150
SND_PW_MIN      equ     400             ; a pulse-width tone's shortest on time

snd_play:
                cmpa    snd_pri         ; lower priority than what's playing?
                bcs     sp_done         ; (snd_pri is 0 when nothing plays)
                staa    snd_pri
                stx     snd_ptr
                clr     snd_left        ; snd_frame loads the first segment
                if      SND_CLOCK
                ldab    frame_count     ; (its first step at the next call,
                subb    #SND_CLOCK      ; ... the rest by the clock from now)
                stab    snd_last
                endif
sp_done:        rts

snd_stop:
                clr     snd_ptr
                clr     snd_ptr+1
                clr     snd_left
sf_silence:
                ldx     #fi_count       ; silence the interrupt first, then
                stx     fi_disp+1       ; lengthen its period
                ldd     #FRAME_CYCLES
                std     snd_half
                clr     snd_mode
                clr     snd_pri
                rts

                if      SND_CLOCK
snd_frame:      ldaa    frame_count     ; (the frames since its last step)
                suba    snd_last
                cmpa    #8*SND_CLOCK
                bcs     sfc_b1
                ldaa    frame_count     ; (a long gap: one step)
                suba    #SND_CLOCK
                staa    snd_last
sfc_b1:         ldaa    frame_count     ; each step due: one
                suba    snd_last
                cmpa    #SND_CLOCK
                bcs     sfc_r
                ldaa    snd_last
                adda    #SND_CLOCK
                staa    snd_last
                bsr     snd_step
                bra     sfc_b1
sfc_r:          rts
snd_step:
                else
snd_frame:
                endif
                ldaa    snd_left
                beq     sf_next
                dec     snd_left
                if      SND_PW
                ldaa    snd_mode        ; (a width: its own steps)
                bita    #SND_PWM
                beq     sf_slide
                jmp     sf_pw
sf_slide:
                endif
                ldd     snd_half        ; slide the pitch
                addd    snd_sweep
                bmi     sf_clamp        ; slid below zero
                cmpa    #SND_MIN_HALF/256
                bhi     sf_set
                bcs     sf_clamp
                cmpb    #SND_MIN_HALF&$FF
                bcc     sf_set
sf_clamp:       ldd     #SND_MIN_HALF
sf_set:         std     snd_half        ; one STD: the interrupt sees both bytes
                rts
sf_next:
                ldx     snd_ptr         ; next segment
                beq     sf_silence      ; no effect
                ldaa    0,x
                beq     snd_stop        ; end of the effect
                staa    snd_left
                ldd     4,x
                std     snd_sweep
                stx     snd_ptr
                ldaa    1,x             ; (a rest: its HALF, 0, never stored: an
                beq     sf_rest0        ; ... interrupt between that and sf_rest's
                ldd     2,x             ; ... FRAME_CYCLES saw a period of 0 and
                std     snd_half        ; ... spun on one event till the counter
                ldaa    1,x             ; ... came round: ticks lost)
                staa    snd_mode        ; (sets the flags for the branches)
                bmi     +
                if      SND_PW
                bita    #SND_PWM
                bne     sf_pwnew
                endif
                ldx     #fi_tone        ; point the interrupt at its handler
                bra     ++
+
                if      SND_MIX
                bita    #SND_MIXT
                beq     sf_noise
                jmp     sf_mixnew
sf_noise:
                endif
                ldx     #fi_noise
+               stx     fi_disp+1
sf_adv:
                ldx     snd_ptr
                ldab    #6
                abx
                stx     snd_ptr
                rts
sf_rest0:       clr     snd_mode
sf_rest:
                ldx     #fi_count       ; a rest: silent, frame-length events
                stx     fi_disp+1
                ldd     #FRAME_CYCLES
                std     snd_half
                bra     sf_adv

                if      SND_PW
; a tone with a width: its period, width, the on and off times from them
sf_pwnew:       ldd     2,x
                std     snd_per
                ldd     6,x
                staa    snd_w
                stab    snd_wstep
                bsr     sf_pwset
                ldd     snd_hon         ; (the first event: as if it were off)
                std     snd_half
                ldx     #fi_pw
                stx     fi_disp+1
                ldx     snd_ptr         ; (8 bytes)
                ldab    #8
                abx
                stx     snd_ptr
                rts
sf_pw:          ldd     snd_per         ; (a frame on: the pitch slid, the
                addd    snd_sweep       ; ... width stepped)
                subd    #SND_MIN_HALF
                bpl     sfp_f1
                ldd     #0
sfp_f1:         addd    #SND_MIN_HALF
                std     snd_per
                ldaa    snd_w           ; (the width, unsigned, kept to
                ldab    snd_wstep       ; ... 1 .. 128)
                bmi     sfp_dn
                aba
                cmpa    #128
                bls     sfp_f2
                ldaa    #128
                bra     sfp_f2
sfp_dn:         aba                     ; (down: no carry, or 0: below 1)
                bcc     sfp_lo
                tsta
                bne     sfp_f2
sfp_lo:         ldaa    #1
sfp_f2:         staa    snd_w
                bsr     sf_pwset
                tst     snd_wstep       ; (a decay at its floor, the on
                bpl     sfp_r           ; ... time as short as it can be:
                ldd     snd_hon         ; ... silent now, not a thin tail
                subd    #SND_PW_MIN     ; ... ringing on: a high note's
                bne     sfp_r           ; ... floor is still loud)
                ldx     #fi_count
                stx     fi_disp+1
                ldd     #FRAME_CYCLES
                std     snd_half
sfp_r:          rts
; sf_pwset: the on time = the half-period * width / 128 (SND_PW_MIN at
; least), the off time the rest of the period; each one STD (the
; interrupt sees both bytes).  Its scratch on the stack, never in
; snd_hon: the interrupt reads that any moment (a part-product there
; once held the speaker on ~20 ms: a "bounce" in a long note).  Uses X.
sf_pwset:       ldaa    snd_per+1       ; (per * w: 24 bits; / 128)
                ldab    snd_w
                mul
                pshb                    ; (scratch: lo * w)
                psha
                ldaa    snd_per
                ldab    snd_w
                mul
                tsx
                addb    0,x
                adca    #0
                asl     1,x
                rolb
                rola
                ins
                ins
                subd    #SND_PW_MIN  
                bcc     sfp_f3
                ldd     #0
sfp_f3:         addd    #SND_PW_MIN  
                std     snd_hon
                ldd     snd_per
                asld
                subd    snd_hon
                std     snd_hoff
                rts
                endif

                if      SND_MIX
; noise with a tone: the tone's half-period (events), its count, its level
sf_mixnew:      ldaa    6,x
                staa    snd_mixk
                staa    snd_mixc
                clr     snd_mixp
                ldx     #fi_mix
                stx     fi_disp+1
                ldx     snd_ptr         ; (8 bytes)
                ldab    #8
                abx
                stx     snd_ptr
                rts
snd_mixk:       fcb     0               ; (its variables: here, not the direct
snd_mixc:       fcb     0               ; ... page)
snd_mixp:       fcb     0
snd_mixs:       fcb     0
                endif
