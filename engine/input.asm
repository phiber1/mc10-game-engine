; input.asm: keyboard as a joystick.
;
; kbd_read      read W A S Z (the emulator's arrow keys) and SPACE into
;               joy (direct page): J_UP, J_DOWN, J_LEFT, J_RIGHT, J_FIRE,
;               and with them the joysticks of an Alice/Extension
;               Multiport (either port: a one-player game takes whichever
;               stick is plugged in).  About 110 cycles.  Uses A, B.
;
; A PiKey-10 needs nothing here: it presents a joystick as those keys.
; The Multiport's sticks are memory-mapped: $BF34 the left port, $BF30
; the right, bit 0 up, 1 down, 2 left, 3 right, 4 fire, set while pressed
; (the same bits as joy's).  Without the Multiport those addresses read
; as the keyboard's rows, all 1s with no column selected: up and down at
; once, which no stick can do, so a reading like that is ignored.
;
; The MC-10 keyboard is an 8x7 matrix: writing port 1 with one bit low
; selects a column, and reading $BFFF gives the rows (0 = pressed).

J_UP            equ     $01
J_DOWN          equ     $02
J_LEFT          equ     $04
J_RIGHT         equ     $08
J_FIRE          equ     $10
MP_LEFT         equ     $BF34           ; the Multiport's joystick ports
MP_RIGHT        equ     $BF30

kbd_read:
                clrb
                ldaa    #$FF-$80        ; column 7: W (row 2), SPACE (row 3)
                staa    P1DAT
                ldaa    KBD
                bita    #$04
                bne     +
                orab    #J_UP
+               bita    #$08
                bne     +
                orab    #J_FIRE
+               ldaa    #$FF-$02        ; column 1: A (row 0)
                staa    P1DAT
                ldaa    KBD
                bita    #$01
                bne     +
                orab    #J_LEFT
+               ldaa    #$FF-$08        ; column 3: S (row 2)
                staa    P1DAT
                ldaa    KBD
                bita    #$04
                bne     +
                orab    #J_RIGHT
+               ldaa    #$FF-$04        ; column 2: Z (row 3)
                staa    P1DAT
                ldaa    KBD
                bita    #$08
                bne     +
                orab    #J_DOWN
+               ldaa    #$FF            ; deselect all columns
                staa    P1DAT
                stab    joy
                ldaa    MP_LEFT         ; the Multiport's sticks
                bsr     kr_mp
                ldaa    MP_RIGHT
kr_mp:          anda    #$1F            ; (a stick: never up and down, or
                tab                     ; left and right, at once)
                andb    #J_UP|J_DOWN
                cmpb    #J_UP|J_DOWN
                beq     kr_r
                tab
                andb    #J_LEFT|J_RIGHT
                cmpb    #J_LEFT|J_RIGHT
                beq     kr_r
                oraa    joy
                staa    joy
kr_r:           rts
