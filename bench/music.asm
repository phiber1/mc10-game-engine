; music.asm: the sine music player (engine/sdmusic.asm) on a graphics
; screen.  Draws a picture in artifact color, plays tunes/demo.tun over
; it (a melody over a bass line; the screen staying in its mode), then
; SPACE plays it again.  (tunes/test.tun: single pitches and pairs, for
; checking pitch.)  The
; debug port gets $01 as the tune starts and $02 (or $03: a key stopped
; it) as it ends.

#include "layout.inc"

                org     CODE
start:          sei
                lds     #STACK_TOP
                jsr     gfx_init
                jsr     gfx_cls
                jsr     frame_init
                ldx     #SCREEN         ; (stripes of the three colors, so a
                ldaa    #$55            ; ... switch to text mode would show)
st_b1:          staa    0,x
                inx
                cpx     #SCREEN+64*32
                bne     st_b1
                ldaa    #$AA
st_b2:          staa    0,x
                inx
                cpx     #SCREEN+128*32
                bne     st_b2
                ldaa    #TXT_WHITE
                staa    txt_col
                ldx     #TXT_AT(150,8)
                ldd     #s_title
                jsr     txt_str
play:           ldaa    #1
                DBGA
                ldx     #tune_demo
                jsr     sdm_play
                ldaa    #2
                adca    #0
                DBGA
wait:           jsr     frame_wait      ; (SPACE: again)
                jsr     kbd_read
                ldaa    joy
                bita    #J_FIRE
                beq     wait
                bra     play
s_title:        fcc     "SINE MUSIC DEMO"
                fcb     0

#include "gfx.asm"
#include "frame.asm"
#include "sound.asm"
#include "input.asm"
#include "text.asm"
#include "sdmusic.asm"
#include "demo_tun.inc"
                CODE_CHECK
