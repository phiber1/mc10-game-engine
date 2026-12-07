; road_car.inc: made by tools/carspr.py: the cars' shapes (see the tool)
shp_player:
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
W_PLAYER         equ     6
shp_light:
                fcb     $C3,$FF,$FF,$14,$00,$00,$28,$00,$00
                fcb     $C3,$FF,$FF,$14,$00,$00,$28,$00,$00
                fcb     $00,$FF,$FF,$BE,$00,$00,$AA,$00,$00
                fcb     $C3,$FF,$FF,$14,$00,$00,$28,$00,$00
                fcb     $C3,$FF,$FF,$14,$00,$00,$28,$00,$00
                fcb     $00,$FF,$FF,$96,$00,$00,$AA,$00,$00
                fcb     $C3,$FF,$FF,$14,$00,$00,$28,$00,$00
                fcb     $F0,$FF,$FF,$05,$00,$00,$0A,$00,$00
                fcb     $F0,$FF,$FF,$05,$00,$00,$0A,$00,$00
                fcb     $C0,$3F,$FF,$2F,$80,$00,$2A,$80,$00
                fcb     $F0,$FF,$FF,$05,$00,$00,$0A,$00,$00
                fcb     $F0,$FF,$FF,$05,$00,$00,$0A,$00,$00
                fcb     $C0,$3F,$FF,$25,$80,$00,$2A,$80,$00
                fcb     $F0,$FF,$FF,$05,$00,$00,$0A,$00,$00
                fcb     $FC,$3F,$FF,$01,$40,$00,$02,$80,$00
                fcb     $FC,$3F,$FF,$01,$40,$00,$02,$80,$00
                fcb     $F0,$0F,$FF,$0B,$E0,$00,$0A,$A0,$00
                fcb     $FC,$3F,$FF,$01,$40,$00,$02,$80,$00
                fcb     $FC,$3F,$FF,$01,$40,$00,$02,$80,$00
                fcb     $F0,$0F,$FF,$09,$60,$00,$0A,$A0,$00
                fcb     $FC,$3F,$FF,$01,$40,$00,$02,$80,$00
                fcb     $FF,$0F,$FF,$00,$50,$00,$00,$A0,$00
                fcb     $FF,$0F,$FF,$00,$50,$00,$00,$A0,$00
                fcb     $FC,$03,$FF,$02,$F8,$00,$02,$A8,$00
                fcb     $FF,$0F,$FF,$00,$50,$00,$00,$A0,$00
                fcb     $FF,$0F,$FF,$00,$50,$00,$00,$A0,$00
                fcb     $FC,$03,$FF,$02,$58,$00,$02,$A8,$00
                fcb     $FF,$0F,$FF,$00,$50,$00,$00,$A0,$00
W_LIGHT         equ     4
shp_heavy:
                fcb     $F0,$0F,$FF,$0A,$A0,$00,$0A,$A0,$00
                fcb     $C0,$03,$FF,$2A,$A8,$00,$2A,$A8,$00
                fcb     $00,$00,$FF,$E5,$5B,$00,$AA,$AA,$00
                fcb     $C0,$03,$FF,$2A,$A8,$00,$2A,$A8,$00
                fcb     $C0,$03,$FF,$2A,$A8,$00,$2A,$A8,$00
                fcb     $00,$00,$FF,$E5,$5B,$00,$AA,$AA,$00
                fcb     $C0,$03,$FF,$2A,$A8,$00,$2A,$A8,$00
                fcb     $FC,$03,$FF,$02,$A8,$00,$02,$A8,$00
                fcb     $F0,$00,$FF,$0A,$AA,$00,$0A,$AA,$00
                fcb     $C0,$00,$3F,$39,$56,$C0,$2A,$AA,$80
                fcb     $F0,$00,$FF,$0A,$AA,$00,$0A,$AA,$00
                fcb     $F0,$00,$FF,$0A,$AA,$00,$0A,$AA,$00
                fcb     $C0,$00,$3F,$39,$56,$C0,$2A,$AA,$80
                fcb     $F0,$00,$FF,$0A,$AA,$00,$0A,$AA,$00
                fcb     $FF,$00,$FF,$00,$AA,$00,$00,$AA,$00
                fcb     $FC,$00,$3F,$02,$AA,$80,$02,$AA,$80
                fcb     $F0,$00,$0F,$0E,$55,$B0,$0A,$AA,$A0
                fcb     $FC,$00,$3F,$02,$AA,$80,$02,$AA,$80
                fcb     $FC,$00,$3F,$02,$AA,$80,$02,$AA,$80
                fcb     $F0,$00,$0F,$0E,$55,$B0,$0A,$AA,$A0
                fcb     $FC,$00,$3F,$02,$AA,$80,$02,$AA,$80
                fcb     $FF,$C0,$3F,$00,$2A,$80,$00,$2A,$80
                fcb     $FF,$00,$0F,$00,$AA,$A0,$00,$AA,$A0
                fcb     $FC,$00,$03,$03,$95,$6C,$02,$AA,$A8
                fcb     $FF,$00,$0F,$00,$AA,$A0,$00,$AA,$A0
                fcb     $FF,$00,$0F,$00,$AA,$A0,$00,$AA,$A0
                fcb     $FC,$00,$03,$03,$95,$6C,$02,$AA,$A8
                fcb     $FF,$00,$0F,$00,$AA,$A0,$00,$AA,$A0
W_HEAVY         equ     8
shp_boom1:
                fcb     $F3,$CF,$FF,$04,$10,$00,$08,$20,$00
                fcb     $C0,$03,$FF,$1D,$74,$00,$2A,$A8,$00
                fcb     $F0,$0F,$FF,$0D,$70,$00,$0A,$A0,$00
                fcb     $00,$00,$FF,$5F,$F5,$00,$AA,$AA,$00
                fcb     $F0,$0F,$FF,$0D,$70,$00,$0A,$A0,$00
                fcb     $C0,$03,$FF,$1D,$74,$00,$2A,$A8,$00
                fcb     $F3,$CF,$FF,$04,$10,$00,$08,$20,$00
                fcb     $FC,$F3,$FF,$01,$04,$00,$02,$08,$00
                fcb     $F0,$00,$FF,$07,$5D,$00,$0A,$AA,$00
                fcb     $FC,$03,$FF,$03,$5C,$00,$02,$A8,$00
                fcb     $C0,$00,$3F,$17,$FD,$40,$2A,$AA,$80
                fcb     $FC,$03,$FF,$03,$5C,$00,$02,$A8,$00
                fcb     $F0,$00,$FF,$07,$5D,$00,$0A,$AA,$00
                fcb     $FC,$F3,$FF,$01,$04,$00,$02,$08,$00
                fcb     $FF,$3C,$FF,$00,$41,$00,$00,$82,$00
                fcb     $FC,$00,$3F,$01,$D7,$40,$02,$AA,$80
                fcb     $FF,$00,$FF,$00,$D7,$00,$00,$AA,$00
                fcb     $F0,$00,$0F,$05,$FF,$50,$0A,$AA,$A0
                fcb     $FF,$00,$FF,$00,$D7,$00,$00,$AA,$00
                fcb     $FC,$00,$3F,$01,$D7,$40,$02,$AA,$80
                fcb     $FF,$3C,$FF,$00,$41,$00,$00,$82,$00
                fcb     $FF,$CF,$3F,$00,$10,$40,$00,$20,$80
                fcb     $FF,$00,$0F,$00,$75,$D0,$00,$AA,$A0
                fcb     $FF,$C0,$3F,$00,$35,$C0,$00,$2A,$80
                fcb     $FC,$00,$03,$01,$7F,$D4,$02,$AA,$A8
                fcb     $FF,$C0,$3F,$00,$35,$C0,$00,$2A,$80
                fcb     $FF,$00,$0F,$00,$75,$D0,$00,$AA,$A0
                fcb     $FF,$CF,$3F,$00,$10,$40,$00,$20,$80
W_BOOM1         equ     8
shp_boom2:
                fcb     $3C,$FC,$FF,$43,$01,$00,$82,$02,$00
                fcb     $CC,$33,$FF,$31,$4C,$00,$22,$88,$00
                fcb     $F0,$0F,$FF,$07,$D0,$00,$0A,$A0,$00
                fcb     $03,$C0,$FF,$DC,$37,$00,$A8,$2A,$00
                fcb     $F0,$0F,$FF,$07,$D0,$00,$0A,$A0,$00
                fcb     $CC,$33,$FF,$31,$4C,$00,$22,$88,$00
                fcb     $3C,$FC,$FF,$43,$01,$00,$82,$02,$00
                fcb     $CF,$3F,$3F,$10,$C0,$40,$20,$80,$80
                fcb     $F3,$0C,$FF,$0C,$53,$00,$08,$A2,$00
                fcb     $FC,$03,$FF,$01,$F4,$00,$02,$A8,$00
                fcb     $C0,$F0,$3F,$37,$0D,$C0,$2A,$0A,$80
                fcb     $FC,$03,$FF,$01,$F4,$00,$02,$A8,$00
                fcb     $F3,$0C,$FF,$0C,$53,$00,$08,$A2,$00
                fcb     $CF,$3F,$3F,$10,$C0,$40,$20,$80,$80
                fcb     $F3,$CF,$CF,$04,$30,$10,$08,$20,$20
                fcb     $FC,$C3,$3F,$03,$14,$C0,$02,$28,$80
                fcb     $FF,$00,$FF,$00,$7D,$00,$00,$AA,$00
                fcb     $F0,$3C,$0F,$0D,$C3,$70,$0A,$82,$A0
                fcb     $FF,$00,$FF,$00,$7D,$00,$00,$AA,$00
                fcb     $FC,$C3,$3F,$03,$14,$C0,$02,$28,$80
                fcb     $F3,$CF,$CF,$04,$30,$10,$08,$20,$20
                fcb     $FC,$F3,$F3,$01,$0C,$04,$02,$08,$08
                fcb     $FF,$30,$CF,$00,$C5,$30,$00,$8A,$20
                fcb     $FF,$C0,$3F,$00,$1F,$40,$00,$2A,$80
                fcb     $FC,$0F,$03,$03,$70,$DC,$02,$A0,$A8
                fcb     $FF,$C0,$3F,$00,$1F,$40,$00,$2A,$80
                fcb     $FF,$30,$CF,$00,$C5,$30,$00,$8A,$20
                fcb     $FC,$F3,$F3,$01,$0C,$04,$02,$08,$08
W_BOOM2         equ     8
shp_med:
                fcb     $FC,$3F,$FF,$FF,$03,$C0,$00,$00
                fcb     $F0,$0F,$FF,$FF,$0F,$F0,$00,$00
                fcb     $C0,$03,$FF,$FF,$3F,$FC,$00,$00
                fcb     $00,$00,$FF,$FF,$BD,$7E,$00,$00
                fcb     $C0,$03,$FF,$FF,$3F,$FC,$00,$00
                fcb     $C0,$03,$FF,$FF,$3F,$FC,$00,$00
                fcb     $C0,$03,$FF,$FF,$3F,$FC,$00,$00
                fcb     $00,$00,$FF,$FF,$BD,$7E,$00,$00
                fcb     $C0,$03,$FF,$FF,$3F,$FC,$00,$00
                fcb     $FF,$0F,$FF,$FF,$00,$F0,$00,$00
                fcb     $FC,$03,$FF,$FF,$03,$FC,$00,$00
                fcb     $F0,$00,$FF,$FF,$0F,$FF,$00,$00
                fcb     $C0,$00,$3F,$FF,$2F,$5F,$80,$00
                fcb     $F0,$00,$FF,$FF,$0F,$FF,$00,$00
                fcb     $F0,$00,$FF,$FF,$0F,$FF,$00,$00
                fcb     $F0,$00,$FF,$FF,$0F,$FF,$00,$00
                fcb     $C0,$00,$3F,$FF,$2F,$5F,$80,$00
                fcb     $F0,$00,$FF,$FF,$0F,$FF,$00,$00
                fcb     $FF,$C3,$FF,$FF,$00,$3C,$00,$00
                fcb     $FF,$00,$FF,$FF,$00,$FF,$00,$00
                fcb     $FC,$00,$3F,$FF,$03,$FF,$C0,$00
                fcb     $F0,$00,$0F,$FF,$0B,$D7,$E0,$00
                fcb     $FC,$00,$3F,$FF,$03,$FF,$C0,$00
                fcb     $FC,$00,$3F,$FF,$03,$FF,$C0,$00
                fcb     $FC,$00,$3F,$FF,$03,$FF,$C0,$00
                fcb     $F0,$00,$0F,$FF,$0B,$D7,$E0,$00
                fcb     $FC,$00,$3F,$FF,$03,$FF,$C0,$00
                fcb     $FF,$F0,$FF,$FF,$00,$0F,$00,$00
                fcb     $FF,$C0,$3F,$FF,$00,$3F,$C0,$00
                fcb     $FF,$00,$0F,$FF,$00,$FF,$F0,$00
                fcb     $FC,$00,$03,$FF,$02,$F5,$F8,$00
                fcb     $FF,$00,$0F,$FF,$00,$FF,$F0,$00
                fcb     $FF,$00,$0F,$FF,$00,$FF,$F0,$00
                fcb     $FF,$00,$0F,$FF,$00,$FF,$F0,$00
                fcb     $FC,$00,$03,$FF,$02,$F5,$F8,$00
                fcb     $FF,$00,$0F,$FF,$00,$FF,$F0,$00
W_MED           equ     8
R_MED           equ     9
shp_large:
                fcb     $FF,$0F,$FF,$FF,$00,$F0,$00,$00
                fcb     $FC,$03,$FF,$FF,$03,$FC,$00,$00
                fcb     $F0,$00,$FF,$FF,$0F,$FF,$00,$00
                fcb     $C0,$00,$3F,$FF,$3F,$FF,$C0,$00
                fcb     $00,$00,$0F,$FF,$BD,$57,$E0,$00
                fcb     $00,$00,$0F,$FF,$BD,$57,$E0,$00
                fcb     $C0,$00,$3F,$FF,$3F,$FF,$C0,$00
                fcb     $C0,$00,$3F,$FF,$3F,$FF,$C0,$00
                fcb     $C0,$00,$3F,$FF,$3F,$FF,$C0,$00
                fcb     $00,$00,$0F,$FF,$BF,$5F,$E0,$00
                fcb     $00,$00,$0F,$FF,$BF,$FF,$E0,$00
                fcb     $C0,$00,$3F,$FF,$3F,$FF,$C0,$00
                fcb     $FF,$C3,$FF,$FF,$00,$3C,$00,$00
                fcb     $FF,$00,$FF,$FF,$00,$FF,$00,$00
                fcb     $FC,$00,$3F,$FF,$03,$FF,$C0,$00
                fcb     $F0,$00,$0F,$FF,$0F,$FF,$F0,$00
                fcb     $C0,$00,$03,$FF,$2F,$55,$F8,$00
                fcb     $C0,$00,$03,$FF,$2F,$55,$F8,$00
                fcb     $F0,$00,$0F,$FF,$0F,$FF,$F0,$00
                fcb     $F0,$00,$0F,$FF,$0F,$FF,$F0,$00
                fcb     $F0,$00,$0F,$FF,$0F,$FF,$F0,$00
                fcb     $C0,$00,$03,$FF,$2F,$D7,$F8,$00
                fcb     $C0,$00,$03,$FF,$2F,$FF,$F8,$00
                fcb     $F0,$00,$0F,$FF,$0F,$FF,$F0,$00
                fcb     $FF,$F0,$FF,$FF,$00,$0F,$00,$00
                fcb     $FF,$C0,$3F,$FF,$00,$3F,$C0,$00
                fcb     $FF,$00,$0F,$FF,$00,$FF,$F0,$00
                fcb     $FC,$00,$03,$FF,$03,$FF,$FC,$00
                fcb     $F0,$00,$00,$FF,$0B,$D5,$7E,$00
                fcb     $F0,$00,$00,$FF,$0B,$D5,$7E,$00
                fcb     $FC,$00,$03,$FF,$03,$FF,$FC,$00
                fcb     $FC,$00,$03,$FF,$03,$FF,$FC,$00
                fcb     $FC,$00,$03,$FF,$03,$FF,$FC,$00
                fcb     $F0,$00,$00,$FF,$0B,$F5,$FE,$00
                fcb     $F0,$00,$00,$FF,$0B,$FF,$FE,$00
                fcb     $FC,$00,$03,$FF,$03,$FF,$FC,$00
                fcb     $FF,$FC,$3F,$FF,$00,$03,$C0,$00
                fcb     $FF,$F0,$0F,$FF,$00,$0F,$F0,$00
                fcb     $FF,$C0,$03,$FF,$00,$3F,$FC,$00
                fcb     $FF,$00,$00,$FF,$00,$FF,$FF,$00
                fcb     $FC,$00,$00,$3F,$02,$F5,$5F,$80
                fcb     $FC,$00,$00,$3F,$02,$F5,$5F,$80
                fcb     $FF,$00,$00,$FF,$00,$FF,$FF,$00
                fcb     $FF,$00,$00,$FF,$00,$FF,$FF,$00
                fcb     $FF,$00,$00,$FF,$00,$FF,$FF,$00
                fcb     $FC,$00,$00,$3F,$02,$FD,$7F,$80
                fcb     $FC,$00,$00,$3F,$02,$FF,$FF,$80
                fcb     $FF,$00,$00,$FF,$00,$FF,$FF,$00
W_LARGE           equ     10
R_LARGE           equ     12
cs_off1:
cs_off1_r0:
cs_off1_0:
                pula
                staa    0,x
                staa    32,x
                pula
                pula
cs_off1_r1:
cs_off1_2:
                pula
                staa    64,x
                staa    96,x
                pula
                pula
cs_off1_r2:
cs_off1_4:
                pula
                staa    128,x
                staa    160,x
                pula
                pula
cs_off1_r3:
cs_off1_6:
                pula
                staa    192,x
                staa    224,x
                pula
                pula
cs_off1_r4:
                ldab    #7*32
                abx
cs_off1_8:
                pula
                staa    32,x
                staa    64,x
                pula
                pula
cs_off1_r5:
cs_off1_10:
                pula
                staa    96,x
                staa    128,x
                pula
                pula
cs_off1_r6:
cs_off1_12:
                pula
                staa    160,x
                staa    192,x
                pula
                pula
cs_off1_end:
                lds     cs_sp
                cli
                rts
cs_off1_1:
                pula
                staa    32,x
                pula
                pula
                jmp     cs_off1_r1
cs_off1_3:
                pula
                staa    96,x
                pula
                pula
                jmp     cs_off1_r2
cs_off1_5:
                pula
                staa    160,x
                pula
                pula
                jmp     cs_off1_r3
cs_off1_7:
                pula
                staa    224,x
                pula
                pula
                jmp     cs_off1_r4
cs_off1_9:
                pula
                staa    64,x
                pula
                pula
                jmp     cs_off1_r5
cs_off1_11:
                pula
                staa    128,x
                pula
                pula
                jmp     cs_off1_r6
cs_off1_13:
                pula
                staa    192,x
                pula
                pula
                jmp     cs_off1_end
cs_off1_t:       fdb     cs_off1_0,cs_off1_1,cs_off1_2,cs_off1_3,cs_off1_4,cs_off1_5,cs_off1_6,cs_off1_7,cs_off1_8,cs_off1_9,cs_off1_10,cs_off1_11,cs_off1_12,cs_off1_13
cs_off2:
cs_off2_r0:
cs_off2_0:
                pula
                pulb
                std     0,x
                std     32,x
                pula
cs_off2_r1:
cs_off2_2:
                pula
                pulb
                std     64,x
                std     96,x
                pula
cs_off2_r2:
cs_off2_4:
                pula
                pulb
                std     128,x
                std     160,x
                pula
cs_off2_r3:
cs_off2_6:
                pula
                pulb
                std     192,x
                std     224,x
                pula
cs_off2_r4:
                ldab    #7*32
                abx
cs_off2_8:
                pula
                pulb
                std     32,x
                std     64,x
                pula
cs_off2_r5:
cs_off2_10:
                pula
                pulb
                std     96,x
                std     128,x
                pula
cs_off2_r6:
cs_off2_12:
                pula
                pulb
                std     160,x
                std     192,x
                pula
cs_off2_end:
                lds     cs_sp
                cli
                rts
cs_off2_1:
                pula
                pulb
                std     32,x
                pula
                jmp     cs_off2_r1
cs_off2_3:
                pula
                pulb
                std     96,x
                pula
                jmp     cs_off2_r2
cs_off2_5:
                pula
                pulb
                std     160,x
                pula
                jmp     cs_off2_r3
cs_off2_7:
                pula
                pulb
                std     224,x
                pula
                jmp     cs_off2_r4
cs_off2_9:
                pula
                pulb
                std     64,x
                pula
                jmp     cs_off2_r5
cs_off2_11:
                pula
                pulb
                std     128,x
                pula
                jmp     cs_off2_r6
cs_off2_13:
                pula
                pulb
                std     192,x
                pula
                jmp     cs_off2_end
cs_off2_t:       fdb     cs_off2_0,cs_off2_1,cs_off2_2,cs_off2_3,cs_off2_4,cs_off2_5,cs_off2_6,cs_off2_7,cs_off2_8,cs_off2_9,cs_off2_10,cs_off2_11,cs_off2_12,cs_off2_13
cs_off3:
cs_off3_r0:
cs_off3_0:
                pula
                pulb
                std     0,x
                std     32,x
                pula
                staa    2,x
                staa    34,x
cs_off3_r1:
cs_off3_2:
                pula
                pulb
                std     64,x
                std     96,x
                pula
                staa    66,x
                staa    98,x
cs_off3_r2:
cs_off3_4:
                pula
                pulb
                std     128,x
                std     160,x
                pula
                staa    130,x
                staa    162,x
cs_off3_r3:
cs_off3_6:
                pula
                pulb
                std     192,x
                std     224,x
                pula
                staa    194,x
                staa    226,x
cs_off3_r4:
                ldab    #7*32
                abx
cs_off3_8:
                pula
                pulb
                std     32,x
                std     64,x
                pula
                staa    34,x
                staa    66,x
cs_off3_r5:
cs_off3_10:
                pula
                pulb
                std     96,x
                std     128,x
                pula
                staa    98,x
                staa    130,x
cs_off3_r6:
cs_off3_12:
                pula
                pulb
                std     160,x
                std     192,x
                pula
                staa    162,x
                staa    194,x
cs_off3_end:
                lds     cs_sp
                cli
                rts
cs_off3_1:
                pula
                pulb
                std     32,x
                pula
                staa    34,x
                jmp     cs_off3_r1
cs_off3_3:
                pula
                pulb
                std     96,x
                pula
                staa    98,x
                jmp     cs_off3_r2
cs_off3_5:
                pula
                pulb
                std     160,x
                pula
                staa    162,x
                jmp     cs_off3_r3
cs_off3_7:
                pula
                pulb
                std     224,x
                pula
                staa    226,x
                jmp     cs_off3_r4
cs_off3_9:
                pula
                pulb
                std     64,x
                pula
                staa    66,x
                jmp     cs_off3_r5
cs_off3_11:
                pula
                pulb
                std     128,x
                pula
                staa    130,x
                jmp     cs_off3_r6
cs_off3_13:
                pula
                pulb
                std     192,x
                pula
                staa    194,x
                jmp     cs_off3_end
cs_off3_t:       fdb     cs_off3_0,cs_off3_1,cs_off3_2,cs_off3_3,cs_off3_4,cs_off3_5,cs_off3_6,cs_off3_7,cs_off3_8,cs_off3_9,cs_off3_10,cs_off3_11,cs_off3_12,cs_off3_13
cs_on1:
cs_on1_r0:
cs_on1_0:
                pula
                staa    0,x
                staa    32,x
                pula
                pula
cs_on1_r1:
cs_on1_2:
                pula
                staa    64,x
                staa    96,x
                pula
                pula
cs_on1_r2:
cs_on1_4:
                pula
                staa    128,x
                staa    160,x
                pula
                pula
cs_on1_r3:
cs_on1_6:
                pula
                staa    192,x
                staa    224,x
                pula
                pula
cs_on1_r4:
                ldab    #7*32
                abx
cs_on1_8:
                pula
                staa    32,x
                staa    64,x
                pula
                pula
cs_on1_r5:
cs_on1_10:
                pula
                staa    96,x
                staa    128,x
                pula
                pula
cs_on1_r6:
cs_on1_12:
                pula
                staa    160,x
                staa    192,x
                pula
                pula
cs_on1_end:
                lds     cs_sp
                cli
                rts
cs_on1_1:
                pula
                staa    32,x
                pula
                pula
                jmp     cs_on1_r1
cs_on1_3:
                pula
                staa    96,x
                pula
                pula
                jmp     cs_on1_r2
cs_on1_5:
                pula
                staa    160,x
                pula
                pula
                jmp     cs_on1_r3
cs_on1_7:
                pula
                staa    224,x
                pula
                pula
                jmp     cs_on1_r4
cs_on1_9:
                pula
                staa    64,x
                pula
                pula
                jmp     cs_on1_r5
cs_on1_11:
                pula
                staa    128,x
                pula
                pula
                jmp     cs_on1_r6
cs_on1_13:
                pula
                staa    192,x
                pula
                pula
                jmp     cs_on1_end
cs_on1_t:       fdb     cs_on1_0,cs_on1_1,cs_on1_2,cs_on1_3,cs_on1_4,cs_on1_5,cs_on1_6,cs_on1_7,cs_on1_8,cs_on1_9,cs_on1_10,cs_on1_11,cs_on1_12,cs_on1_13
cs_on2:
cs_on2_r0:
cs_on2_0:
                pula
                pulb
                std     0,x
                std     32,x
                pula
cs_on2_r1:
cs_on2_2:
                pula
                pulb
                std     64,x
                std     96,x
                pula
cs_on2_r2:
cs_on2_4:
                pula
                pulb
                std     128,x
                std     160,x
                pula
cs_on2_r3:
cs_on2_6:
                pula
                pulb
                std     192,x
                std     224,x
                pula
cs_on2_r4:
                ldab    #7*32
                abx
cs_on2_8:
                pula
                pulb
                std     32,x
                std     64,x
                pula
cs_on2_r5:
cs_on2_10:
                pula
                pulb
                std     96,x
                std     128,x
                pula
cs_on2_r6:
cs_on2_12:
                pula
                pulb
                std     160,x
                std     192,x
                pula
cs_on2_end:
                lds     cs_sp
                cli
                rts
cs_on2_1:
                pula
                pulb
                std     32,x
                pula
                jmp     cs_on2_r1
cs_on2_3:
                pula
                pulb
                std     96,x
                pula
                jmp     cs_on2_r2
cs_on2_5:
                pula
                pulb
                std     160,x
                pula
                jmp     cs_on2_r3
cs_on2_7:
                pula
                pulb
                std     224,x
                pula
                jmp     cs_on2_r4
cs_on2_9:
                pula
                pulb
                std     64,x
                pula
                jmp     cs_on2_r5
cs_on2_11:
                pula
                pulb
                std     128,x
                pula
                jmp     cs_on2_r6
cs_on2_13:
                pula
                pulb
                std     192,x
                pula
                jmp     cs_on2_end
cs_on2_t:       fdb     cs_on2_0,cs_on2_1,cs_on2_2,cs_on2_3,cs_on2_4,cs_on2_5,cs_on2_6,cs_on2_7,cs_on2_8,cs_on2_9,cs_on2_10,cs_on2_11,cs_on2_12,cs_on2_13
cs_on3:
cs_on3_r0:
cs_on3_0:
                pula
                pulb
                std     0,x
                std     32,x
                pula
                staa    2,x
                staa    34,x
cs_on3_r1:
cs_on3_2:
                pula
                pulb
                std     64,x
                std     96,x
                pula
                staa    66,x
                staa    98,x
cs_on3_r2:
cs_on3_4:
                pula
                pulb
                std     128,x
                std     160,x
                pula
                staa    130,x
                staa    162,x
cs_on3_r3:
cs_on3_6:
                pula
                pulb
                std     192,x
                std     224,x
                pula
                staa    194,x
                staa    226,x
cs_on3_r4:
                ldab    #7*32
                abx
cs_on3_8:
                pula
                pulb
                std     32,x
                std     64,x
                pula
                staa    34,x
                staa    66,x
cs_on3_r5:
cs_on3_10:
                pula
                pulb
                std     96,x
                std     128,x
                pula
                staa    98,x
                staa    130,x
cs_on3_r6:
cs_on3_12:
                pula
                pulb
                std     160,x
                std     192,x
                pula
                staa    162,x
                staa    194,x
cs_on3_end:
                lds     cs_sp
                cli
                rts
cs_on3_1:
                pula
                pulb
                std     32,x
                pula
                staa    34,x
                jmp     cs_on3_r1
cs_on3_3:
                pula
                pulb
                std     96,x
                pula
                staa    98,x
                jmp     cs_on3_r2
cs_on3_5:
                pula
                pulb
                std     160,x
                pula
                staa    162,x
                jmp     cs_on3_r3
cs_on3_7:
                pula
                pulb
                std     224,x
                pula
                staa    226,x
                jmp     cs_on3_r4
cs_on3_9:
                pula
                pulb
                std     64,x
                pula
                staa    66,x
                jmp     cs_on3_r5
cs_on3_11:
                pula
                pulb
                std     128,x
                pula
                staa    130,x
                jmp     cs_on3_r6
cs_on3_13:
                pula
                pulb
                std     192,x
                pula
                staa    194,x
                jmp     cs_on3_end
cs_on3_t:       fdb     cs_on3_0,cs_on3_1,cs_on3_2,cs_on3_3,cs_on3_4,cs_on3_5,cs_on3_6,cs_on3_7,cs_on3_8,cs_on3_9,cs_on3_10,cs_on3_11,cs_on3_12,cs_on3_13
cs_tt:          fdb     cs_off1_t,cs_off2_t,cs_off3_t,cs_on1_t,cs_on2_t,cs_on3_t
bs_med2off:
bs_med2off_r0:
bs_med2off_0:
                pula
                pulb
                std     0,x
                std     32,x
                pula
                pula
bs_med2off_r1:
bs_med2off_2:
                pula
                pulb
                std     64,x
                std     96,x
                pula
                pula
bs_med2off_r2:
bs_med2off_4:
                pula
                pulb
                std     128,x
                std     160,x
                pula
                pula
bs_med2off_r3:
bs_med2off_6:
                pula
                pulb
                std     192,x
                std     224,x
                pula
                pula
bs_med2off_r4:
                ldab    #6*32
                abx
bs_med2off_8:
                pula
                pulb
                std     64,x
                std     96,x
                pula
                pula
bs_med2off_r5:
bs_med2off_10:
                pula
                pulb
                std     128,x
                std     160,x
                pula
                pula
bs_med2off_r6:
bs_med2off_12:
                pula
                pulb
                std     192,x
                std     224,x
                pula
                pula
bs_med2off_r7:
                ldab    #6*32
                abx
bs_med2off_14:
                pula
                pulb
                std     64,x
                std     96,x
                pula
                pula
bs_med2off_r8:
bs_med2off_16:
                pula
                pulb
                std     128,x
                std     160,x
                pula
                pula
bs_med2off_end:
                lds     cs_sp
                cli
                rts
bs_med2off_1:
                pula
                pulb
                std     32,x
                pula
                pula
                jmp     bs_med2off_r1
bs_med2off_3:
                pula
                pulb
                std     96,x
                pula
                pula
                jmp     bs_med2off_r2
bs_med2off_5:
                pula
                pulb
                std     160,x
                pula
                pula
                jmp     bs_med2off_r3
bs_med2off_7:
                pula
                pulb
                std     224,x
                pula
                pula
                jmp     bs_med2off_r4
bs_med2off_9:
                pula
                pulb
                std     96,x
                pula
                pula
                jmp     bs_med2off_r5
bs_med2off_11:
                pula
                pulb
                std     160,x
                pula
                pula
                jmp     bs_med2off_r6
bs_med2off_13:
                pula
                pulb
                std     224,x
                pula
                pula
                jmp     bs_med2off_r7
bs_med2off_15:
                pula
                pulb
                std     96,x
                pula
                pula
                jmp     bs_med2off_r8
bs_med2off_17:
                pula
                pulb
                std     160,x
                pula
                pula
                jmp     bs_med2off_end
bs_med2off_t:       fdb     bs_med2off_0,bs_med2off_1,bs_med2off_2,bs_med2off_3,bs_med2off_4,bs_med2off_5,bs_med2off_6,bs_med2off_7,bs_med2off_8,bs_med2off_9,bs_med2off_10,bs_med2off_11,bs_med2off_12,bs_med2off_13,bs_med2off_14,bs_med2off_15,bs_med2off_16,bs_med2off_17
bs_med2on:
bs_med2on_r0:
bs_med2on_0:
                pula
                pulb
                std     0,x
                std     32,x
                pula
                pula
bs_med2on_r1:
bs_med2on_2:
                pula
                pulb
                std     64,x
                std     96,x
                pula
                pula
bs_med2on_r2:
bs_med2on_4:
                pula
                pulb
                std     128,x
                std     160,x
                pula
                pula
bs_med2on_r3:
bs_med2on_6:
                pula
                pulb
                std     192,x
                std     224,x
                pula
                pula
bs_med2on_r4:
                ldab    #6*32
                abx
bs_med2on_8:
                pula
                pulb
                std     64,x
                std     96,x
                pula
                pula
bs_med2on_r5:
bs_med2on_10:
                pula
                pulb
                std     128,x
                std     160,x
                pula
                pula
bs_med2on_r6:
bs_med2on_12:
                pula
                pulb
                std     192,x
                std     224,x
                pula
                pula
bs_med2on_r7:
                ldab    #6*32
                abx
bs_med2on_14:
                pula
                pulb
                std     64,x
                std     96,x
                pula
                pula
bs_med2on_r8:
bs_med2on_16:
                pula
                pulb
                std     128,x
                std     160,x
                pula
                pula
bs_med2on_end:
                lds     cs_sp
                cli
                rts
bs_med2on_1:
                pula
                pulb
                std     32,x
                pula
                pula
                jmp     bs_med2on_r1
bs_med2on_3:
                pula
                pulb
                std     96,x
                pula
                pula
                jmp     bs_med2on_r2
bs_med2on_5:
                pula
                pulb
                std     160,x
                pula
                pula
                jmp     bs_med2on_r3
bs_med2on_7:
                pula
                pulb
                std     224,x
                pula
                pula
                jmp     bs_med2on_r4
bs_med2on_9:
                pula
                pulb
                std     96,x
                pula
                pula
                jmp     bs_med2on_r5
bs_med2on_11:
                pula
                pulb
                std     160,x
                pula
                pula
                jmp     bs_med2on_r6
bs_med2on_13:
                pula
                pulb
                std     224,x
                pula
                pula
                jmp     bs_med2on_r7
bs_med2on_15:
                pula
                pulb
                std     96,x
                pula
                pula
                jmp     bs_med2on_r8
bs_med2on_17:
                pula
                pulb
                std     160,x
                pula
                pula
                jmp     bs_med2on_end
bs_med2on_t:       fdb     bs_med2on_0,bs_med2on_1,bs_med2on_2,bs_med2on_3,bs_med2on_4,bs_med2on_5,bs_med2on_6,bs_med2on_7,bs_med2on_8,bs_med2on_9,bs_med2on_10,bs_med2on_11,bs_med2on_12,bs_med2on_13,bs_med2on_14,bs_med2on_15,bs_med2on_16,bs_med2on_17
bs_med3off:
bs_med3off_r0:
bs_med3off_0:
                pula
                pulb
                std     0,x
                std     32,x
                pula
                staa    2,x
                staa    34,x
                pula
bs_med3off_r1:
bs_med3off_2:
                pula
                pulb
                std     64,x
                std     96,x
                pula
                staa    66,x
                staa    98,x
                pula
bs_med3off_r2:
bs_med3off_4:
                pula
                pulb
                std     128,x
                std     160,x
                pula
                staa    130,x
                staa    162,x
                pula
bs_med3off_r3:
bs_med3off_6:
                pula
                pulb
                std     192,x
                std     224,x
                pula
                staa    194,x
                staa    226,x
                pula
bs_med3off_r4:
                ldab    #6*32
                abx
bs_med3off_8:
                pula
                pulb
                std     64,x
                std     96,x
                pula
                staa    66,x
                staa    98,x
                pula
bs_med3off_r5:
bs_med3off_10:
                pula
                pulb
                std     128,x
                std     160,x
                pula
                staa    130,x
                staa    162,x
                pula
bs_med3off_r6:
bs_med3off_12:
                pula
                pulb
                std     192,x
                std     224,x
                pula
                staa    194,x
                staa    226,x
                pula
bs_med3off_r7:
                ldab    #6*32
                abx
bs_med3off_14:
                pula
                pulb
                std     64,x
                std     96,x
                pula
                staa    66,x
                staa    98,x
                pula
bs_med3off_r8:
bs_med3off_16:
                pula
                pulb
                std     128,x
                std     160,x
                pula
                staa    130,x
                staa    162,x
                pula
bs_med3off_end:
                lds     cs_sp
                cli
                rts
bs_med3off_1:
                pula
                pulb
                std     32,x
                pula
                staa    34,x
                pula
                jmp     bs_med3off_r1
bs_med3off_3:
                pula
                pulb
                std     96,x
                pula
                staa    98,x
                pula
                jmp     bs_med3off_r2
bs_med3off_5:
                pula
                pulb
                std     160,x
                pula
                staa    162,x
                pula
                jmp     bs_med3off_r3
bs_med3off_7:
                pula
                pulb
                std     224,x
                pula
                staa    226,x
                pula
                jmp     bs_med3off_r4
bs_med3off_9:
                pula
                pulb
                std     96,x
                pula
                staa    98,x
                pula
                jmp     bs_med3off_r5
bs_med3off_11:
                pula
                pulb
                std     160,x
                pula
                staa    162,x
                pula
                jmp     bs_med3off_r6
bs_med3off_13:
                pula
                pulb
                std     224,x
                pula
                staa    226,x
                pula
                jmp     bs_med3off_r7
bs_med3off_15:
                pula
                pulb
                std     96,x
                pula
                staa    98,x
                pula
                jmp     bs_med3off_r8
bs_med3off_17:
                pula
                pulb
                std     160,x
                pula
                staa    162,x
                pula
                jmp     bs_med3off_end
bs_med3off_t:       fdb     bs_med3off_0,bs_med3off_1,bs_med3off_2,bs_med3off_3,bs_med3off_4,bs_med3off_5,bs_med3off_6,bs_med3off_7,bs_med3off_8,bs_med3off_9,bs_med3off_10,bs_med3off_11,bs_med3off_12,bs_med3off_13,bs_med3off_14,bs_med3off_15,bs_med3off_16,bs_med3off_17
bs_med3on:
bs_med3on_r0:
bs_med3on_0:
                pula
                pulb
                std     0,x
                std     32,x
                pula
                staa    2,x
                staa    34,x
                pula
bs_med3on_r1:
bs_med3on_2:
                pula
                pulb
                std     64,x
                std     96,x
                pula
                staa    66,x
                staa    98,x
                pula
bs_med3on_r2:
bs_med3on_4:
                pula
                pulb
                std     128,x
                std     160,x
                pula
                staa    130,x
                staa    162,x
                pula
bs_med3on_r3:
bs_med3on_6:
                pula
                pulb
                std     192,x
                std     224,x
                pula
                staa    194,x
                staa    226,x
                pula
bs_med3on_r4:
                ldab    #6*32
                abx
bs_med3on_8:
                pula
                pulb
                std     64,x
                std     96,x
                pula
                staa    66,x
                staa    98,x
                pula
bs_med3on_r5:
bs_med3on_10:
                pula
                pulb
                std     128,x
                std     160,x
                pula
                staa    130,x
                staa    162,x
                pula
bs_med3on_r6:
bs_med3on_12:
                pula
                pulb
                std     192,x
                std     224,x
                pula
                staa    194,x
                staa    226,x
                pula
bs_med3on_r7:
                ldab    #6*32
                abx
bs_med3on_14:
                pula
                pulb
                std     64,x
                std     96,x
                pula
                staa    66,x
                staa    98,x
                pula
bs_med3on_r8:
bs_med3on_16:
                pula
                pulb
                std     128,x
                std     160,x
                pula
                staa    130,x
                staa    162,x
                pula
bs_med3on_end:
                lds     cs_sp
                cli
                rts
bs_med3on_1:
                pula
                pulb
                std     32,x
                pula
                staa    34,x
                pula
                jmp     bs_med3on_r1
bs_med3on_3:
                pula
                pulb
                std     96,x
                pula
                staa    98,x
                pula
                jmp     bs_med3on_r2
bs_med3on_5:
                pula
                pulb
                std     160,x
                pula
                staa    162,x
                pula
                jmp     bs_med3on_r3
bs_med3on_7:
                pula
                pulb
                std     224,x
                pula
                staa    226,x
                pula
                jmp     bs_med3on_r4
bs_med3on_9:
                pula
                pulb
                std     96,x
                pula
                staa    98,x
                pula
                jmp     bs_med3on_r5
bs_med3on_11:
                pula
                pulb
                std     160,x
                pula
                staa    162,x
                pula
                jmp     bs_med3on_r6
bs_med3on_13:
                pula
                pulb
                std     224,x
                pula
                staa    226,x
                pula
                jmp     bs_med3on_r7
bs_med3on_15:
                pula
                pulb
                std     96,x
                pula
                staa    98,x
                pula
                jmp     bs_med3on_r8
bs_med3on_17:
                pula
                pulb
                std     160,x
                pula
                staa    162,x
                pula
                jmp     bs_med3on_end
bs_med3on_t:       fdb     bs_med3on_0,bs_med3on_1,bs_med3on_2,bs_med3on_3,bs_med3on_4,bs_med3on_5,bs_med3on_6,bs_med3on_7,bs_med3on_8,bs_med3on_9,bs_med3on_10,bs_med3on_11,bs_med3on_12,bs_med3on_13,bs_med3on_14,bs_med3on_15,bs_med3on_16,bs_med3on_17
bs_med4off:
bs_med4off_r0:
bs_med4off_0:
                pula
                pulb
                std     0,x
                std     32,x
                pula
                pulb
                std     2,x
                std     34,x
bs_med4off_r1:
bs_med4off_2:
                pula
                pulb
                std     64,x
                std     96,x
                pula
                pulb
                std     66,x
                std     98,x
bs_med4off_r2:
bs_med4off_4:
                pula
                pulb
                std     128,x
                std     160,x
                pula
                pulb
                std     130,x
                std     162,x
bs_med4off_r3:
bs_med4off_6:
                pula
                pulb
                std     192,x
                std     224,x
                pula
                pulb
                std     194,x
                std     226,x
bs_med4off_r4:
                ldab    #6*32
                abx
bs_med4off_8:
                pula
                pulb
                std     64,x
                std     96,x
                pula
                pulb
                std     66,x
                std     98,x
bs_med4off_r5:
bs_med4off_10:
                pula
                pulb
                std     128,x
                std     160,x
                pula
                pulb
                std     130,x
                std     162,x
bs_med4off_r6:
bs_med4off_12:
                pula
                pulb
                std     192,x
                std     224,x
                pula
                pulb
                std     194,x
                std     226,x
bs_med4off_r7:
                ldab    #6*32
                abx
bs_med4off_14:
                pula
                pulb
                std     64,x
                std     96,x
                pula
                pulb
                std     66,x
                std     98,x
bs_med4off_r8:
bs_med4off_16:
                pula
                pulb
                std     128,x
                std     160,x
                pula
                pulb
                std     130,x
                std     162,x
bs_med4off_end:
                lds     cs_sp
                cli
                rts
bs_med4off_1:
                pula
                pulb
                std     32,x
                pula
                pulb
                std     34,x
                jmp     bs_med4off_r1
bs_med4off_3:
                pula
                pulb
                std     96,x
                pula
                pulb
                std     98,x
                jmp     bs_med4off_r2
bs_med4off_5:
                pula
                pulb
                std     160,x
                pula
                pulb
                std     162,x
                jmp     bs_med4off_r3
bs_med4off_7:
                pula
                pulb
                std     224,x
                pula
                pulb
                std     226,x
                jmp     bs_med4off_r4
bs_med4off_9:
                pula
                pulb
                std     96,x
                pula
                pulb
                std     98,x
                jmp     bs_med4off_r5
bs_med4off_11:
                pula
                pulb
                std     160,x
                pula
                pulb
                std     162,x
                jmp     bs_med4off_r6
bs_med4off_13:
                pula
                pulb
                std     224,x
                pula
                pulb
                std     226,x
                jmp     bs_med4off_r7
bs_med4off_15:
                pula
                pulb
                std     96,x
                pula
                pulb
                std     98,x
                jmp     bs_med4off_r8
bs_med4off_17:
                pula
                pulb
                std     160,x
                pula
                pulb
                std     162,x
                jmp     bs_med4off_end
bs_med4off_t:       fdb     bs_med4off_0,bs_med4off_1,bs_med4off_2,bs_med4off_3,bs_med4off_4,bs_med4off_5,bs_med4off_6,bs_med4off_7,bs_med4off_8,bs_med4off_9,bs_med4off_10,bs_med4off_11,bs_med4off_12,bs_med4off_13,bs_med4off_14,bs_med4off_15,bs_med4off_16,bs_med4off_17
bs_med4on:
bs_med4on_r0:
bs_med4on_0:
                pula
                pulb
                std     0,x
                std     32,x
                pula
                pulb
                std     2,x
                std     34,x
bs_med4on_r1:
bs_med4on_2:
                pula
                pulb
                std     64,x
                std     96,x
                pula
                pulb
                std     66,x
                std     98,x
bs_med4on_r2:
bs_med4on_4:
                pula
                pulb
                std     128,x
                std     160,x
                pula
                pulb
                std     130,x
                std     162,x
bs_med4on_r3:
bs_med4on_6:
                pula
                pulb
                std     192,x
                std     224,x
                pula
                pulb
                std     194,x
                std     226,x
bs_med4on_r4:
                ldab    #6*32
                abx
bs_med4on_8:
                pula
                pulb
                std     64,x
                std     96,x
                pula
                pulb
                std     66,x
                std     98,x
bs_med4on_r5:
bs_med4on_10:
                pula
                pulb
                std     128,x
                std     160,x
                pula
                pulb
                std     130,x
                std     162,x
bs_med4on_r6:
bs_med4on_12:
                pula
                pulb
                std     192,x
                std     224,x
                pula
                pulb
                std     194,x
                std     226,x
bs_med4on_r7:
                ldab    #6*32
                abx
bs_med4on_14:
                pula
                pulb
                std     64,x
                std     96,x
                pula
                pulb
                std     66,x
                std     98,x
bs_med4on_r8:
bs_med4on_16:
                pula
                pulb
                std     128,x
                std     160,x
                pula
                pulb
                std     130,x
                std     162,x
bs_med4on_end:
                lds     cs_sp
                cli
                rts
bs_med4on_1:
                pula
                pulb
                std     32,x
                pula
                pulb
                std     34,x
                jmp     bs_med4on_r1
bs_med4on_3:
                pula
                pulb
                std     96,x
                pula
                pulb
                std     98,x
                jmp     bs_med4on_r2
bs_med4on_5:
                pula
                pulb
                std     160,x
                pula
                pulb
                std     162,x
                jmp     bs_med4on_r3
bs_med4on_7:
                pula
                pulb
                std     224,x
                pula
                pulb
                std     226,x
                jmp     bs_med4on_r4
bs_med4on_9:
                pula
                pulb
                std     96,x
                pula
                pulb
                std     98,x
                jmp     bs_med4on_r5
bs_med4on_11:
                pula
                pulb
                std     160,x
                pula
                pulb
                std     162,x
                jmp     bs_med4on_r6
bs_med4on_13:
                pula
                pulb
                std     224,x
                pula
                pulb
                std     226,x
                jmp     bs_med4on_r7
bs_med4on_15:
                pula
                pulb
                std     96,x
                pula
                pulb
                std     98,x
                jmp     bs_med4on_r8
bs_med4on_17:
                pula
                pulb
                std     160,x
                pula
                pulb
                std     162,x
                jmp     bs_med4on_end
bs_med4on_t:       fdb     bs_med4on_0,bs_med4on_1,bs_med4on_2,bs_med4on_3,bs_med4on_4,bs_med4on_5,bs_med4on_6,bs_med4on_7,bs_med4on_8,bs_med4on_9,bs_med4on_10,bs_med4on_11,bs_med4on_12,bs_med4on_13,bs_med4on_14,bs_med4on_15,bs_med4on_16,bs_med4on_17
bs_large2off:
bs_large2off_r0:
bs_large2off_0:
                pula
                pulb
                std     0,x
                std     32,x
                pula
                pula
bs_large2off_r1:
bs_large2off_2:
                pula
                pulb
                std     64,x
                std     96,x
                pula
                pula
bs_large2off_r2:
bs_large2off_4:
                pula
                pulb
                std     128,x
                std     160,x
                pula
                pula
bs_large2off_r3:
bs_large2off_6:
                pula
                pulb
                std     192,x
                std     224,x
                pula
                pula
bs_large2off_r4:
                ldab    #6*32
                abx
bs_large2off_8:
                pula
                pulb
                std     64,x
                std     96,x
                pula
                pula
bs_large2off_r5:
bs_large2off_10:
                pula
                pulb
                std     128,x
                std     160,x
                pula
                pula
bs_large2off_r6:
bs_large2off_12:
                pula
                pulb
                std     192,x
                std     224,x
                pula
                pula
bs_large2off_r7:
                ldab    #6*32
                abx
bs_large2off_14:
                pula
                pulb
                std     64,x
                std     96,x
                pula
                pula
bs_large2off_r8:
bs_large2off_16:
                pula
                pulb
                std     128,x
                std     160,x
                pula
                pula
bs_large2off_r9:
bs_large2off_18:
                pula
                pulb
                std     192,x
                std     224,x
                pula
                pula
bs_large2off_r10:
                ldab    #6*32
                abx
bs_large2off_20:
                pula
                pulb
                std     64,x
                std     96,x
                pula
                pula
bs_large2off_r11:
bs_large2off_22:
                pula
                pulb
                std     128,x
                std     160,x
                pula
                pula
bs_large2off_end:
                lds     cs_sp
                cli
                rts
bs_large2off_1:
                pula
                pulb
                std     32,x
                pula
                pula
                jmp     bs_large2off_r1
bs_large2off_3:
                pula
                pulb
                std     96,x
                pula
                pula
                jmp     bs_large2off_r2
bs_large2off_5:
                pula
                pulb
                std     160,x
                pula
                pula
                jmp     bs_large2off_r3
bs_large2off_7:
                pula
                pulb
                std     224,x
                pula
                pula
                jmp     bs_large2off_r4
bs_large2off_9:
                pula
                pulb
                std     96,x
                pula
                pula
                jmp     bs_large2off_r5
bs_large2off_11:
                pula
                pulb
                std     160,x
                pula
                pula
                jmp     bs_large2off_r6
bs_large2off_13:
                pula
                pulb
                std     224,x
                pula
                pula
                jmp     bs_large2off_r7
bs_large2off_15:
                pula
                pulb
                std     96,x
                pula
                pula
                jmp     bs_large2off_r8
bs_large2off_17:
                pula
                pulb
                std     160,x
                pula
                pula
                jmp     bs_large2off_r9
bs_large2off_19:
                pula
                pulb
                std     224,x
                pula
                pula
                jmp     bs_large2off_r10
bs_large2off_21:
                pula
                pulb
                std     96,x
                pula
                pula
                jmp     bs_large2off_r11
bs_large2off_23:
                pula
                pulb
                std     160,x
                pula
                pula
                jmp     bs_large2off_end
bs_large2off_t:       fdb     bs_large2off_0,bs_large2off_1,bs_large2off_2,bs_large2off_3,bs_large2off_4,bs_large2off_5,bs_large2off_6,bs_large2off_7,bs_large2off_8,bs_large2off_9,bs_large2off_10,bs_large2off_11,bs_large2off_12,bs_large2off_13,bs_large2off_14,bs_large2off_15,bs_large2off_16,bs_large2off_17,bs_large2off_18,bs_large2off_19,bs_large2off_20,bs_large2off_21,bs_large2off_22,bs_large2off_23
bs_large2on:
bs_large2on_r0:
bs_large2on_0:
                pula
                pulb
                std     0,x
                std     32,x
                pula
                pula
bs_large2on_r1:
bs_large2on_2:
                pula
                pulb
                std     64,x
                std     96,x
                pula
                pula
bs_large2on_r2:
bs_large2on_4:
                pula
                pulb
                std     128,x
                std     160,x
                pula
                pula
bs_large2on_r3:
bs_large2on_6:
                pula
                pulb
                std     192,x
                std     224,x
                pula
                pula
bs_large2on_r4:
                ldab    #6*32
                abx
bs_large2on_8:
                pula
                pulb
                std     64,x
                std     96,x
                pula
                pula
bs_large2on_r5:
bs_large2on_10:
                pula
                pulb
                std     128,x
                std     160,x
                pula
                pula
bs_large2on_r6:
bs_large2on_12:
                pula
                pulb
                std     192,x
                std     224,x
                pula
                pula
bs_large2on_r7:
                ldab    #6*32
                abx
bs_large2on_14:
                pula
                pulb
                std     64,x
                std     96,x
                pula
                pula
bs_large2on_r8:
bs_large2on_16:
                pula
                pulb
                std     128,x
                std     160,x
                pula
                pula
bs_large2on_r9:
bs_large2on_18:
                pula
                pulb
                std     192,x
                std     224,x
                pula
                pula
bs_large2on_r10:
                ldab    #6*32
                abx
bs_large2on_20:
                pula
                pulb
                std     64,x
                std     96,x
                pula
                pula
bs_large2on_r11:
bs_large2on_22:
                pula
                pulb
                std     128,x
                std     160,x
                pula
                pula
bs_large2on_end:
                lds     cs_sp
                cli
                rts
bs_large2on_1:
                pula
                pulb
                std     32,x
                pula
                pula
                jmp     bs_large2on_r1
bs_large2on_3:
                pula
                pulb
                std     96,x
                pula
                pula
                jmp     bs_large2on_r2
bs_large2on_5:
                pula
                pulb
                std     160,x
                pula
                pula
                jmp     bs_large2on_r3
bs_large2on_7:
                pula
                pulb
                std     224,x
                pula
                pula
                jmp     bs_large2on_r4
bs_large2on_9:
                pula
                pulb
                std     96,x
                pula
                pula
                jmp     bs_large2on_r5
bs_large2on_11:
                pula
                pulb
                std     160,x
                pula
                pula
                jmp     bs_large2on_r6
bs_large2on_13:
                pula
                pulb
                std     224,x
                pula
                pula
                jmp     bs_large2on_r7
bs_large2on_15:
                pula
                pulb
                std     96,x
                pula
                pula
                jmp     bs_large2on_r8
bs_large2on_17:
                pula
                pulb
                std     160,x
                pula
                pula
                jmp     bs_large2on_r9
bs_large2on_19:
                pula
                pulb
                std     224,x
                pula
                pula
                jmp     bs_large2on_r10
bs_large2on_21:
                pula
                pulb
                std     96,x
                pula
                pula
                jmp     bs_large2on_r11
bs_large2on_23:
                pula
                pulb
                std     160,x
                pula
                pula
                jmp     bs_large2on_end
bs_large2on_t:       fdb     bs_large2on_0,bs_large2on_1,bs_large2on_2,bs_large2on_3,bs_large2on_4,bs_large2on_5,bs_large2on_6,bs_large2on_7,bs_large2on_8,bs_large2on_9,bs_large2on_10,bs_large2on_11,bs_large2on_12,bs_large2on_13,bs_large2on_14,bs_large2on_15,bs_large2on_16,bs_large2on_17,bs_large2on_18,bs_large2on_19,bs_large2on_20,bs_large2on_21,bs_large2on_22,bs_large2on_23
bs_large3off:
bs_large3off_r0:
bs_large3off_0:
                pula
                pulb
                std     0,x
                std     32,x
                pula
                staa    2,x
                staa    34,x
                pula
bs_large3off_r1:
bs_large3off_2:
                pula
                pulb
                std     64,x
                std     96,x
                pula
                staa    66,x
                staa    98,x
                pula
bs_large3off_r2:
bs_large3off_4:
                pula
                pulb
                std     128,x
                std     160,x
                pula
                staa    130,x
                staa    162,x
                pula
bs_large3off_r3:
bs_large3off_6:
                pula
                pulb
                std     192,x
                std     224,x
                pula
                staa    194,x
                staa    226,x
                pula
bs_large3off_r4:
                ldab    #6*32
                abx
bs_large3off_8:
                pula
                pulb
                std     64,x
                std     96,x
                pula
                staa    66,x
                staa    98,x
                pula
bs_large3off_r5:
bs_large3off_10:
                pula
                pulb
                std     128,x
                std     160,x
                pula
                staa    130,x
                staa    162,x
                pula
bs_large3off_r6:
bs_large3off_12:
                pula
                pulb
                std     192,x
                std     224,x
                pula
                staa    194,x
                staa    226,x
                pula
bs_large3off_r7:
                ldab    #6*32
                abx
bs_large3off_14:
                pula
                pulb
                std     64,x
                std     96,x
                pula
                staa    66,x
                staa    98,x
                pula
bs_large3off_r8:
bs_large3off_16:
                pula
                pulb
                std     128,x
                std     160,x
                pula
                staa    130,x
                staa    162,x
                pula
bs_large3off_r9:
bs_large3off_18:
                pula
                pulb
                std     192,x
                std     224,x
                pula
                staa    194,x
                staa    226,x
                pula
bs_large3off_r10:
                ldab    #6*32
                abx
bs_large3off_20:
                pula
                pulb
                std     64,x
                std     96,x
                pula
                staa    66,x
                staa    98,x
                pula
bs_large3off_r11:
bs_large3off_22:
                pula
                pulb
                std     128,x
                std     160,x
                pula
                staa    130,x
                staa    162,x
                pula
bs_large3off_end:
                lds     cs_sp
                cli
                rts
bs_large3off_1:
                pula
                pulb
                std     32,x
                pula
                staa    34,x
                pula
                jmp     bs_large3off_r1
bs_large3off_3:
                pula
                pulb
                std     96,x
                pula
                staa    98,x
                pula
                jmp     bs_large3off_r2
bs_large3off_5:
                pula
                pulb
                std     160,x
                pula
                staa    162,x
                pula
                jmp     bs_large3off_r3
bs_large3off_7:
                pula
                pulb
                std     224,x
                pula
                staa    226,x
                pula
                jmp     bs_large3off_r4
bs_large3off_9:
                pula
                pulb
                std     96,x
                pula
                staa    98,x
                pula
                jmp     bs_large3off_r5
bs_large3off_11:
                pula
                pulb
                std     160,x
                pula
                staa    162,x
                pula
                jmp     bs_large3off_r6
bs_large3off_13:
                pula
                pulb
                std     224,x
                pula
                staa    226,x
                pula
                jmp     bs_large3off_r7
bs_large3off_15:
                pula
                pulb
                std     96,x
                pula
                staa    98,x
                pula
                jmp     bs_large3off_r8
bs_large3off_17:
                pula
                pulb
                std     160,x
                pula
                staa    162,x
                pula
                jmp     bs_large3off_r9
bs_large3off_19:
                pula
                pulb
                std     224,x
                pula
                staa    226,x
                pula
                jmp     bs_large3off_r10
bs_large3off_21:
                pula
                pulb
                std     96,x
                pula
                staa    98,x
                pula
                jmp     bs_large3off_r11
bs_large3off_23:
                pula
                pulb
                std     160,x
                pula
                staa    162,x
                pula
                jmp     bs_large3off_end
bs_large3off_t:       fdb     bs_large3off_0,bs_large3off_1,bs_large3off_2,bs_large3off_3,bs_large3off_4,bs_large3off_5,bs_large3off_6,bs_large3off_7,bs_large3off_8,bs_large3off_9,bs_large3off_10,bs_large3off_11,bs_large3off_12,bs_large3off_13,bs_large3off_14,bs_large3off_15,bs_large3off_16,bs_large3off_17,bs_large3off_18,bs_large3off_19,bs_large3off_20,bs_large3off_21,bs_large3off_22,bs_large3off_23
bs_large3on:
bs_large3on_r0:
bs_large3on_0:
                pula
                pulb
                std     0,x
                std     32,x
                pula
                staa    2,x
                staa    34,x
                pula
bs_large3on_r1:
bs_large3on_2:
                pula
                pulb
                std     64,x
                std     96,x
                pula
                staa    66,x
                staa    98,x
                pula
bs_large3on_r2:
bs_large3on_4:
                pula
                pulb
                std     128,x
                std     160,x
                pula
                staa    130,x
                staa    162,x
                pula
bs_large3on_r3:
bs_large3on_6:
                pula
                pulb
                std     192,x
                std     224,x
                pula
                staa    194,x
                staa    226,x
                pula
bs_large3on_r4:
                ldab    #6*32
                abx
bs_large3on_8:
                pula
                pulb
                std     64,x
                std     96,x
                pula
                staa    66,x
                staa    98,x
                pula
bs_large3on_r5:
bs_large3on_10:
                pula
                pulb
                std     128,x
                std     160,x
                pula
                staa    130,x
                staa    162,x
                pula
bs_large3on_r6:
bs_large3on_12:
                pula
                pulb
                std     192,x
                std     224,x
                pula
                staa    194,x
                staa    226,x
                pula
bs_large3on_r7:
                ldab    #6*32
                abx
bs_large3on_14:
                pula
                pulb
                std     64,x
                std     96,x
                pula
                staa    66,x
                staa    98,x
                pula
bs_large3on_r8:
bs_large3on_16:
                pula
                pulb
                std     128,x
                std     160,x
                pula
                staa    130,x
                staa    162,x
                pula
bs_large3on_r9:
bs_large3on_18:
                pula
                pulb
                std     192,x
                std     224,x
                pula
                staa    194,x
                staa    226,x
                pula
bs_large3on_r10:
                ldab    #6*32
                abx
bs_large3on_20:
                pula
                pulb
                std     64,x
                std     96,x
                pula
                staa    66,x
                staa    98,x
                pula
bs_large3on_r11:
bs_large3on_22:
                pula
                pulb
                std     128,x
                std     160,x
                pula
                staa    130,x
                staa    162,x
                pula
bs_large3on_end:
                lds     cs_sp
                cli
                rts
bs_large3on_1:
                pula
                pulb
                std     32,x
                pula
                staa    34,x
                pula
                jmp     bs_large3on_r1
bs_large3on_3:
                pula
                pulb
                std     96,x
                pula
                staa    98,x
                pula
                jmp     bs_large3on_r2
bs_large3on_5:
                pula
                pulb
                std     160,x
                pula
                staa    162,x
                pula
                jmp     bs_large3on_r3
bs_large3on_7:
                pula
                pulb
                std     224,x
                pula
                staa    226,x
                pula
                jmp     bs_large3on_r4
bs_large3on_9:
                pula
                pulb
                std     96,x
                pula
                staa    98,x
                pula
                jmp     bs_large3on_r5
bs_large3on_11:
                pula
                pulb
                std     160,x
                pula
                staa    162,x
                pula
                jmp     bs_large3on_r6
bs_large3on_13:
                pula
                pulb
                std     224,x
                pula
                staa    226,x
                pula
                jmp     bs_large3on_r7
bs_large3on_15:
                pula
                pulb
                std     96,x
                pula
                staa    98,x
                pula
                jmp     bs_large3on_r8
bs_large3on_17:
                pula
                pulb
                std     160,x
                pula
                staa    162,x
                pula
                jmp     bs_large3on_r9
bs_large3on_19:
                pula
                pulb
                std     224,x
                pula
                staa    226,x
                pula
                jmp     bs_large3on_r10
bs_large3on_21:
                pula
                pulb
                std     96,x
                pula
                staa    98,x
                pula
                jmp     bs_large3on_r11
bs_large3on_23:
                pula
                pulb
                std     160,x
                pula
                staa    162,x
                pula
                jmp     bs_large3on_end
bs_large3on_t:       fdb     bs_large3on_0,bs_large3on_1,bs_large3on_2,bs_large3on_3,bs_large3on_4,bs_large3on_5,bs_large3on_6,bs_large3on_7,bs_large3on_8,bs_large3on_9,bs_large3on_10,bs_large3on_11,bs_large3on_12,bs_large3on_13,bs_large3on_14,bs_large3on_15,bs_large3on_16,bs_large3on_17,bs_large3on_18,bs_large3on_19,bs_large3on_20,bs_large3on_21,bs_large3on_22,bs_large3on_23
bs_large4off:
bs_large4off_r0:
bs_large4off_0:
                pula
                pulb
                std     0,x
                std     32,x
                pula
                pulb
                std     2,x
                std     34,x
bs_large4off_r1:
bs_large4off_2:
                pula
                pulb
                std     64,x
                std     96,x
                pula
                pulb
                std     66,x
                std     98,x
bs_large4off_r2:
bs_large4off_4:
                pula
                pulb
                std     128,x
                std     160,x
                pula
                pulb
                std     130,x
                std     162,x
bs_large4off_r3:
bs_large4off_6:
                pula
                pulb
                std     192,x
                std     224,x
                pula
                pulb
                std     194,x
                std     226,x
bs_large4off_r4:
                ldab    #6*32
                abx
bs_large4off_8:
                pula
                pulb
                std     64,x
                std     96,x
                pula
                pulb
                std     66,x
                std     98,x
bs_large4off_r5:
bs_large4off_10:
                pula
                pulb
                std     128,x
                std     160,x
                pula
                pulb
                std     130,x
                std     162,x
bs_large4off_r6:
bs_large4off_12:
                pula
                pulb
                std     192,x
                std     224,x
                pula
                pulb
                std     194,x
                std     226,x
bs_large4off_r7:
                ldab    #6*32
                abx
bs_large4off_14:
                pula
                pulb
                std     64,x
                std     96,x
                pula
                pulb
                std     66,x
                std     98,x
bs_large4off_r8:
bs_large4off_16:
                pula
                pulb
                std     128,x
                std     160,x
                pula
                pulb
                std     130,x
                std     162,x
bs_large4off_r9:
bs_large4off_18:
                pula
                pulb
                std     192,x
                std     224,x
                pula
                pulb
                std     194,x
                std     226,x
bs_large4off_r10:
                ldab    #6*32
                abx
bs_large4off_20:
                pula
                pulb
                std     64,x
                std     96,x
                pula
                pulb
                std     66,x
                std     98,x
bs_large4off_r11:
bs_large4off_22:
                pula
                pulb
                std     128,x
                std     160,x
                pula
                pulb
                std     130,x
                std     162,x
bs_large4off_end:
                lds     cs_sp
                cli
                rts
bs_large4off_1:
                pula
                pulb
                std     32,x
                pula
                pulb
                std     34,x
                jmp     bs_large4off_r1
bs_large4off_3:
                pula
                pulb
                std     96,x
                pula
                pulb
                std     98,x
                jmp     bs_large4off_r2
bs_large4off_5:
                pula
                pulb
                std     160,x
                pula
                pulb
                std     162,x
                jmp     bs_large4off_r3
bs_large4off_7:
                pula
                pulb
                std     224,x
                pula
                pulb
                std     226,x
                jmp     bs_large4off_r4
bs_large4off_9:
                pula
                pulb
                std     96,x
                pula
                pulb
                std     98,x
                jmp     bs_large4off_r5
bs_large4off_11:
                pula
                pulb
                std     160,x
                pula
                pulb
                std     162,x
                jmp     bs_large4off_r6
bs_large4off_13:
                pula
                pulb
                std     224,x
                pula
                pulb
                std     226,x
                jmp     bs_large4off_r7
bs_large4off_15:
                pula
                pulb
                std     96,x
                pula
                pulb
                std     98,x
                jmp     bs_large4off_r8
bs_large4off_17:
                pula
                pulb
                std     160,x
                pula
                pulb
                std     162,x
                jmp     bs_large4off_r9
bs_large4off_19:
                pula
                pulb
                std     224,x
                pula
                pulb
                std     226,x
                jmp     bs_large4off_r10
bs_large4off_21:
                pula
                pulb
                std     96,x
                pula
                pulb
                std     98,x
                jmp     bs_large4off_r11
bs_large4off_23:
                pula
                pulb
                std     160,x
                pula
                pulb
                std     162,x
                jmp     bs_large4off_end
bs_large4off_t:       fdb     bs_large4off_0,bs_large4off_1,bs_large4off_2,bs_large4off_3,bs_large4off_4,bs_large4off_5,bs_large4off_6,bs_large4off_7,bs_large4off_8,bs_large4off_9,bs_large4off_10,bs_large4off_11,bs_large4off_12,bs_large4off_13,bs_large4off_14,bs_large4off_15,bs_large4off_16,bs_large4off_17,bs_large4off_18,bs_large4off_19,bs_large4off_20,bs_large4off_21,bs_large4off_22,bs_large4off_23
bs_large4on:
bs_large4on_r0:
bs_large4on_0:
                pula
                pulb
                std     0,x
                std     32,x
                pula
                pulb
                std     2,x
                std     34,x
bs_large4on_r1:
bs_large4on_2:
                pula
                pulb
                std     64,x
                std     96,x
                pula
                pulb
                std     66,x
                std     98,x
bs_large4on_r2:
bs_large4on_4:
                pula
                pulb
                std     128,x
                std     160,x
                pula
                pulb
                std     130,x
                std     162,x
bs_large4on_r3:
bs_large4on_6:
                pula
                pulb
                std     192,x
                std     224,x
                pula
                pulb
                std     194,x
                std     226,x
bs_large4on_r4:
                ldab    #6*32
                abx
bs_large4on_8:
                pula
                pulb
                std     64,x
                std     96,x
                pula
                pulb
                std     66,x
                std     98,x
bs_large4on_r5:
bs_large4on_10:
                pula
                pulb
                std     128,x
                std     160,x
                pula
                pulb
                std     130,x
                std     162,x
bs_large4on_r6:
bs_large4on_12:
                pula
                pulb
                std     192,x
                std     224,x
                pula
                pulb
                std     194,x
                std     226,x
bs_large4on_r7:
                ldab    #6*32
                abx
bs_large4on_14:
                pula
                pulb
                std     64,x
                std     96,x
                pula
                pulb
                std     66,x
                std     98,x
bs_large4on_r8:
bs_large4on_16:
                pula
                pulb
                std     128,x
                std     160,x
                pula
                pulb
                std     130,x
                std     162,x
bs_large4on_r9:
bs_large4on_18:
                pula
                pulb
                std     192,x
                std     224,x
                pula
                pulb
                std     194,x
                std     226,x
bs_large4on_r10:
                ldab    #6*32
                abx
bs_large4on_20:
                pula
                pulb
                std     64,x
                std     96,x
                pula
                pulb
                std     66,x
                std     98,x
bs_large4on_r11:
bs_large4on_22:
                pula
                pulb
                std     128,x
                std     160,x
                pula
                pulb
                std     130,x
                std     162,x
bs_large4on_end:
                lds     cs_sp
                cli
                rts
bs_large4on_1:
                pula
                pulb
                std     32,x
                pula
                pulb
                std     34,x
                jmp     bs_large4on_r1
bs_large4on_3:
                pula
                pulb
                std     96,x
                pula
                pulb
                std     98,x
                jmp     bs_large4on_r2
bs_large4on_5:
                pula
                pulb
                std     160,x
                pula
                pulb
                std     162,x
                jmp     bs_large4on_r3
bs_large4on_7:
                pula
                pulb
                std     224,x
                pula
                pulb
                std     226,x
                jmp     bs_large4on_r4
bs_large4on_9:
                pula
                pulb
                std     96,x
                pula
                pulb
                std     98,x
                jmp     bs_large4on_r5
bs_large4on_11:
                pula
                pulb
                std     160,x
                pula
                pulb
                std     162,x
                jmp     bs_large4on_r6
bs_large4on_13:
                pula
                pulb
                std     224,x
                pula
                pulb
                std     226,x
                jmp     bs_large4on_r7
bs_large4on_15:
                pula
                pulb
                std     96,x
                pula
                pulb
                std     98,x
                jmp     bs_large4on_r8
bs_large4on_17:
                pula
                pulb
                std     160,x
                pula
                pulb
                std     162,x
                jmp     bs_large4on_r9
bs_large4on_19:
                pula
                pulb
                std     224,x
                pula
                pulb
                std     226,x
                jmp     bs_large4on_r10
bs_large4on_21:
                pula
                pulb
                std     96,x
                pula
                pulb
                std     98,x
                jmp     bs_large4on_r11
bs_large4on_23:
                pula
                pulb
                std     160,x
                pula
                pulb
                std     162,x
                jmp     bs_large4on_end
bs_large4on_t:       fdb     bs_large4on_0,bs_large4on_1,bs_large4on_2,bs_large4on_3,bs_large4on_4,bs_large4on_5,bs_large4on_6,bs_large4on_7,bs_large4on_8,bs_large4on_9,bs_large4on_10,bs_large4on_11,bs_large4on_12,bs_large4on_13,bs_large4on_14,bs_large4on_15,bs_large4on_16,bs_large4on_17,bs_large4on_18,bs_large4on_19,bs_large4on_20,bs_large4on_21,bs_large4on_22,bs_large4on_23
bs_tt:          fdb     bs_med2off_t,bs_med2on_t,bs_med3off_t,bs_med3on_t,bs_med4off_t,bs_med4on_t,bs_large2off_t,bs_large2on_t,bs_large3off_t,bs_large3on_t,bs_large4off_t,bs_large4on_t
CAR_ROWS        equ     7
CAR_H           equ     14
CAR_SH          equ     63
