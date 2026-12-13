; pwm.asm: pulse-width tones (SND_PW, sound.asm): a held square, then
; the same note decaying (width 128 -> 1), a swell, the widths 128, 64,
; 32, 16 held in turn, plucked notes, a high bell.  make run-pwm
#define SND_PW 1
#define GFX_MODE GFX_ARTIFACT
#include "layout.inc"
                org     CODE
start:          sei
                lds     #STACK_TOP
                ldaa    #VDG_RG6|VDG_CSS
                staa    VDG
                staa    vdg_shadow
                jsr     frame_init
                ldx     #effs
fx_b1:          stx     cur
                ldx     0,x
                beq     done
                ldaa    #1
                jsr     snd_play
                ldaa    #100
                bsr     quiet
                ldx     cur
                inx
                inx
                bra     fx_b1
done:           bra     done
quiet:          psha
                jsr     frame_wait
                jsr     snd_frame
                pula
                deca
                bne     quiet
                rts
cur:            fdb     0
effs:           fdb     e_sq, e_dec, e_swell, e_steps, e_motif, e_bell, 0
D4              equ     1524
D3              equ     3048
A3              equ     2034
C3              equ     3420
e_sq:           fcb     60, SND_TONE                    ; (a square, held 1 s)
                fdb     D4, 0
                fcb     0
e_dec:          fcb     60, SND_TONE|SND_PWM            ; (decaying: 128 -> 1 in 1 s)
                fdb     D4, 0
                fcb     128, -2
                fcb     0
e_swell:        fcb     60, SND_TONE|SND_PWM            ; (a swell)
                fdb     D4, 0
                fcb     4, 2
                fcb     0
e_steps:        fcb     20, SND_TONE|SND_PWM            ; (steady widths: 128, 64, 32, 16)
                fdb     D4, 0
                fcb     128, 0
                fcb     20, SND_TONE|SND_PWM
                fdb     D4, 0
                fcb     64, 0
                fcb     20, SND_TONE|SND_PWM
                fdb     D4, 0
                fcb     32, 0
                fcb     20, SND_TONE|SND_PWM
                fdb     D4, 0
                fcb     16, 0
                fcb     0
e_motif:        fcb     16, SND_TONE|SND_PWM            ; (plucked: doo, doo-doo, doo+)
                fdb     D3, 0
                fcb     96, -6
                fcb     8, SND_TONE|SND_PWM
                fdb     D3, 0
                fcb     96, -10
                fcb     8, SND_TONE|SND_PWM
                fdb     D3, 0
                fcb     96, -10
                fcb     32, SND_TONE|SND_PWM
                fdb     A3, 0
                fcb     96, -3
                fcb     0
e_bell:         fcb     60, SND_TONE|SND_PWM            ; (a high bell: A5, fast then slow)
                fdb     508, 0
                fcb     128, -2
                fcb     0
#include "frame.asm"
#include "sound.asm"
                CODE_CHECK
