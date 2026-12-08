; hirise.asm: HI-RISE SPIES, benchmark 1: the building and its scroll.
;
; RG6 in artifact color (as StarFall).  A building of line patterns
; (bench/hirise_bld.inc, made by tools/hirise.py): every row of the
; building is one of a few dozen 32-byte lines.  Under a 16-line bar the
; screen shows 176 lines: three floors (56 lines each) and a little more.
; The view holds a while, then scrolls smoothly to the next three floors
; (down to the street, then back up), drawing only the lines whose
; pattern changes (as BUMPER JUMPER's road).
;
; 30 updates a second (each two frame ticks after the last began).  Each
; update's cycles go to the debug port: $FE, then the 16-bit count.
;
;   1-8   scroll speed (lines an update: 1, 2, 3, 4, 6, 8, 12, 16)
;
;   make run-hirise      (DBGLOG=FILE: the debug port's log)

#define GFX_MODE GFX_ARTIFACT
#include "layout.inc"

BAR             equ     16              ; the bar's lines at the top
VIEW            equ     192-BAR         ; the building's lines shown
STEP_VIEW       equ     3*HB_FLOOR_H    ; a scroll: three floors
HOLD_T          equ     60              ; updates a view holds (2 s)
MAX_TOP         equ     HB_ROWS-VIEW

                org     BSS
vt              rmb     2               ; the view's top row (building)
vt_to           rmb     2               ; ... where it's going
vt_dir          rmb     1               ; ... down ($00) or up ($FF)
hold            rmb     1               ; updates still to hold
spd             rmb     1               ; lines an update
nextt           rmb     1               ; the next update's tick
t0              rmb     2               ; the update's start (FRC)
li              rmb     1               ; ... the line,
cl_d            rmb     2               ; cp_line: the line's last byte,
cl_s            rmb     2               ; ... the stack
vt_old          rmb     2               ; the view drawn
first           rmb     1               ; nothing drawn yet
bp              rmb     2               ; redraw: the boundary,
rw_d            rmb     2               ; ... the scroll (signed),
rw_r            rmb     2               ; ... a boundary's row,
rw_t            rmb     2               ; ... a limit,
rw_lo           rmb     2               ; ... its lines lo .. hi-1,
rw_hi           rmb     2
rw_end          rmb     2               ; ... the lines drawn so far
dr_n            rmb     1               ; draw_run: lines left, the row
dr_rp           rmb     2               ; ... table's place

                org     CODE
start:          sei
                lds     #STACK_TOP
                jsr     gfx_init
                ldaa    #1              ; nothing drawn yet
                staa    first
                ldaa    #TXT_WHITE
                staa    txt_col
                ldx     #TXT_AT(5,1)
                ldd     #s_title
                jsr     txt_str
                ldd     #0
                std     vt
                std     vt_to
                clr     vt_dir
                ldaa    #HOLD_T
                staa    hold
                ldaa    #4
                staa    spd
                jsr     redraw
                jsr     frame_init
                ldaa    frame_count
                staa    nextt
loop:           ldaa    frame_count     ; two ticks after the last began
                suba    nextt
                bmi     loop
                ldaa    nextt
                adda    #2
                staa    nextt
                ldd     FRC
                std     t0
                jsr     keys
                jsr     view_move
                jsr     redraw
lp_end:         ldd     FRC             ; its cycles: to the debug port
                subd    t0
                psha
                ldaa    #$FE
                DBGA
                pula
                DBGA
                tba
                DBGA
                bra     loop

; keys: 1-8 the speed
keys:           ldx     #keytab
ky_b1:          ldaa    0,x
                beq     ky_r
                staa    P1DAT
                ldaa    KBD
                anda    1,x
                beq     ky_hit
                inx
                inx
                inx
                bra     ky_b1
ky_hit:         ldaa    2,x
                staa    spd
ky_r:           ldaa    #$FF
                staa    P1DAT
                rts
keytab:         fcb     $FF-$02,$10,1   ; 1 (column 1, row 4)
                fcb     $FF-$04,$10,2
                fcb     $FF-$08,$10,3
                fcb     $FF-$10,$10,4
                fcb     $FF-$20,$10,6
                fcb     $FF-$40,$10,8
                fcb     $FF-$80,$10,12  ; 7
                fcb     $FF-$01,$20,16  ; 8 (column 0, row 5)
                fcb     0

; view_move: hold, then on toward vt_to by spd; there, the next target
view_move:      tst     hold
                beq     vm_go
                dec     hold
                bne     vm_r
                ldd     vt              ; (held: the next view)
                tst     vt_dir
                bne     vm_up
                addd    #STEP_VIEW
                std     cl_d            ; (no CMPD on the 6803)
                subd    #MAX_TOP
                ldd     cl_d
                bls     vm_set
                ldd     #MAX_TOP
                bra     vm_set
vm_up:          subd    #STEP_VIEW
                bcc     vm_set
                ldd     #0
vm_set:         std     vt_to
vm_r:           rts
vm_go:          ldd     vt
                subd    vt_to
                beq     vm_there
                bcs     vm_down         ; (vt below the target: down)
                ldd     vt              ; up by spd, not past it
                subb    spd
                sbca    #0
                std     cl_d
                subd    vt_to
                ldd     cl_d
                bcc     vm_s
                ldd     vt_to
                bra     vm_s
vm_down:        ldd     vt
                addb    spd
                adca    #0
                std     cl_d
                subd    vt_to
                ldd     cl_d
                bls     vm_s
                ldd     vt_to
vm_s:           std     vt
                rts
vm_there:       ldaa    #HOLD_T         ; arrived: hold; at an end, turn
                staa    hold
                ldd     vt
                beq     vm_t1
                subd    #MAX_TOP
                bne     vm_r2
                ldaa    #$FF
                staa    vt_dir
                rts
vm_t1:          clr     vt_dir
vm_r2:          rts

; redraw: the lines the scroll changed.  After a scroll of d lines only a
; line with a pattern change (a boundary, hb_bnd) within d rows of it can
; differ: down, line L (row vt+L) differs for a boundary r with
; vt+L-d < r <= vt+L (L = r-vt .. r-vt+d-1); up by e, for vt+L < r <=
; vt+L+e (L = r-vt-e .. r-vt-1).  Those lines drawn, nothing else; a
; jump of a whole view or more (or the first): every line
redraw:         tst     first
                beq     rw_f00
                jmp     rw_all
rw_f00:         ldd     vt
                subd    vt_old
                bne     rw_f0
                rts
rw_f0:          std     rw_d            ; (signed: + down)
                bpl     rw_f1           ; (A's sign, from the STD)
                coma                    ; (up: e = -d)
                comb
                addd    #1
rw_f1:          subd    #VIEW
                bcs     rw_f1a
                jmp     rw_all
rw_f1a:
                clr     rw_end          ; (lines drawn so far: below this)
                clr     rw_end+1
                ldd     vt_old          ; the boundaries from the first
                tst     rw_d            ; ... past the lower view top
                bpl     rw_f2
                ldd     vt
rw_f2:          jsr     bnd_from
rw_b1:          ldx     bp              ; each boundary r
                ldd     0,x
                std     rw_r
                ldaa    rw_d            ; (past the view's bottom: done;
                bmi     rw_u1           ; ... down: r >= vt+VIEW, up:
                ldd     vt              ; ... r > vt_old+VIEW)
                addd    #VIEW
                std     rw_t
                ldd     rw_r
                subd    rw_t
                bcc     rw_done
                ldd     rw_r            ; (down: lo = r-vt, hi = lo+d)
                subd    vt
                std     rw_lo
                addd    rw_d
                std     rw_hi
                bra     rw_f3
rw_u1:          ldd     vt_old
                addd    #VIEW
                subd    rw_r
                bcs     rw_done
                ldd     rw_r            ; (up: hi = r-vt, lo = hi-e)
                subd    vt
                std     rw_hi
                addd    rw_d
                std     rw_lo
rw_f3:          ldd     rw_lo           ; (lo no lower than 0 and what's
                bpl     rw_f4           ; ... drawn already; hi no higher
                ldd     #0              ; ... than the view)
rw_f4:          std     rw_lo
                subd    rw_end
                bcc     rw_f5
                ldd     rw_end
                std     rw_lo
rw_f5:          ldd     rw_hi
                subd    #VIEW
                bcs     rw_f6
                ldd     #VIEW
                std     rw_hi
rw_f6:          ldd     rw_hi
                std     rw_end
                ldaa    rw_hi+1         ; the lines lo .. hi-1
                suba    rw_lo+1
                bls     rw_nx
                ldab    rw_lo+1
                jsr     draw_run
rw_nx:          ldx     bp
                inx
                inx
                stx     bp
                jmp     rw_b1
rw_done:        ldd     vt
                std     vt_old
                rts
rw_all:         clr     first
                ldaa    #VIEW
                clrb
                jsr     draw_run
                bra     rw_done

; bnd_from: D = a row: bp = the first boundary past it
bnd_from:       std     rw_t
                ldx     #hb_bnd
bf_b1:          ldd     0,x
                subd    rw_t
                bhi     bf_r
                inx
                inx
                bra     bf_b1
bf_r:           stx     bp
                rts

; draw_run: A = lines (1-VIEW), B = the first: each drawn with its row's
; pattern (the row's place and the line's stepped, not worked out anew)
draw_run:       staa    dr_n
                stab    li
                clra
                addd    vt
                addd    #hb_rows
                std     dr_rp
                ldaa    li
                adda    #BAR
                ldab    #ROW_BYTES
                mul
                addd    #SCREEN+31
                std     cl_d
dr_b1:          ldx     dr_rp           ; (its pattern's place)
                ldab    0,x
                inx
                stx     dr_rp
                aslb
                ldx     #hb_pp
                abx
                ldx     0,x
                bsr     cp_line
                ldd     cl_d
                addd    #ROW_BYTES
                std     cl_d
                dec     dr_n
                bne     dr_b1
                rts

; cp_line: X = a pattern: to the line ending at cl_d (32 bytes pushed,
; the last first; interrupts off meanwhile, the stack being the screen)
cp_line:        sei
                sts     cl_s
                lds     cl_d
i               set     30
                rept    16
                ldd     i,x
                pshb
                psha
i               set     i-2
                endm
                lds     cl_s
                cli
                rts

s_title:        fcc     "HI-RISE SPIES  BENCH 1: SCROLL"
                fcb     0

#include "gfx.asm"
#include "frame.asm"
#include "text.asm"
#include "hirise_bld.inc"
