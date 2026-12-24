; macros.inc: assembler macros

; Debug markers: log the register to the emulator's debug port.
; Assembled only when DEBUG is non-zero (make DEBUG=1, the default).
DBGA            macro
                if DEBUG
                staa    DBGPORT
                endif
                endm

DBGB            macro
                if DEBUG
                stab    DBGPORT
                endif
                endm

; CPU meter: METER_ON when work starts, METER_OFF when it ends.  The VDG's
; color set flips while working, so the screen and the RG6 border turn
; green for exactly the work, like a raster-time bar.  Assembled only when
; METER is non-zero.  Goes through vdg_shadow so the speaker bit survives.
; Clobbers A.
METER_ON        macro
                if METER
                sei
                ldaa    vdg_shadow
                anda    #~VDG_CSS&$FF
                staa    vdg_shadow
                staa    VDG
                cli
                endif
                endm

METER_OFF       macro
                if METER
                sei
                ldaa    vdg_shadow
                oraa    #VDG_CSS
                staa    vdg_shadow
                staa    VDG
                cli
                endif
                endm

; VDG_SET: write A to the VDG latch through the shadow, keeping the
; speaker bit.  Clobbers A and X.
VDG_SET         macro
                sei
                anda    #~VDG_SND&$FF
                psha
                ldaa    vdg_shadow
                anda    #VDG_SND
                tsx
                oraa    0,x
                ins
                staa    vdg_shadow
                staa    VDG
                cli
                endm

; Music for the sound sequencer (sound.asm): notes from notes.inc.
; NOTE pitch, frames   a note, its last 2 frames silent (articulation)
; REST frames          silence
NOTE            macro   pitch,frames
                fcb     (frames)-2, SND_TONE
                fdb     pitch, 0
                fcb     2, SND_REST
                fdb     0, 0
                endm
REST            macro   frames
                fcb     frames, SND_REST
                fdb     0, 0
                endm

; DP_CHECK: after a program's direct-page variables (org PROG_DP ... rmb):
; stop the assembly if they reach the engine's scratch at ht_al ($00F8).
DP_CHECK        macro
                if      * > ht_al
                error   "direct-page variables overflow into the engine's scratch at $F8: move some to BSS"
                endif
                endm

; BSS_CHECK: the same for variables at BSS.
BSS_CHECK       macro
                if      * > BSS_END
                error   "BSS variables overflow into the stack"
                endif
                endm

; LOW_CHECK / CODE_CHECK: at the end of a program's low and main segments:
; stop the assembly if a segment outgrows its space.
LOW_CHECK       macro
                if      * > LOW_END
                error   "the low segment ($0400-$1FFF) is full"
                endif
                endm
CODE_CHECK      macro
                if      * > CODE_END
                error   "the main segment ($6000-$ADFF) is full: it ends at \{*}"
                endif
                endm

; Overlays (overlay.asm): code or data kept on the SD, read into one RAM
; area (OVL_BASE, OVL_SIZE bytes) when needed.  Each is assembled with the
; game (sharing all its labels) between OVL_BEGIN N and OVL_END: placed at
; OVL_PHYS + N * OVL_SIZE (an address no program loads: p2decb -o writes
; those bytes to the overlay file instead, at the same offset) but made to
; run at OVL_BASE.  Put them after the main segment's CODE_CHECK.
OVL_BEGIN       macro   N
                org     OVL_PHYS+(N)*OVL_SIZE
                phase   OVL_BASE
OVL_AT          set     OVL_BASE
                endm
OVL_BEGIN_AT    macro   N,BASE          ; (one to run elsewhere: ovl_load_to)
                org     OVL_PHYS+(N)*OVL_SIZE
                phase   BASE
OVL_AT          set     BASE
                endm
OVL_END         macro
                if      * > OVL_AT+OVL_SIZE
                error   "an overlay is bigger than OVL_SIZE"
                endif
                dephase
                endm
