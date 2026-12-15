; sndbg.asm: a background line under the sound effects (a bass, say):
; its notes played in time, each only if no effect is playing.
;
; bg_start      X = a line, D = a wait before its first note (16ths of
;               a frame: 0, at once): play it from its start, round and
;               round (the wait only before it begins).  Uses A, X.
; bg_stop       stop it (a note of it playing: silenced).  Uses A, B, X.
; bg_frame      call once an update, after snd_frame: starts its notes
;               when they're due.  Uses A, B, X.
;
; A line:  fcb FRAMES       each entry: a note, the frames till the next
;          fdb NOTE         ... (1-127); NOTE: an effect (sound.asm), or
;          ...              ... 0 for a rest
;          fcb 0            the end: round again from the start
;
; bg_rate       the tempo: 16 as written (the default), 24 half as fast
;               again, 8 half the speed (frames counted times it / 16).
;               Set it any time: the note playing keeps its start.
;
; Its notes are effects played at priority 0, so any effect (priority 1
; or more) takes the speaker from them; a note falling due while one
; plays is skipped, and the line comes back on its next note: the beat
; never shifts.  Short, plucked notes (pulse-width decays, SND_PW) suit:
; an effect cutting one off sounds like phrasing.  Timed by frame_count,
; not by the calls: a slow update doesn't slow the line.  After a long
; gap (sine music, which restarts the frame count; a scene without the
; calls) it picks up again at the note it was on.

bg_start:       stx     bg_line
                stx     bg_ptr
                std     bg_left
                ldaa    frame_count
                staa    bg_last
                rts

bg_stop:        clr     bg_line
                clr     bg_line+1
                tst     snd_pri         ; (its note playing: silenced; an
                bne     bgs_r           ; ... effect: as it is)
                jmp     snd_stop
bgs_r:          rts

bg_frame:       ldx     bg_line
                beq     bgf_r
                ldab    frame_count     ; (the frames since the last call)
                tba
                suba    bg_last
                stab    bg_last
                cmpa    #64             ; (a long gap: as if one)
                bcs     bgf_f0
                ldaa    #1
bgf_f0:         ldab    bg_rate         ; (in 16ths of a frame, at its tempo)
                mul
                std     bg_t
                ldd     bg_left
                subd    bg_t
                std     bg_left
                bgt     bgf_r
                ldx     bg_ptr          ; (its next note)
                ldab    0,x
                bne     bgf_f1
                ldx     bg_line
                ldab    0,x
bgf_f1:         clra                    ; (from when it was due: no drift)
                asld
                asld
                asld
                asld
                addd    bg_left
                std     bg_left
                pshx
                inx
                inx
                inx
                stx     bg_ptr
                pulx
                ldx     1,x
                beq     bgf_r           ; (a rest)
                tst     snd_pri         ; (an effect playing: skipped)
                bne     bgf_r
                clra
                jmp     snd_play
bgf_r:          rts

bg_line:        fdb     0               ; (its variables: here)
bg_ptr:         fdb     0
bg_left:        fdb     0               ; (16ths of a frame)
bg_last:        fcb     0
bg_rate:        fcb     16
bg_t:           fdb     0
