; layout.inc: CPU, memory layout and direct-page variables.
; Included first by every program.
;
; Two memory layouts.  #define MEM_20K 1 before including this file for a
; stock MC-10 with Tandy's 16K RAM pack (20K in all), loaded from cassette
; (CLOADM; build NAME.c10 with LOAD 5000):
;   $0080-$00FF  6803 internal RAM: engine variables (direct page, fast)
;   $4000-$4FFF  the internal 4K: all of it the screen (the VDG sees only
;                this 4K); but $4206-$4208 is the stock ROM's timer
;                interrupt hook (its vector points there): a program using
;                the timer's interrupt keeps a JMP there (VEC_HOOK)
;   $5000-$8BFF  CODE (15K), in the pack
;   $8C00-$8EFF  BSS; $8F00-$8FFF the stack (BASIC's stack is up here
;                while CLOADM runs: nothing loads above CODE_END)
;
; Otherwise (the default): 8K internal mod + MCX32-SD.  Programs load with the
; MCX32-SD's LOADM from a DECB .BIN of up to two segments:
;   $0080-$00FF  6803 internal RAM: engine variables (direct page, fast)
;   $0200-$03FF  MCX BASIC's interrupt hooks and variables: LOADM uses them
;   $0400-$1FFF  LOW: the low segment (MCX32-SD SRAM, 7K): sprites, tables
;   $2000-$3FFF  MCX32-SD flash (BIOS); $3C00-$3FFF is the top gutter
;   $4000-$57FF  RG6 screen
;   $5800-$5BFF  bottom gutter (hidden rows 192-223, see sprite.asm)
;   $5C00-$5EFF  BSS: programs' ordinary variables (org BSS)
;   $5F00-$5FFF  stack (grows down from $5FFF)
;   $6000-$ADFF  CODE: the main segment (19.5K); above it, BASIC's stack
;                and string space are in use while LOADM runs

                cpu     6801            ; the 6803 is a ROM-less 6801
                page    0               ; no listing page breaks

#ifndef DEBUG
#define DEBUG 1
#endif
#ifndef MEM_20K
#define MEM_20K 0
#endif
#ifndef METER
#define METER 0
#endif
#ifndef OBJ_EXTRA
#define OBJ_EXTRA 0
#endif
#ifndef AN_BASE
#define AN_BASE 0
#endif
#ifndef STAR_TOP
#define STAR_TOP 0                      /* stars.asm: first row of the star field */
#endif
#ifndef FL_HALFX
#define FL_HALFX 0
#endif
#ifndef DEBUG_TICK
#define DEBUG_TICK 0
#endif
#ifndef SND_PW
#define SND_PW 0                        /* sound.asm: pulse-width tones */
#endif
#ifndef SND_MIX
#define SND_MIX 0                       /* sound.asm: noise with a tone in it */
#endif
#ifndef SND_CLOCK
#define SND_CLOCK 0                     /* sound.asm: steps by the clock */
#endif

#include "hw.inc"
#include "macros.inc"
#include "notes.inc"

; ---------------------------------------------------------------- graphics mode
; Choose the graphics mode before including this file (defaults: artifact
; color, as the engine's demos use):
;
;   #define GFX_MODE GFX_CG6    GFX_MONO      RG6 256x192, 2 colors
;                               GFX_ARTIFACT  RG6 with CSS=1 on NTSC: 128x192,
;                                             4 artifact colors (NTSC only)
;                               GFX_CG6       CG6 128x192, 4 real colors
;                                             (NTSC and PAL)
;   #define GFX_CSS 0           the VDG's color set: CG6 0 green/yellow/blue/
;                               red, 1 buff/cyan/magenta/orange; MONO 0 green
;                               on black, 1 buff on black (default 1, or 0
;                               for CG6; ARTIFACT needs 1)
;   #define GFX_BG CG_BLUE      the background color (default 0: black, or
;                               green/buff in CG6): gfx_cls fills with it,
;                               text draws onto it.  Halo sprites take the
;                               same color with spritec's "bg" option.
;
; gives GFX_VDG (the VDG byte), GFX_FILL (a byte of background pixels) and
; GFX_2BPP (CG6 and ARTIFACT: 4 pixels a byte, sprite x 0-127).  gfx.asm
; has gfx_init and gfx_cls.
#define GFX_MONO 0
#define GFX_ARTIFACT 1
#define GFX_CG6 2
#ifndef GFX_MODE
#define GFX_MODE GFX_ARTIFACT
#endif
#ifndef GFX_CSS
#if GFX_MODE == GFX_CG6
#define GFX_CSS 0
#else
#define GFX_CSS 1
#endif
#endif
#ifndef GFX_BG
#define GFX_BG 0
#endif

CG_GREEN        equ     0               ; CG6 colors (pixel values), CSS=0
CG_YELLOW       equ     1
CG_BLUE         equ     2
CG_RED          equ     3
CG_BUFF         equ     0               ; ... CSS=1
CG_CYAN         equ     1
CG_MAGENTA      equ     2
CG_ORANGE       equ     3
; COLOR_BYTE(c): a byte of four pixels of color c (2-bit modes): for
; txt_col, fills
COLOR_BYTE      function c,(c)*$55

#if GFX_MODE == GFX_CG6
GFX_VDG         equ     VDG_AG|VDG_GM2|VDG_GM1|((GFX_CSS)*VDG_CSS)
GFX_FILL        equ     (GFX_BG)*$55
GFX_2BPP        equ     1
#elif GFX_MODE == GFX_ARTIFACT
GFX_VDG         equ     VDG_RG6|((GFX_CSS)*VDG_CSS)
GFX_FILL        equ     (GFX_BG)*$55
GFX_2BPP        equ     1
#else
GFX_VDG         equ     VDG_RG6|((GFX_CSS)*VDG_CSS)
GFX_FILL        equ     (GFX_BG)*$FF
GFX_2BPP        equ     0
#endif

; TXT_AT(row, col): the screen address of a text cell (row in pixel rows,
; col 0-31).  See text.asm.
TXT_AT          function row,col,SCREEN+(row)*ROW_BYTES+(col)

#if MEM_20K
STACK_TOP       equ     $8FFF
BSS             equ     $8C00           ; ordinary variables, up to BSS_END
BSS_END         equ     $8F00
CODE            equ     $5000
CODE_END        equ     $8C00           ; (BASIC's stack while CLOADM runs)
LOW             equ     CODE            ; (no low segment)
LOW_END         equ     CODE
VEC_HOOK        equ     $4206           ; the stock ROM's timer interrupt hook
SCREEN_4K_END   equ     $5000           ; the internal 4K's end
#else
STACK_TOP       equ     $5FFF
BSS             equ     $5C00           ; ordinary variables, up to BSS_END
BSS_END         equ     $5F00
CODE            equ     $6000
CODE_END        equ     $AE00           ; LOADM's own stack is at ~$AF2C
LOW             equ     $0400           ; the low segment
LOW_END         equ     $2000
#endif

; ---------------------------------------------------------------- direct page
                org     $0080
frame_count     rmb     1               ; incremented by the frame tick
spr_col         rmb     1               ; sprite.asm scratch
spr_scr         rmb     2
obj_first       rmb     2               ; sprman.asm: the object table
obj_end         rmb     2
sm_obj          rmb     2               ; sprman.asm scratch
sm_desc         rmb     2
sm_tab          rmb     2
joy             rmb     1               ; input.asm: J_* bits
vdg_shadow      rmb     1               ; last value written to the VDG latch
snd_mode        rmb     1               ; frame.asm / sound.asm: 0, tone, noise
snd_half        rmb     2               ; speaker half-period (E cycles)
snd_facc        rmb     2               ; cycles to the next frame tick
snd_tt          rmb     2               ; cycles to the next speaker event
fi_step         rmb     2               ; frame.asm: cycles to the event scheduled
snd_lfsr        rmb     2               ; noise generator
snd_ptr         rmb     2               ; next segment of the effect
snd_sweep       rmb     2               ; per-frame change of snd_half
snd_left        rmb     1               ; frames left in this segment
snd_pri         rmb     1               ; priority of the playing effect
                if      SND_CLOCK
snd_last        rmb     1               ; sound.asm: frame_count at its last step
                endif
                if      SND_PW
snd_per         rmb     2               ; a pulse-width tone: its half-period,
snd_w           rmb     1               ; ... its width (1-128: 128 a square),
snd_wstep       rmb     1               ; ... the width's change a frame,
snd_hon         rmb     2               ; ... the speaker's on time, off
snd_hoff        rmb     2               ; ... time (E cycles)
                endif
ht_a            rmb     2               ; sprman.asm hit_test: the two objects
ht_b            rmb     2
fl_obj          rmb     2               ; flight.asm
fl_pc           rmb     2
fl_event        rmb     1               ; set by P_EVENT for the game
fl_tx           rmb     1               ; P_AIM target
fl_ty           rmb     1
fl_oct          rmb     1               ; fl_aim scratch
fl_adx          rmb     1
fl_ady          rmb     1
fl_den          rmb     1
fl_q            rmb     1
st_ptr          rmb     2               ; stars.asm
st_a            rmb     2
st_m            rmb     1
st_seed         rmb     2
st_half         rmb     1               ; which half of the stars moves next
st_behind       rmb     1               ; stars pass behind the screen's contents
an_obj          rmb     2               ; sprman.asm animation
an_tmp          rmb     2
sm_band         rmb     1               ; sprman: rows of a status band (0 = none)
sm_dirty        rmb     1               ; sprman: sprites touched the band
txt_col         rmb     1               ; text.asm: color mask
tx_scr          rmb     2
tx_scr2         rmb     2
tx_g            rmb     2
tx_s            rmb     2
tx_r            rmb     5
tx_n            rmb     1               ; txt_bcd: number of BCD bytes
cs_list         rmb     2               ; colswap.asm
cs_tab          rmb     2
cs_n            rmb     1
cs_t            rmb     1
PROG_DP         equ     *               ; programs' direct-page variables start here
; hit_test scratch lives at $00F8-$00FF
ht_al           equ     $F8             ; visible left, top of a
ht_aw           equ     $FA             ; visible width, height of a
ht_bl           equ     $FC
ht_v            equ     $FE
; PROG_DP-$00F7: free for programs (org PROG_DP).  End a program's
; direct-page block with DP_CHECK: it fails the assembly if the block runs
; into the hit_test scratch at $00F8 (which silently corrupts variables).
