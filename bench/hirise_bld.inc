; hirise_bld.inc: made by tools/hirise.py (the benchmark's building)
HB_ROWS         equ     728
HB_NPAT         equ     15
HB_FLOOR_H      equ     56
HB_TOP          equ     32  ; (the top floor's first row)
hb_pats:
                fcb     $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
                fcb     $00,$00,$00,$00,$00,$00,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$00,$00,$00,$00,$00,$00
                fcb     $00,$00,$00,$00,$00,$00,$C0,$00,$00,$00,$00,$00,$00,$00,$C0,$03,$00,$03,$00,$00,$00,$00,$00,$00,$00,$03,$00,$00,$00,$00,$00,$00
                fcb     $00,$00,$00,$00,$00,$00,$C0,$FF,$FF,$F0,$3F,$FF,$FC,$00,$C0,$03,$00,$03,$00,$FF,$FF,$F0,$3F,$FF,$FC,$03,$00,$00,$00,$00,$00,$00
                fcb     $00,$00,$00,$00,$00,$00,$C0,$D5,$55,$70,$35,$55,$5C,$00,$C0,$03,$00,$03,$00,$D5,$55,$70,$35,$55,$5C,$03,$00,$00,$00,$00,$00,$00
                fcb     $00,$00,$00,$00,$00,$00,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$C0,$03,$00,$03,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$00,$00,$00,$00,$00,$00
                fcb     $00,$00,$00,$C0,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$C0,$03,$00,$03,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$03,$00,$00,$00
                fcb     $00,$00,$00,$C0,$FF,$FF,$F0,$3F,$FF,$FC,$0F,$FF,$FF,$00,$C0,$03,$00,$03,$00,$FF,$FF,$F0,$3F,$FF,$FC,$0F,$FF,$FF,$03,$00,$00,$00
                fcb     $00,$00,$00,$C0,$D5,$55,$70,$35,$55,$5C,$0D,$55,$57,$00,$C0,$03,$00,$03,$00,$D5,$55,$70,$35,$55,$5C,$0D,$55,$57,$03,$00,$00,$00
                fcb     $00,$00,$00,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$C0,$03,$00,$03,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$00,$00,$00
                fcb     $00,$C0,$C0,$03,$00,$03,$00,$00,$00,$00,$00,$00,$00,$00,$C0,$03,$00,$03,$00,$00,$00,$00,$00,$00,$00,$00,$C0,$03,$00,$03,$03,$00
                fcb     $00,$C0,$C0,$03,$00,$03,$00,$FF,$FF,$F0,$3F,$FF,$FC,$00,$C0,$03,$00,$03,$00,$FF,$FF,$F0,$3F,$FF,$FC,$00,$C0,$03,$00,$03,$03,$00
                fcb     $00,$C0,$C0,$03,$00,$03,$00,$D5,$55,$70,$35,$55,$5C,$00,$C0,$03,$00,$03,$00,$D5,$55,$70,$35,$55,$5C,$00,$C0,$03,$00,$03,$03,$00
                fcb     $00,$FF,$C0,$03,$00,$03,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$C0,$03,$00,$03,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$C0,$03,$00,$03,$FF,$00
                fcb     $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
NFLOORS         equ     12
DOOR_LINES      equ     40
NSLOT           equ     10  ; (floors with secret doors at most: their
                                ; ... door lines made at run time)
HB_SLOT0        equ     15  ; (the first's pattern number)
hb_floor:                        ; each floor (8 bytes): its door rows'
                                 ; ... first, its doors' pattern, its doors,
                                 ; ... their list, the right group's first
                fdb     44
                fcb     4, 4
                fdb     hb_doors0
                fcb     2, 0
                fdb     100
                fcb     4, 4
                fdb     hb_doors1
                fcb     2, 0
                fdb     156
                fcb     4, 4
                fdb     hb_doors2
                fcb     2, 0
                fdb     212
                fcb     4, 4
                fdb     hb_doors3
                fcb     2, 0
                fdb     268
                fcb     8, 6
                fdb     hb_doors4
                fcb     3, 0
                fdb     324
                fcb     8, 6
                fdb     hb_doors5
                fcb     3, 0
                fdb     380
                fcb     8, 6
                fdb     hb_doors6
                fcb     3, 0
                fdb     436
                fcb     8, 6
                fdb     hb_doors7
                fcb     3, 0
                fdb     492
                fcb     12, 4
                fdb     hb_doors8
                fcb     2, 0
                fdb     548
                fcb     12, 4
                fdb     hb_doors9
                fcb     2, 0
                fdb     604
                fcb     12, 4
                fdb     hb_doors10
                fcb     2, 0
                fdb     660
                fcb     12, 4
                fdb     hb_doors11
                fcb     2, 0
hb_doors0:                     ; a door's first byte, its fill's masks
                fcb     7, $3F, $FF, $C0
                fcb     10, $0F, $FF, $F0
                fcb     19, $3F, $FF, $C0
                fcb     22, $0F, $FF, $F0
hb_doors1:                     ; a door's first byte, its fill's masks
                fcb     7, $3F, $FF, $C0
                fcb     10, $0F, $FF, $F0
                fcb     19, $3F, $FF, $C0
                fcb     22, $0F, $FF, $F0
hb_doors2:                     ; a door's first byte, its fill's masks
                fcb     7, $3F, $FF, $C0
                fcb     10, $0F, $FF, $F0
                fcb     19, $3F, $FF, $C0
                fcb     22, $0F, $FF, $F0
hb_doors3:                     ; a door's first byte, its fill's masks
                fcb     7, $3F, $FF, $C0
                fcb     10, $0F, $FF, $F0
                fcb     19, $3F, $FF, $C0
                fcb     22, $0F, $FF, $F0
hb_doors4:                     ; a door's first byte, its fill's masks
                fcb     4, $3F, $FF, $C0
                fcb     7, $0F, $FF, $F0
                fcb     10, $03, $FF, $FC
                fcb     19, $3F, $FF, $C0
                fcb     22, $0F, $FF, $F0
                fcb     25, $03, $FF, $FC
hb_doors5:                     ; a door's first byte, its fill's masks
                fcb     4, $3F, $FF, $C0
                fcb     7, $0F, $FF, $F0
                fcb     10, $03, $FF, $FC
                fcb     19, $3F, $FF, $C0
                fcb     22, $0F, $FF, $F0
                fcb     25, $03, $FF, $FC
hb_doors6:                     ; a door's first byte, its fill's masks
                fcb     4, $3F, $FF, $C0
                fcb     7, $0F, $FF, $F0
                fcb     10, $03, $FF, $FC
                fcb     19, $3F, $FF, $C0
                fcb     22, $0F, $FF, $F0
                fcb     25, $03, $FF, $FC
hb_doors7:                     ; a door's first byte, its fill's masks
                fcb     4, $3F, $FF, $C0
                fcb     7, $0F, $FF, $F0
                fcb     10, $03, $FF, $FC
                fcb     19, $3F, $FF, $C0
                fcb     22, $0F, $FF, $F0
                fcb     25, $03, $FF, $FC
hb_doors8:                     ; a door's first byte, its fill's masks
                fcb     7, $3F, $FF, $C0
                fcb     10, $0F, $FF, $F0
                fcb     19, $3F, $FF, $C0
                fcb     22, $0F, $FF, $F0
hb_doors9:                     ; a door's first byte, its fill's masks
                fcb     7, $3F, $FF, $C0
                fcb     10, $0F, $FF, $F0
                fcb     19, $3F, $FF, $C0
                fcb     22, $0F, $FF, $F0
hb_doors10:                     ; a door's first byte, its fill's masks
                fcb     7, $3F, $FF, $C0
                fcb     10, $0F, $FF, $F0
                fcb     19, $3F, $FF, $C0
                fcb     22, $0F, $FF, $F0
hb_doors11:                     ; a door's first byte, its fill's masks
                fcb     7, $3F, $FF, $C0
                fcb     10, $0F, $FF, $F0
                fcb     19, $3F, $FF, $C0
                fcb     22, $0F, $FF, $F0
CAR_H           equ     44
SHAFT_B         equ     14  ; (the shaft's first byte)
SIDE_L_B        equ     2  ; (the side shafts')
SIDE_R_B        equ     26
SIDE_F          equ     8  ; (their first floor)
car_art:                         ; the car's lines, 4 bytes each
                fcb     $FF,$FF,$FF,$FF
                fcb     $FF,$FF,$FF,$FF
                fcb     $C0,$00,$00,$03
                fcb     $C0,$00,$00,$03
                fcb     $C0,$00,$00,$03
                fcb     $C0,$00,$00,$03
                fcb     $C0,$00,$00,$03
                fcb     $C0,$00,$00,$03
                fcb     $C0,$00,$00,$03
                fcb     $C0,$00,$00,$03
                fcb     $C0,$0A,$A0,$03
                fcb     $C0,$0A,$A0,$03
                fcb     $C0,$2A,$A8,$03
                fcb     $C0,$2A,$A8,$03
                fcb     $C0,$0F,$F0,$03
                fcb     $C0,$0F,$F0,$03
                fcb     $C0,$0F,$F0,$03
                fcb     $C0,$0F,$F0,$03
                fcb     $C0,$03,$C0,$03
                fcb     $C0,$03,$C0,$03
                fcb     $C0,$15,$54,$03
                fcb     $C0,$15,$54,$03
                fcb     $C0,$55,$55,$03
                fcb     $C0,$55,$55,$03
                fcb     $C0,$55,$55,$03
                fcb     $C0,$55,$55,$03
                fcb     $C0,$D5,$57,$03
                fcb     $C0,$D5,$57,$03
                fcb     $C0,$15,$54,$03
                fcb     $C0,$15,$54,$03
                fcb     $C0,$15,$54,$03
                fcb     $C0,$15,$54,$03
                fcb     $C0,$14,$14,$03
                fcb     $C0,$14,$14,$03
                fcb     $C0,$14,$14,$03
                fcb     $C0,$14,$14,$03
                fcb     $C0,$14,$14,$03
                fcb     $C0,$14,$14,$03
                fcb     $C0,$28,$28,$03
                fcb     $C0,$28,$28,$03
                fcb     $C0,$A8,$2A,$03
                fcb     $C0,$A8,$2A,$03
                fcb     $FF,$FF,$FF,$FF
                fcb     $FF,$FF,$FF,$FF
hb_pp:                           ; each pattern's place (then the slots')
                fdb     hb_pats+0
                fdb     hb_pats+32
                fdb     hb_pats+64
                fdb     hb_pats+96
                fdb     hb_pats+128
                fdb     hb_pats+160
                fdb     hb_pats+192
                fdb     hb_pats+224
                fdb     hb_pats+256
                fdb     hb_pats+288
                fdb     hb_pats+320
                fdb     hb_pats+352
                fdb     hb_pats+384
                fdb     hb_pats+416
                fdb     hb_pats+448
                fdb     hb_slots+0
                fdb     hb_slots+32
                fdb     hb_slots+64
                fdb     hb_slots+96
                fdb     hb_slots+128
                fdb     hb_slots+160
                fdb     hb_slots+192
                fdb     hb_slots+224
                fdb     hb_slots+256
                fdb     hb_slots+288
hb_bnd:                          ; rows where the pattern changes
                fdb     24,32,42,44,84,88,98,100,140,144,154,156
                fdb     196,200,210,212,252,256,266,268,308,312,322,324
                fdb     364,368,378,380,420,424,434,436,476,480,490,492
                fdb     532,536,546,548,588,592,602,604,644,648,658,660
                fdb     700,704
                fdb     $FFFF
hb_rows:
                fcb     0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
                fcb     0,0,0,0,0,0,0,0,1,1,1,1,1,1,1,1
                fcb     2,2,2,2,2,2,2,2,2,2,3,3,4,4,4,4
                fcb     4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4
                fcb     4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4
                fcb     4,4,4,4,5,5,5,5,2,2,2,2,2,2,2,2
                fcb     2,2,3,3,4,4,4,4,4,4,4,4,4,4,4,4
                fcb     4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4
                fcb     4,4,4,4,4,4,4,4,4,4,4,4,5,5,5,5
                fcb     2,2,2,2,2,2,2,2,2,2,3,3,4,4,4,4
                fcb     4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4
                fcb     4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4
                fcb     4,4,4,4,5,5,5,5,2,2,2,2,2,2,2,2
                fcb     2,2,3,3,4,4,4,4,4,4,4,4,4,4,4,4
                fcb     4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4
                fcb     4,4,4,4,4,4,4,4,4,4,4,4,5,5,5,5
                fcb     6,6,6,6,6,6,6,6,6,6,7,7,8,8,8,8
                fcb     8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8
                fcb     8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8
                fcb     8,8,8,8,9,9,9,9,6,6,6,6,6,6,6,6
                fcb     6,6,7,7,8,8,8,8,8,8,8,8,8,8,8,8
                fcb     8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8
                fcb     8,8,8,8,8,8,8,8,8,8,8,8,9,9,9,9
                fcb     6,6,6,6,6,6,6,6,6,6,7,7,8,8,8,8
                fcb     8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8
                fcb     8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8
                fcb     8,8,8,8,9,9,9,9,6,6,6,6,6,6,6,6
                fcb     6,6,7,7,8,8,8,8,8,8,8,8,8,8,8,8
                fcb     8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8
                fcb     8,8,8,8,8,8,8,8,8,8,8,8,9,9,9,9
                fcb     10,10,10,10,10,10,10,10,10,10,11,11,12,12,12,12
                fcb     12,12,12,12,12,12,12,12,12,12,12,12,12,12,12,12
                fcb     12,12,12,12,12,12,12,12,12,12,12,12,12,12,12,12
                fcb     12,12,12,12,13,13,13,13,10,10,10,10,10,10,10,10
                fcb     10,10,11,11,12,12,12,12,12,12,12,12,12,12,12,12
                fcb     12,12,12,12,12,12,12,12,12,12,12,12,12,12,12,12
                fcb     12,12,12,12,12,12,12,12,12,12,12,12,13,13,13,13
                fcb     10,10,10,10,10,10,10,10,10,10,11,11,12,12,12,12
                fcb     12,12,12,12,12,12,12,12,12,12,12,12,12,12,12,12
                fcb     12,12,12,12,12,12,12,12,12,12,12,12,12,12,12,12
                fcb     12,12,12,12,13,13,13,13,10,10,10,10,10,10,10,10
                fcb     10,10,11,11,12,12,12,12,12,12,12,12,12,12,12,12
                fcb     12,12,12,12,12,12,12,12,12,12,12,12,12,12,12,12
                fcb     12,12,12,12,12,12,12,12,12,12,12,12,13,13,13,13
                fcb     14,14,14,14,14,14,14,14,14,14,14,14,14,14,14,14
                fcb     14,14,14,14,14,14,14,14
