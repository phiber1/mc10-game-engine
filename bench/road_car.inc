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
shp_dropper:
                fcb     $F0,$03,$FF,$0F,$FC,$00,$0A,$A8,$00
                fcb     $C0,$00,$FF,$3F,$FF,$00,$2A,$AA,$00
                fcb     $00,$00,$3F,$B5,$57,$80,$AA,$AA,$80
                fcb     $C0,$00,$FF,$3F,$FF,$00,$2A,$AA,$00
                fcb     $00,$00,$3F,$BF,$FF,$80,$AA,$AA,$80
                fcb     $C0,$00,$FF,$3D,$5F,$00,$2A,$AA,$00
                fcb     $C0,$00,$FF,$3F,$FF,$00,$2A,$AA,$00
                fcb     $FC,$00,$FF,$03,$FF,$00,$02,$AA,$00
                fcb     $F0,$00,$3F,$0F,$FF,$C0,$0A,$AA,$80
                fcb     $C0,$00,$0F,$2D,$55,$E0,$2A,$AA,$A0
                fcb     $F0,$00,$3F,$0F,$FF,$C0,$0A,$AA,$80
                fcb     $C0,$00,$0F,$2F,$FF,$E0,$2A,$AA,$A0
                fcb     $F0,$00,$3F,$0F,$57,$C0,$0A,$AA,$80
                fcb     $F0,$00,$3F,$0F,$FF,$C0,$0A,$AA,$80
                fcb     $FF,$00,$3F,$00,$FF,$C0,$00,$AA,$80
                fcb     $FC,$00,$0F,$03,$FF,$F0,$02,$AA,$A0
                fcb     $F0,$00,$03,$0B,$55,$78,$0A,$AA,$A8
                fcb     $FC,$00,$0F,$03,$FF,$F0,$02,$AA,$A0
                fcb     $F0,$00,$03,$0B,$FF,$F8,$0A,$AA,$A8
                fcb     $FC,$00,$0F,$03,$D5,$F0,$02,$AA,$A0
                fcb     $FC,$00,$0F,$03,$FF,$F0,$02,$AA,$A0
                fcb     $FF,$C0,$0F,$00,$3F,$F0,$00,$2A,$A0
                fcb     $FF,$00,$03,$00,$FF,$FC,$00,$AA,$A8
                fcb     $FC,$00,$00,$02,$D5,$5E,$02,$AA,$AA
                fcb     $FF,$00,$03,$00,$FF,$FC,$00,$AA,$A8
                fcb     $FC,$00,$00,$02,$FF,$FE,$02,$AA,$AA
                fcb     $FF,$00,$03,$00,$F5,$7C,$00,$AA,$A8
                fcb     $FF,$00,$03,$00,$FF,$FC,$00,$AA,$A8
W_DROPPER         equ     9
shp_mine_s:
                fcb     $FF,$FF,$FF,$00,$00,$00,$00,$00,$00
                fcb     $FF,$FF,$FF,$00,$00,$00,$00,$00,$00
                fcb     $F3,$FF,$FF,$08,$00,$00,$08,$00,$00
                fcb     $C0,$FF,$FF,$2A,$00,$00,$2A,$00,$00
                fcb     $F3,$FF,$FF,$08,$00,$00,$08,$00,$00
                fcb     $FF,$FF,$FF,$00,$00,$00,$00,$00,$00
                fcb     $FF,$FF,$FF,$00,$00,$00,$00,$00,$00
                fcb     $FF,$FF,$FF,$00,$00,$00,$00,$00,$00
                fcb     $FF,$FF,$FF,$00,$00,$00,$00,$00,$00
                fcb     $FC,$FF,$FF,$02,$00,$00,$02,$00,$00
                fcb     $F0,$3F,$FF,$0A,$80,$00,$0A,$80,$00
                fcb     $FC,$FF,$FF,$02,$00,$00,$02,$00,$00
                fcb     $FF,$FF,$FF,$00,$00,$00,$00,$00,$00
                fcb     $FF,$FF,$FF,$00,$00,$00,$00,$00,$00
                fcb     $FF,$FF,$FF,$00,$00,$00,$00,$00,$00
                fcb     $FF,$FF,$FF,$00,$00,$00,$00,$00,$00
                fcb     $FF,$3F,$FF,$00,$80,$00,$00,$80,$00
                fcb     $FC,$0F,$FF,$02,$A0,$00,$02,$A0,$00
                fcb     $FF,$3F,$FF,$00,$80,$00,$00,$80,$00
                fcb     $FF,$FF,$FF,$00,$00,$00,$00,$00,$00
                fcb     $FF,$FF,$FF,$00,$00,$00,$00,$00,$00
                fcb     $FF,$FF,$FF,$00,$00,$00,$00,$00,$00
                fcb     $FF,$FF,$FF,$00,$00,$00,$00,$00,$00
                fcb     $FF,$CF,$FF,$00,$20,$00,$00,$20,$00
                fcb     $FF,$03,$FF,$00,$A8,$00,$00,$A8,$00
                fcb     $FF,$CF,$FF,$00,$20,$00,$00,$20,$00
                fcb     $FF,$FF,$FF,$00,$00,$00,$00,$00,$00
                fcb     $FF,$FF,$FF,$00,$00,$00,$00,$00,$00
W_MINE_S         equ     5
shp_mine_w:
                fcb     $FF,$FF,$FF,$00,$00,$00,$00,$00,$00
                fcb     $FF,$FF,$FF,$00,$00,$00,$00,$00,$00
                fcb     $F3,$FF,$FF,$04,$00,$00,$08,$00,$00
                fcb     $C0,$FF,$FF,$15,$00,$00,$2A,$00,$00
                fcb     $F3,$FF,$FF,$04,$00,$00,$08,$00,$00
                fcb     $FF,$FF,$FF,$00,$00,$00,$00,$00,$00
                fcb     $FF,$FF,$FF,$00,$00,$00,$00,$00,$00
                fcb     $FF,$FF,$FF,$00,$00,$00,$00,$00,$00
                fcb     $FF,$FF,$FF,$00,$00,$00,$00,$00,$00
                fcb     $FC,$FF,$FF,$01,$00,$00,$02,$00,$00
                fcb     $F0,$3F,$FF,$05,$40,$00,$0A,$80,$00
                fcb     $FC,$FF,$FF,$01,$00,$00,$02,$00,$00
                fcb     $FF,$FF,$FF,$00,$00,$00,$00,$00,$00
                fcb     $FF,$FF,$FF,$00,$00,$00,$00,$00,$00
                fcb     $FF,$FF,$FF,$00,$00,$00,$00,$00,$00
                fcb     $FF,$FF,$FF,$00,$00,$00,$00,$00,$00
                fcb     $FF,$3F,$FF,$00,$40,$00,$00,$80,$00
                fcb     $FC,$0F,$FF,$01,$50,$00,$02,$A0,$00
                fcb     $FF,$3F,$FF,$00,$40,$00,$00,$80,$00
                fcb     $FF,$FF,$FF,$00,$00,$00,$00,$00,$00
                fcb     $FF,$FF,$FF,$00,$00,$00,$00,$00,$00
                fcb     $FF,$FF,$FF,$00,$00,$00,$00,$00,$00
                fcb     $FF,$FF,$FF,$00,$00,$00,$00,$00,$00
                fcb     $FF,$CF,$FF,$00,$10,$00,$00,$20,$00
                fcb     $FF,$03,$FF,$00,$54,$00,$00,$A8,$00
                fcb     $FF,$CF,$FF,$00,$10,$00,$00,$20,$00
                fcb     $FF,$FF,$FF,$00,$00,$00,$00,$00,$00
                fcb     $FF,$FF,$FF,$00,$00,$00,$00,$00,$00
W_MINE_W         equ     5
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
CAR_ROWS        equ     7
CAR_H           equ     14
CAR_SH          equ     63
