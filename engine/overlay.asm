; overlay.asm: overlays, code (or data) kept on the SD card in one file and
; read into one RAM area when needed (as on the PDP-11's RSTS/E: a program
; bigger than its memory, its rarely used parts taking turns in one place).
;
; ovl_load      A = an overlay (0-255): read into OVL_BASE, unless it's the
;               one there already.  Carry set if it can't be read (B: the
;               BIOS's error), the area then holding nothing.  Uses A, B, X.
; ovl_load_to   A = an overlay, X = where, B = its length in pages (256
;               bytes): read there, always (an overlay assembled with
;               OVL_BEGIN_AT for that place, or data: a table put back as
;               it was).  Carry as ovl_load.
; ovl_drop      the area about to be used for something else: the next
;               ovl_load reads its overlay again.
;
; The game defines, before including this:
;   OVL_BASE    the area (any RAM the game doesn't need while an overlay
;               runs: e.g. a buffer the game fills afresh after)
;   OVL_SIZE    its size: each overlay's record in the file (a multiple
;               of 256)
;   OVL_PHYS    where the overlays are assembled (OVL_BEGIN: an address no
;               program loads, e.g. $C000: ROM)
;   OVL_FILE    the BIOS's file number for it (1 or 2)
;   s_ovl, S_OVL_LEN    the file's name (e.g. "AMOS.OVL") and its length
;
; The overlays: each between OVL_BEGIN N and OVL_END (macros.inc), its entry
; at OVL_BASE (or a table of jumps there).  An overlay may call anything
; resident; the resident code calls only into the overlay loaded; an
; overlay never loads another over itself.  The build: p2decb -o FILE
; OVL_PHYS-END writes those bytes to FILE (copy it to the SD with the
; program), the rest to the .BIN as usual.
;
; Reading takes the BIOS's time (a file opened, a seek, a read, closed):
; for moments that can wait (a game's start, its end), not mid-play.
; Needs hw.inc (the MCX32-SD's BIOS).

                if      OVL_SIZE # 256
                error   "OVL_SIZE: a multiple of 256"
                endif

ovl_load:
                cmpa    ovl_cur         ; (there already)
                bne     +
                clc
                rts
+               staa    ovl_n
                ldx     #OVL_BASE       ; (the area, all of it)
                stx     ovl_to
                ldab    #OVL_SIZE/256
                stab    ovl_pages
                ldaa    #$FF            ; (nothing there till it's read)
                staa    ovl_cur
                bsr     ovl_read
                bcs     +
                ldaa    ovl_n
                staa    ovl_cur
+               rts
ovl_load_to:
                staa    ovl_n
                stx     ovl_to
                stab    ovl_pages
                ldaa    #$FF            ; (what the area holds: no longer known
                staa    ovl_cur         ; ... for sure: read again next time)
ovl_read:                               ; overlay ovl_n: ovl_pages to ovl_to
                ldaa    #OVL_FILE       ; closed first (as BASIC does; an
                bsr     ovl_pb0         ; ... error ignored)
                ldab    #BIOS_CLOSE
                bsr     ovl_bios
                ldaa    #PB_IN|OVL_FILE ; opened
                bsr     ovl_pb0
                ldab    #BIOS_OPEN
                bsr     ovl_bios
                bcs     ovl_rr
                ldaa    ovl_n           ; its place: N * OVL_SIZE
                ldab    #OVL_SIZE/256
                mul                     ; (in pages: the 32-bit place is
                staa    ovl_pb+PB_BUF+1 ; ... 0:A:B:0)
                stab    ovl_pb+PB_LEN
                clr     ovl_pb+PB_BUF
                clr     ovl_pb+PB_LEN+1
                ldaa    #OVL_FILE
                staa    ovl_pb+PB_MODE
                ldab    #BIOS_SEEK
                bsr     ovl_bios
                bcs     ovl_e
                ldd     ovl_to          ; read
                std     ovl_pb+PB_BUF
                ldaa    ovl_pages
                clrb
                std     ovl_pb+PB_LEN
                ldab    #BIOS_READ      ; (the last one short: the end of
                bsr     ovl_bios        ; ... the file, an error, but read:
                ldd     ovl_pb+PB_LEN   ; ... fine; none read: no such
                beq     ovl_e           ; ... overlay, or the card's failed)
                bsr     ovl_close
                clc
ovl_rr:         rts
ovl_e:          pshb
                bsr     ovl_close
                pulb
                sec
                rts
ovl_drop:
                ldaa    #$FF
                staa    ovl_cur
                rts
ovl_close:
                ldaa    #OVL_FILE
                staa    ovl_pb+PB_MODE
                ldab    #BIOS_CLOSE
ovl_bios:                               ; B = the BIOS's function
                clra
                ldx     #ovl_pb
                jmp     MCX_BIOS
ovl_pb0:                                ; the block cleared, A its mode, the name
                ldx     #ovl_pb
                ldab    #PB_SIZE
-               clr     0,x
                inx
                decb
                bne     -
                staa    ovl_pb+PB_MODE
                ldd     #s_ovl
                std     ovl_pb+PB_NAME
                ldaa    #S_OVL_LEN
                staa    ovl_pb+PB_NLEN
                rts
ovl_cur:        fcb     $FF             ; (the one there: $FF none,
ovl_n:          fcb     0               ; ... the one wanted,
ovl_to:         fdb     0               ; ... where it goes,
ovl_pages:      fcb     0               ; ... its pages,
ovl_pb:         rmb     PB_SIZE         ; ... the BIOS's block)
