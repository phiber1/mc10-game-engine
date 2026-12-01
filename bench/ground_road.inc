; ground_road.inc: made by tools/roadgen.py (TOPW 200): the road's
; shape, a descriptor a character row (see the tool)
ROAD_TOPW       equ     200             ; dots (of 256) at the ground's top
road4:
                fcb     $03,$01,$07,$0B
                fcb     $02,$01,$05,$0A
                fcb     $01,$01,$01,$02
                fcb     $01,$00
                fcb     $00,$01,$07,$0B
road6:
                fcb     $03,$01,$1F,$2F
                fcb     $02,$01,$17,$2B
                fcb     $01,$01,$05,$02
                fcb     $01,$01,$1F,$2F
                fcb     $00,$01,$17,$2B
roadflat:
                fcb     $00,$00
                fcb     $00,$00
                fcb     $00,$00
                fcb     $00,$00
                fcb     $00,$00
