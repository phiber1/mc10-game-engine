; road_car.inc: made by tools/carspr.py: the cars' shapes (see the tool)
car_shp:
                fcb     $F0,$FF,$FF,$0F,$00,$00,$0A,$00,$00
                fcb     $C0,$3F,$FF,$3F,$C0,$00,$2A,$80,$00
                fcb     $00,$0F,$FF,$B5,$E0,$00,$AA,$A0,$00
                fcb     $C0,$3F,$FF,$3F,$C0,$00,$2A,$80,$00
                fcb     $C0,$3F,$FF,$3F,$C0,$00,$2A,$80,$00
                fcb     $00,$0F,$FF,$B5,$E0,$00,$AA,$A0,$00
                fcb     $C0,$3F,$FF,$3F,$C0,$00,$2A,$80,$00
                fcb     $FC,$3F,$FF,$03,$C0,$00,$02,$80,$00
                fcb     $F0,$0F,$FF,$0F,$F0,$00,$0A,$A0,$00
                fcb     $C0,$03,$FF,$2D,$78,$00,$2A,$A8,$00
                fcb     $F0,$0F,$FF,$0F,$F0,$00,$0A,$A0,$00
                fcb     $F0,$0F,$FF,$0F,$F0,$00,$0A,$A0,$00
                fcb     $C0,$03,$FF,$2D,$78,$00,$2A,$A8,$00
                fcb     $F0,$0F,$FF,$0F,$F0,$00,$0A,$A0,$00
                fcb     $FF,$0F,$FF,$00,$F0,$00,$00,$A0,$00
                fcb     $FC,$03,$FF,$03,$FC,$00,$02,$A8,$00
                fcb     $F0,$00,$FF,$0B,$5E,$00,$0A,$AA,$00
                fcb     $FC,$03,$FF,$03,$FC,$00,$02,$A8,$00
                fcb     $FC,$03,$FF,$03,$FC,$00,$02,$A8,$00
                fcb     $F0,$00,$FF,$0B,$5E,$00,$0A,$AA,$00
                fcb     $FC,$03,$FF,$03,$FC,$00,$02,$A8,$00
                fcb     $FF,$C3,$FF,$00,$3C,$00,$00,$28,$00
                fcb     $FF,$00,$FF,$00,$FF,$00,$00,$AA,$00
                fcb     $FC,$00,$3F,$02,$D7,$80,$02,$AA,$80
                fcb     $FF,$00,$FF,$00,$FF,$00,$00,$AA,$00
                fcb     $FF,$00,$FF,$00,$FF,$00,$00,$AA,$00
                fcb     $FC,$00,$3F,$02,$D7,$80,$02,$AA,$80
                fcb     $FF,$00,$FF,$00,$FF,$00,$00,$AA,$00
cs_off:
cs_off0:
                ldd     cf_cn+0
                std     0,x
                ldaa    cf_cn+2
                staa    2,x
cs_off1:
                ldd     cf_cn+0
                std     32,x
                ldaa    cf_cn+2
                staa    34,x
cs_off2:
                ldd     cf_cn+3
                std     64,x
                ldaa    cf_cn+5
                staa    66,x
cs_off3:
                ldd     cf_cn+3
                std     96,x
                ldaa    cf_cn+5
                staa    98,x
cs_off4:
                ldd     cf_cn+6
                std     128,x
                ldaa    cf_cn+8
                staa    130,x
cs_off5:
                ldd     cf_cn+6
                std     160,x
                ldaa    cf_cn+8
                staa    162,x
cs_off6:
                ldd     cf_cn+9
                std     192,x
                ldaa    cf_cn+11
                staa    194,x
                ldab    #7*32
                abx
cs_off7:
                ldd     cf_cn+9
                std     0,x
                ldaa    cf_cn+11
                staa    2,x
cs_off8:
                ldd     cf_cn+12
                std     32,x
                ldaa    cf_cn+14
                staa    34,x
cs_off9:
                ldd     cf_cn+12
                std     64,x
                ldaa    cf_cn+14
                staa    66,x
cs_off10:
                ldd     cf_cn+15
                std     96,x
                ldaa    cf_cn+17
                staa    98,x
cs_off11:
                ldd     cf_cn+15
                std     128,x
                ldaa    cf_cn+17
                staa    130,x
cs_off12:
                ldd     cf_cn+18
                std     160,x
                ldaa    cf_cn+20
                staa    162,x
cs_off13:
                ldd     cf_cn+18
                std     192,x
                ldaa    cf_cn+20
                staa    194,x
                rts
cs_off_t:     fdb     cs_off0,cs_off1,cs_off2,cs_off3,cs_off4,cs_off5,cs_off6,cs_off7,cs_off8,cs_off9,cs_off10,cs_off11,cs_off12,cs_off13
cs_on:
cs_on0:
                ldd     cf_cn+21
                std     0,x
                ldaa    cf_cn+23
                staa    2,x
cs_on1:
                ldd     cf_cn+21
                std     32,x
                ldaa    cf_cn+23
                staa    34,x
cs_on2:
                ldd     cf_cn+24
                std     64,x
                ldaa    cf_cn+26
                staa    66,x
cs_on3:
                ldd     cf_cn+24
                std     96,x
                ldaa    cf_cn+26
                staa    98,x
cs_on4:
                ldd     cf_cn+27
                std     128,x
                ldaa    cf_cn+29
                staa    130,x
cs_on5:
                ldd     cf_cn+27
                std     160,x
                ldaa    cf_cn+29
                staa    162,x
cs_on6:
                ldd     cf_cn+30
                std     192,x
                ldaa    cf_cn+32
                staa    194,x
                ldab    #7*32
                abx
cs_on7:
                ldd     cf_cn+30
                std     0,x
                ldaa    cf_cn+32
                staa    2,x
cs_on8:
                ldd     cf_cn+33
                std     32,x
                ldaa    cf_cn+35
                staa    34,x
cs_on9:
                ldd     cf_cn+33
                std     64,x
                ldaa    cf_cn+35
                staa    66,x
cs_on10:
                ldd     cf_cn+36
                std     96,x
                ldaa    cf_cn+38
                staa    98,x
cs_on11:
                ldd     cf_cn+36
                std     128,x
                ldaa    cf_cn+38
                staa    130,x
cs_on12:
                ldd     cf_cn+39
                std     160,x
                ldaa    cf_cn+41
                staa    162,x
cs_on13:
                ldd     cf_cn+39
                std     192,x
                ldaa    cf_cn+41
                staa    194,x
                rts
cs_on_t:     fdb     cs_on0,cs_on1,cs_on2,cs_on3,cs_on4,cs_on5,cs_on6,cs_on7,cs_on8,cs_on9,cs_on10,cs_on11,cs_on12,cs_on13
CAR_W           equ     6
CAR_ROWS        equ     7
CAR_H           equ     14
CAR_SH          equ     63
