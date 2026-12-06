; road_car.inc: made by tools/carspr.py: the car (see the tool)
car_d0:
                ldaa    0,x
                staa    car_save+0
                anda    #$FC
                oraa    #$03
                staa    0,x
                ldaa    1,x
                staa    car_save+1
                ldaa    #$55
                staa    1,x
                ldaa    2,x
                staa    car_save+2
                anda    #$3F
                oraa    #$C0
                staa    2,x
                ldaa    32,x
                staa    car_save+3
                anda    #$FC
                oraa    #$03
                staa    32,x
                ldaa    33,x
                staa    car_save+4
                ldaa    #$55
                staa    33,x
                ldaa    34,x
                staa    car_save+5
                anda    #$3F
                oraa    #$C0
                staa    34,x
                ldaa    64,x
                staa    car_save+6
                anda    #$F0
                oraa    #$05
                staa    64,x
                ldaa    65,x
                staa    car_save+7
                ldaa    #$55
                staa    65,x
                ldaa    66,x
                staa    car_save+8
                anda    #$0F
                oraa    #$50
                staa    66,x
                ldaa    96,x
                staa    car_save+9
                anda    #$F0
                oraa    #$05
                staa    96,x
                ldaa    97,x
                staa    car_save+10
                ldaa    #$55
                staa    97,x
                ldaa    98,x
                staa    car_save+11
                anda    #$0F
                oraa    #$50
                staa    98,x
                ldaa    128,x
                staa    car_save+12
                anda    #$C0
                oraa    #$16
                staa    128,x
                ldaa    129,x
                staa    car_save+13
                ldaa    #$AA
                staa    129,x
                ldaa    130,x
                staa    car_save+14
                anda    #$03
                oraa    #$94
                staa    130,x
                ldaa    160,x
                staa    car_save+15
                anda    #$C0
                oraa    #$16
                staa    160,x
                ldaa    161,x
                staa    car_save+16
                ldaa    #$AA
                staa    161,x
                ldaa    162,x
                staa    car_save+17
                anda    #$03
                oraa    #$94
                staa    162,x
                ldaa    192,x
                staa    car_save+18
                anda    #$C0
                oraa    #$16
                staa    192,x
                ldaa    193,x
                staa    car_save+19
                ldaa    #$AA
                staa    193,x
                ldaa    194,x
                staa    car_save+20
                anda    #$03
                oraa    #$94
                staa    194,x
                ldab    #224
                abx
                ldaa    0,x
                staa    car_save+21
                anda    #$C0
                oraa    #$16
                staa    0,x
                ldaa    1,x
                staa    car_save+22
                ldaa    #$AA
                staa    1,x
                ldaa    2,x
                staa    car_save+23
                anda    #$03
                oraa    #$94
                staa    2,x
                ldaa    32,x
                staa    car_save+24
                ldaa    #$F5
                staa    32,x
                ldaa    33,x
                staa    car_save+25
                ldaa    #$55
                staa    33,x
                ldaa    34,x
                staa    car_save+26
                ldaa    #$5F
                staa    34,x
                ldaa    64,x
                staa    car_save+27
                ldaa    #$F5
                staa    64,x
                ldaa    65,x
                staa    car_save+28
                ldaa    #$55
                staa    65,x
                ldaa    66,x
                staa    car_save+29
                ldaa    #$5F
                staa    66,x
                ldaa    96,x
                staa    car_save+30
                ldaa    #$F5
                staa    96,x
                ldaa    97,x
                staa    car_save+31
                ldaa    #$55
                staa    97,x
                ldaa    98,x
                staa    car_save+32
                ldaa    #$5F
                staa    98,x
                ldaa    128,x
                staa    car_save+33
                ldaa    #$F5
                staa    128,x
                ldaa    129,x
                staa    car_save+34
                ldaa    #$55
                staa    129,x
                ldaa    130,x
                staa    car_save+35
                ldaa    #$5F
                staa    130,x
                ldaa    160,x
                staa    car_save+36
                anda    #$C0
                oraa    #$15
                staa    160,x
                ldaa    161,x
                staa    car_save+37
                ldaa    #$55
                staa    161,x
                ldaa    162,x
                staa    car_save+38
                anda    #$03
                oraa    #$54
                staa    162,x
                ldaa    192,x
                staa    car_save+39
                anda    #$C0
                oraa    #$15
                staa    192,x
                ldaa    193,x
                staa    car_save+40
                ldaa    #$55
                staa    193,x
                ldaa    194,x
                staa    car_save+41
                anda    #$03
                oraa    #$54
                staa    194,x
                ldab    #224
                abx
                ldaa    0,x
                staa    car_save+42
                anda    #$C0
                oraa    #$15
                staa    0,x
                ldaa    1,x
                staa    car_save+43
                ldaa    #$55
                staa    1,x
                ldaa    2,x
                staa    car_save+44
                anda    #$03
                oraa    #$54
                staa    2,x
                ldaa    32,x
                staa    car_save+45
                anda    #$C0
                oraa    #$15
                staa    32,x
                ldaa    33,x
                staa    car_save+46
                ldaa    #$55
                staa    33,x
                ldaa    34,x
                staa    car_save+47
                anda    #$03
                oraa    #$54
                staa    34,x
                ldaa    64,x
                staa    car_save+48
                anda    #$C0
                oraa    #$16
                staa    64,x
                ldaa    65,x
                staa    car_save+49
                ldaa    #$AA
                staa    65,x
                ldaa    66,x
                staa    car_save+50
                anda    #$03
                oraa    #$94
                staa    66,x
                ldaa    96,x
                staa    car_save+51
                anda    #$C0
                oraa    #$16
                staa    96,x
                ldaa    97,x
                staa    car_save+52
                ldaa    #$AA
                staa    97,x
                ldaa    98,x
                staa    car_save+53
                anda    #$03
                oraa    #$94
                staa    98,x
                ldaa    128,x
                staa    car_save+54
                ldaa    #$F5
                staa    128,x
                ldaa    129,x
                staa    car_save+55
                ldaa    #$55
                staa    129,x
                ldaa    130,x
                staa    car_save+56
                ldaa    #$5F
                staa    130,x
                ldaa    160,x
                staa    car_save+57
                ldaa    #$F5
                staa    160,x
                ldaa    161,x
                staa    car_save+58
                ldaa    #$55
                staa    161,x
                ldaa    162,x
                staa    car_save+59
                ldaa    #$5F
                staa    162,x
                ldaa    192,x
                staa    car_save+60
                ldaa    #$F5
                staa    192,x
                ldaa    193,x
                staa    car_save+61
                ldaa    #$55
                staa    193,x
                ldaa    194,x
                staa    car_save+62
                ldaa    #$5F
                staa    194,x
                ldab    #224
                abx
                ldaa    0,x
                staa    car_save+63
                ldaa    #$F5
                staa    0,x
                ldaa    1,x
                staa    car_save+64
                ldaa    #$55
                staa    1,x
                ldaa    2,x
                staa    car_save+65
                ldaa    #$5F
                staa    2,x
                ldaa    32,x
                staa    car_save+66
                anda    #$F0
                oraa    #$05
                staa    32,x
                ldaa    33,x
                staa    car_save+67
                ldaa    #$55
                staa    33,x
                ldaa    34,x
                staa    car_save+68
                anda    #$0F
                oraa    #$50
                staa    34,x
                ldaa    64,x
                staa    car_save+69
                anda    #$F0
                oraa    #$05
                staa    64,x
                ldaa    65,x
                staa    car_save+70
                ldaa    #$55
                staa    65,x
                ldaa    66,x
                staa    car_save+71
                anda    #$0F
                oraa    #$50
                staa    66,x
                ldaa    96,x
                staa    car_save+72
                anda    #$F0
                oraa    #$0F
                staa    96,x
                ldaa    98,x
                staa    car_save+73
                anda    #$0F
                oraa    #$F0
                staa    98,x
                ldaa    128,x
                staa    car_save+74
                anda    #$F0
                oraa    #$0F
                staa    128,x
                ldaa    130,x
                staa    car_save+75
                anda    #$0F
                oraa    #$F0
                staa    130,x
                rts
car_e0:
                ldaa    car_save+0
                staa    0,x
                ldaa    car_save+1
                staa    1,x
                ldaa    car_save+2
                staa    2,x
                ldaa    car_save+3
                staa    32,x
                ldaa    car_save+4
                staa    33,x
                ldaa    car_save+5
                staa    34,x
                ldaa    car_save+6
                staa    64,x
                ldaa    car_save+7
                staa    65,x
                ldaa    car_save+8
                staa    66,x
                ldaa    car_save+9
                staa    96,x
                ldaa    car_save+10
                staa    97,x
                ldaa    car_save+11
                staa    98,x
                ldaa    car_save+12
                staa    128,x
                ldaa    car_save+13
                staa    129,x
                ldaa    car_save+14
                staa    130,x
                ldaa    car_save+15
                staa    160,x
                ldaa    car_save+16
                staa    161,x
                ldaa    car_save+17
                staa    162,x
                ldaa    car_save+18
                staa    192,x
                ldaa    car_save+19
                staa    193,x
                ldaa    car_save+20
                staa    194,x
                ldab    #224
                abx
                ldaa    car_save+21
                staa    0,x
                ldaa    car_save+22
                staa    1,x
                ldaa    car_save+23
                staa    2,x
                ldaa    car_save+24
                staa    32,x
                ldaa    car_save+25
                staa    33,x
                ldaa    car_save+26
                staa    34,x
                ldaa    car_save+27
                staa    64,x
                ldaa    car_save+28
                staa    65,x
                ldaa    car_save+29
                staa    66,x
                ldaa    car_save+30
                staa    96,x
                ldaa    car_save+31
                staa    97,x
                ldaa    car_save+32
                staa    98,x
                ldaa    car_save+33
                staa    128,x
                ldaa    car_save+34
                staa    129,x
                ldaa    car_save+35
                staa    130,x
                ldaa    car_save+36
                staa    160,x
                ldaa    car_save+37
                staa    161,x
                ldaa    car_save+38
                staa    162,x
                ldaa    car_save+39
                staa    192,x
                ldaa    car_save+40
                staa    193,x
                ldaa    car_save+41
                staa    194,x
                ldab    #224
                abx
                ldaa    car_save+42
                staa    0,x
                ldaa    car_save+43
                staa    1,x
                ldaa    car_save+44
                staa    2,x
                ldaa    car_save+45
                staa    32,x
                ldaa    car_save+46
                staa    33,x
                ldaa    car_save+47
                staa    34,x
                ldaa    car_save+48
                staa    64,x
                ldaa    car_save+49
                staa    65,x
                ldaa    car_save+50
                staa    66,x
                ldaa    car_save+51
                staa    96,x
                ldaa    car_save+52
                staa    97,x
                ldaa    car_save+53
                staa    98,x
                ldaa    car_save+54
                staa    128,x
                ldaa    car_save+55
                staa    129,x
                ldaa    car_save+56
                staa    130,x
                ldaa    car_save+57
                staa    160,x
                ldaa    car_save+58
                staa    161,x
                ldaa    car_save+59
                staa    162,x
                ldaa    car_save+60
                staa    192,x
                ldaa    car_save+61
                staa    193,x
                ldaa    car_save+62
                staa    194,x
                ldab    #224
                abx
                ldaa    car_save+63
                staa    0,x
                ldaa    car_save+64
                staa    1,x
                ldaa    car_save+65
                staa    2,x
                ldaa    car_save+66
                staa    32,x
                ldaa    car_save+67
                staa    33,x
                ldaa    car_save+68
                staa    34,x
                ldaa    car_save+69
                staa    64,x
                ldaa    car_save+70
                staa    65,x
                ldaa    car_save+71
                staa    66,x
                ldaa    car_save+72
                staa    96,x
                ldaa    car_save+73
                staa    98,x
                ldaa    car_save+74
                staa    128,x
                ldaa    car_save+75
                staa    130,x
                rts
car_t0:
                ldaa    car_save+0
                bita    #$02
                beq     ct0_0
                jmp     ct_hit0
ct0_0:
                ldaa    car_save+1
                bita    #$AA
                beq     ct0_1
                jmp     ct_hit0
ct0_1:
                ldaa    car_save+2
                bita    #$80
                beq     ct0_2
                jmp     ct_hit0
ct0_2:
                ldaa    car_save+3
                bita    #$02
                beq     ct0_3
                jmp     ct_hit0
ct0_3:
                ldaa    car_save+4
                bita    #$AA
                beq     ct0_4
                jmp     ct_hit0
ct0_4:
                ldaa    car_save+5
                bita    #$80
                beq     ct0_5
                jmp     ct_hit0
ct0_5:
                ldaa    car_save+6
                bita    #$0A
                beq     ct0_6
                jmp     ct_hit0
ct0_6:
                ldaa    car_save+7
                bita    #$AA
                beq     ct0_7
                jmp     ct_hit0
ct0_7:
                ldaa    car_save+8
                bita    #$A0
                beq     ct0_8
                jmp     ct_hit0
ct0_8:
                ldaa    car_save+9
                bita    #$0A
                beq     ct0_9
                jmp     ct_hit0
ct0_9:
                ldaa    car_save+10
                bita    #$AA
                beq     ct0_10
                jmp     ct_hit0
ct0_10:
                ldaa    car_save+11
                bita    #$A0
                beq     ct0_11
                jmp     ct_hit0
ct0_11:
                ldaa    car_save+12
                bita    #$2A
                beq     ct0_12
                jmp     ct_hit0
ct0_12:
                ldaa    car_save+13
                bita    #$AA
                beq     ct0_13
                jmp     ct_hit0
ct0_13:
                ldaa    car_save+14
                bita    #$A8
                beq     ct0_14
                jmp     ct_hit0
ct0_14:
                ldaa    car_save+15
                bita    #$2A
                beq     ct0_15
                jmp     ct_hit0
ct0_15:
                ldaa    car_save+16
                bita    #$AA
                beq     ct0_16
                jmp     ct_hit0
ct0_16:
                ldaa    car_save+17
                bita    #$A8
                beq     ct0_17
                jmp     ct_hit0
ct0_17:
                ldaa    car_save+18
                bita    #$2A
                beq     ct0_18
                jmp     ct_hit0
ct0_18:
                ldaa    car_save+19
                bita    #$AA
                beq     ct0_19
                jmp     ct_hit0
ct0_19:
                ldaa    car_save+20
                bita    #$A8
                beq     ct0_20
                jmp     ct_hit0
ct0_20:
                ldaa    car_save+21
                bita    #$2A
                beq     ct0_21
                jmp     ct_hit0
ct0_21:
                ldaa    car_save+22
                bita    #$AA
                beq     ct0_22
                jmp     ct_hit0
ct0_22:
                ldaa    car_save+23
                bita    #$A8
                beq     ct0_23
                jmp     ct_hit0
ct0_23:
                ldaa    car_save+24
                bita    #$AA
                beq     ct0_24
                jmp     ct_hit0
ct0_24:
                ldaa    car_save+25
                bita    #$AA
                beq     ct0_25
                jmp     ct_hit0
ct0_25:
                ldaa    car_save+26
                bita    #$AA
                beq     ct0_26
                jmp     ct_hit0
ct0_26:
                ldaa    car_save+27
                bita    #$AA
                beq     ct0_27
                jmp     ct_hit0
ct0_27:
                ldaa    car_save+28
                bita    #$AA
                beq     ct0_28
                jmp     ct_hit0
ct0_28:
                ldaa    car_save+29
                bita    #$AA
                beq     ct0_29
                jmp     ct_hit0
ct0_29:
                ldaa    car_save+30
                bita    #$AA
                beq     ct0_30
                jmp     ct_hit0
ct0_30:
                ldaa    car_save+31
                bita    #$AA
                beq     ct0_31
                jmp     ct_hit0
ct0_31:
                ldaa    car_save+32
                bita    #$AA
                beq     ct0_32
                jmp     ct_hit0
ct0_32:
                ldaa    car_save+33
                bita    #$AA
                beq     ct0_33
                jmp     ct_hit0
ct0_33:
                ldaa    car_save+34
                bita    #$AA
                beq     ct0_34
                jmp     ct_hit0
ct0_34:
                ldaa    car_save+35
                bita    #$AA
                beq     ct0_35
                jmp     ct_hit0
ct0_35:
                ldaa    car_save+36
                bita    #$2A
                beq     ct0_36
                jmp     ct_hit0
ct0_36:
                ldaa    car_save+37
                bita    #$AA
                beq     ct0_37
                jmp     ct_hit0
ct0_37:
                ldaa    car_save+38
                bita    #$A8
                beq     ct0_38
                jmp     ct_hit0
ct0_38:
                ldaa    car_save+39
                bita    #$2A
                beq     ct0_39
                jmp     ct_hit0
ct0_39:
                ldaa    car_save+40
                bita    #$AA
                beq     ct0_40
                jmp     ct_hit0
ct0_40:
                ldaa    car_save+41
                bita    #$A8
                beq     ct0_41
                jmp     ct_hit0
ct0_41:
                ldaa    car_save+42
                bita    #$2A
                beq     ct0_42
                jmp     ct_hit0
ct0_42:
                ldaa    car_save+43
                bita    #$AA
                beq     ct0_43
                jmp     ct_hit0
ct0_43:
                ldaa    car_save+44
                bita    #$A8
                beq     ct0_44
                jmp     ct_hit0
ct0_44:
                ldaa    car_save+45
                bita    #$2A
                beq     ct0_45
                jmp     ct_hit0
ct0_45:
                ldaa    car_save+46
                bita    #$AA
                beq     ct0_46
                jmp     ct_hit0
ct0_46:
                ldaa    car_save+47
                bita    #$A8
                beq     ct0_47
                jmp     ct_hit0
ct0_47:
                ldaa    car_save+48
                bita    #$2A
                beq     ct0_48
                jmp     ct_hit0
ct0_48:
                ldaa    car_save+49
                bita    #$AA
                beq     ct0_49
                jmp     ct_hit0
ct0_49:
                ldaa    car_save+50
                bita    #$A8
                beq     ct0_50
                jmp     ct_hit0
ct0_50:
                ldaa    car_save+51
                bita    #$2A
                beq     ct0_51
                jmp     ct_hit0
ct0_51:
                ldaa    car_save+52
                bita    #$AA
                beq     ct0_52
                jmp     ct_hit0
ct0_52:
                ldaa    car_save+53
                bita    #$A8
                beq     ct0_53
                jmp     ct_hit0
ct0_53:
                ldaa    car_save+54
                bita    #$AA
                beq     ct0_54
                jmp     ct_hit0
ct0_54:
                ldaa    car_save+55
                bita    #$AA
                beq     ct0_55
                jmp     ct_hit0
ct0_55:
                ldaa    car_save+56
                bita    #$AA
                beq     ct0_56
                jmp     ct_hit0
ct0_56:
                ldaa    car_save+57
                bita    #$AA
                beq     ct0_57
                jmp     ct_hit0
ct0_57:
                ldaa    car_save+58
                bita    #$AA
                beq     ct0_58
                jmp     ct_hit0
ct0_58:
                ldaa    car_save+59
                bita    #$AA
                beq     ct0_59
                jmp     ct_hit0
ct0_59:
                ldaa    car_save+60
                bita    #$AA
                beq     ct0_60
                jmp     ct_hit0
ct0_60:
                ldaa    car_save+61
                bita    #$AA
                beq     ct0_61
                jmp     ct_hit0
ct0_61:
                ldaa    car_save+62
                bita    #$AA
                beq     ct0_62
                jmp     ct_hit0
ct0_62:
                ldaa    car_save+63
                bita    #$AA
                beq     ct0_63
                jmp     ct_hit0
ct0_63:
                ldaa    car_save+64
                bita    #$AA
                beq     ct0_64
                jmp     ct_hit0
ct0_64:
                ldaa    car_save+65
                bita    #$AA
                beq     ct0_65
                jmp     ct_hit0
ct0_65:
                ldaa    car_save+66
                bita    #$0A
                beq     ct0_66
                jmp     ct_hit0
ct0_66:
                ldaa    car_save+67
                bita    #$AA
                beq     ct0_67
                jmp     ct_hit0
ct0_67:
                ldaa    car_save+68
                bita    #$A0
                beq     ct0_68
                jmp     ct_hit0
ct0_68:
                ldaa    car_save+69
                bita    #$0A
                beq     ct0_69
                jmp     ct_hit0
ct0_69:
                ldaa    car_save+70
                bita    #$AA
                beq     ct0_70
                jmp     ct_hit0
ct0_70:
                ldaa    car_save+71
                bita    #$A0
                beq     ct0_71
                jmp     ct_hit0
ct0_71:
                ldaa    car_save+72
                bita    #$0A
                beq     ct0_72
                jmp     ct_hit0
ct0_72:
                ldaa    car_save+73
                bita    #$A0
                beq     ct0_73
                jmp     ct_hit0
ct0_73:
                ldaa    car_save+74
                bita    #$0A
                beq     ct0_74
                jmp     ct_hit0
ct0_74:
                ldaa    car_save+75
                bita    #$A0
                beq     ct0_75
                jmp     ct_hit0
ct0_75:
                clra                    ; (Z: no crash)
                rts
ct_hit0:       ldaa    #1              ; (not Z: a crash)
                rts
car_d1:
                ldaa    1,x
                staa    car_save+0
                ldaa    #$D5
                staa    1,x
                ldaa    2,x
                staa    car_save+1
                anda    #$0F
                oraa    #$70
                staa    2,x
                ldaa    33,x
                staa    car_save+2
                ldaa    #$D5
                staa    33,x
                ldaa    34,x
                staa    car_save+3
                anda    #$0F
                oraa    #$70
                staa    34,x
                ldaa    64,x
                staa    car_save+4
                anda    #$FC
                oraa    #$01
                staa    64,x
                ldaa    65,x
                staa    car_save+5
                ldaa    #$55
                staa    65,x
                ldaa    66,x
                staa    car_save+6
                anda    #$03
                oraa    #$54
                staa    66,x
                ldaa    96,x
                staa    car_save+7
                anda    #$FC
                oraa    #$01
                staa    96,x
                ldaa    97,x
                staa    car_save+8
                ldaa    #$55
                staa    97,x
                ldaa    98,x
                staa    car_save+9
                anda    #$03
                oraa    #$54
                staa    98,x
                ldaa    128,x
                staa    car_save+10
                anda    #$F0
                oraa    #$05
                staa    128,x
                ldaa    129,x
                staa    car_save+11
                ldaa    #$AA
                staa    129,x
                ldaa    130,x
                staa    car_save+12
                ldaa    #$A5
                staa    130,x
                ldaa    160,x
                staa    car_save+13
                anda    #$F0
                oraa    #$05
                staa    160,x
                ldaa    161,x
                staa    car_save+14
                ldaa    #$AA
                staa    161,x
                ldaa    162,x
                staa    car_save+15
                ldaa    #$A5
                staa    162,x
                ldaa    192,x
                staa    car_save+16
                anda    #$F0
                oraa    #$05
                staa    192,x
                ldaa    193,x
                staa    car_save+17
                ldaa    #$AA
                staa    193,x
                ldaa    194,x
                staa    car_save+18
                ldaa    #$A5
                staa    194,x
                ldab    #224
                abx
                ldaa    0,x
                staa    car_save+19
                anda    #$F0
                oraa    #$05
                staa    0,x
                ldaa    1,x
                staa    car_save+20
                ldaa    #$AA
                staa    1,x
                ldaa    2,x
                staa    car_save+21
                ldaa    #$A5
                staa    2,x
                ldaa    32,x
                staa    car_save+22
                anda    #$C0
                oraa    #$3D
                staa    32,x
                ldaa    33,x
                staa    car_save+23
                ldaa    #$55
                staa    33,x
                ldaa    34,x
                staa    car_save+24
                ldaa    #$57
                staa    34,x
                ldaa    35,x
                staa    car_save+25
                anda    #$3F
                oraa    #$C0
                staa    35,x
                ldaa    64,x
                staa    car_save+26
                anda    #$C0
                oraa    #$3D
                staa    64,x
                ldaa    65,x
                staa    car_save+27
                ldaa    #$55
                staa    65,x
                ldaa    66,x
                staa    car_save+28
                ldaa    #$57
                staa    66,x
                ldaa    67,x
                staa    car_save+29
                anda    #$3F
                oraa    #$C0
                staa    67,x
                ldaa    96,x
                staa    car_save+30
                anda    #$C0
                oraa    #$3D
                staa    96,x
                ldaa    97,x
                staa    car_save+31
                ldaa    #$55
                staa    97,x
                ldaa    98,x
                staa    car_save+32
                ldaa    #$57
                staa    98,x
                ldaa    99,x
                staa    car_save+33
                anda    #$3F
                oraa    #$C0
                staa    99,x
                ldaa    128,x
                staa    car_save+34
                anda    #$C0
                oraa    #$3D
                staa    128,x
                ldaa    129,x
                staa    car_save+35
                ldaa    #$55
                staa    129,x
                ldaa    130,x
                staa    car_save+36
                ldaa    #$57
                staa    130,x
                ldaa    131,x
                staa    car_save+37
                anda    #$3F
                oraa    #$C0
                staa    131,x
                ldaa    160,x
                staa    car_save+38
                anda    #$F0
                oraa    #$05
                staa    160,x
                ldaa    161,x
                staa    car_save+39
                ldaa    #$55
                staa    161,x
                ldaa    162,x
                staa    car_save+40
                ldaa    #$55
                staa    162,x
                ldaa    192,x
                staa    car_save+41
                anda    #$F0
                oraa    #$05
                staa    192,x
                ldaa    193,x
                staa    car_save+42
                ldaa    #$55
                staa    193,x
                ldaa    194,x
                staa    car_save+43
                ldaa    #$55
                staa    194,x
                ldab    #224
                abx
                ldaa    0,x
                staa    car_save+44
                anda    #$F0
                oraa    #$05
                staa    0,x
                ldaa    1,x
                staa    car_save+45
                ldaa    #$55
                staa    1,x
                ldaa    2,x
                staa    car_save+46
                ldaa    #$55
                staa    2,x
                ldaa    32,x
                staa    car_save+47
                anda    #$F0
                oraa    #$05
                staa    32,x
                ldaa    33,x
                staa    car_save+48
                ldaa    #$55
                staa    33,x
                ldaa    34,x
                staa    car_save+49
                ldaa    #$55
                staa    34,x
                ldaa    64,x
                staa    car_save+50
                anda    #$F0
                oraa    #$05
                staa    64,x
                ldaa    65,x
                staa    car_save+51
                ldaa    #$AA
                staa    65,x
                ldaa    66,x
                staa    car_save+52
                ldaa    #$A5
                staa    66,x
                ldaa    96,x
                staa    car_save+53
                anda    #$F0
                oraa    #$05
                staa    96,x
                ldaa    97,x
                staa    car_save+54
                ldaa    #$AA
                staa    97,x
                ldaa    98,x
                staa    car_save+55
                ldaa    #$A5
                staa    98,x
                ldaa    128,x
                staa    car_save+56
                anda    #$C0
                oraa    #$3D
                staa    128,x
                ldaa    129,x
                staa    car_save+57
                ldaa    #$55
                staa    129,x
                ldaa    130,x
                staa    car_save+58
                ldaa    #$57
                staa    130,x
                ldaa    131,x
                staa    car_save+59
                anda    #$3F
                oraa    #$C0
                staa    131,x
                ldaa    160,x
                staa    car_save+60
                anda    #$C0
                oraa    #$3D
                staa    160,x
                ldaa    161,x
                staa    car_save+61
                ldaa    #$55
                staa    161,x
                ldaa    162,x
                staa    car_save+62
                ldaa    #$57
                staa    162,x
                ldaa    163,x
                staa    car_save+63
                anda    #$3F
                oraa    #$C0
                staa    163,x
                ldaa    192,x
                staa    car_save+64
                anda    #$C0
                oraa    #$3D
                staa    192,x
                ldaa    193,x
                staa    car_save+65
                ldaa    #$55
                staa    193,x
                ldaa    194,x
                staa    car_save+66
                ldaa    #$57
                staa    194,x
                ldaa    195,x
                staa    car_save+67
                anda    #$3F
                oraa    #$C0
                staa    195,x
                ldab    #224
                abx
                ldaa    0,x
                staa    car_save+68
                anda    #$C0
                oraa    #$3D
                staa    0,x
                ldaa    1,x
                staa    car_save+69
                ldaa    #$55
                staa    1,x
                ldaa    2,x
                staa    car_save+70
                ldaa    #$57
                staa    2,x
                ldaa    3,x
                staa    car_save+71
                anda    #$3F
                oraa    #$C0
                staa    3,x
                ldaa    32,x
                staa    car_save+72
                anda    #$FC
                oraa    #$01
                staa    32,x
                ldaa    33,x
                staa    car_save+73
                ldaa    #$55
                staa    33,x
                ldaa    34,x
                staa    car_save+74
                anda    #$03
                oraa    #$54
                staa    34,x
                ldaa    64,x
                staa    car_save+75
                anda    #$FC
                oraa    #$01
                staa    64,x
                ldaa    65,x
                staa    car_save+76
                ldaa    #$55
                staa    65,x
                ldaa    66,x
                staa    car_save+77
                anda    #$03
                oraa    #$54
                staa    66,x
                ldaa    96,x
                staa    car_save+78
                anda    #$FC
                oraa    #$03
                staa    96,x
                ldaa    97,x
                staa    car_save+79
                anda    #$3F
                oraa    #$C0
                staa    97,x
                ldaa    98,x
                staa    car_save+80
                anda    #$C3
                oraa    #$3C
                staa    98,x
                ldaa    128,x
                staa    car_save+81
                anda    #$FC
                oraa    #$03
                staa    128,x
                ldaa    129,x
                staa    car_save+82
                anda    #$3F
                oraa    #$C0
                staa    129,x
                ldaa    130,x
                staa    car_save+83
                anda    #$C3
                oraa    #$3C
                staa    130,x
                rts
car_e1:
                ldaa    car_save+0
                staa    1,x
                ldaa    car_save+1
                staa    2,x
                ldaa    car_save+2
                staa    33,x
                ldaa    car_save+3
                staa    34,x
                ldaa    car_save+4
                staa    64,x
                ldaa    car_save+5
                staa    65,x
                ldaa    car_save+6
                staa    66,x
                ldaa    car_save+7
                staa    96,x
                ldaa    car_save+8
                staa    97,x
                ldaa    car_save+9
                staa    98,x
                ldaa    car_save+10
                staa    128,x
                ldaa    car_save+11
                staa    129,x
                ldaa    car_save+12
                staa    130,x
                ldaa    car_save+13
                staa    160,x
                ldaa    car_save+14
                staa    161,x
                ldaa    car_save+15
                staa    162,x
                ldaa    car_save+16
                staa    192,x
                ldaa    car_save+17
                staa    193,x
                ldaa    car_save+18
                staa    194,x
                ldab    #224
                abx
                ldaa    car_save+19
                staa    0,x
                ldaa    car_save+20
                staa    1,x
                ldaa    car_save+21
                staa    2,x
                ldaa    car_save+22
                staa    32,x
                ldaa    car_save+23
                staa    33,x
                ldaa    car_save+24
                staa    34,x
                ldaa    car_save+25
                staa    35,x
                ldaa    car_save+26
                staa    64,x
                ldaa    car_save+27
                staa    65,x
                ldaa    car_save+28
                staa    66,x
                ldaa    car_save+29
                staa    67,x
                ldaa    car_save+30
                staa    96,x
                ldaa    car_save+31
                staa    97,x
                ldaa    car_save+32
                staa    98,x
                ldaa    car_save+33
                staa    99,x
                ldaa    car_save+34
                staa    128,x
                ldaa    car_save+35
                staa    129,x
                ldaa    car_save+36
                staa    130,x
                ldaa    car_save+37
                staa    131,x
                ldaa    car_save+38
                staa    160,x
                ldaa    car_save+39
                staa    161,x
                ldaa    car_save+40
                staa    162,x
                ldaa    car_save+41
                staa    192,x
                ldaa    car_save+42
                staa    193,x
                ldaa    car_save+43
                staa    194,x
                ldab    #224
                abx
                ldaa    car_save+44
                staa    0,x
                ldaa    car_save+45
                staa    1,x
                ldaa    car_save+46
                staa    2,x
                ldaa    car_save+47
                staa    32,x
                ldaa    car_save+48
                staa    33,x
                ldaa    car_save+49
                staa    34,x
                ldaa    car_save+50
                staa    64,x
                ldaa    car_save+51
                staa    65,x
                ldaa    car_save+52
                staa    66,x
                ldaa    car_save+53
                staa    96,x
                ldaa    car_save+54
                staa    97,x
                ldaa    car_save+55
                staa    98,x
                ldaa    car_save+56
                staa    128,x
                ldaa    car_save+57
                staa    129,x
                ldaa    car_save+58
                staa    130,x
                ldaa    car_save+59
                staa    131,x
                ldaa    car_save+60
                staa    160,x
                ldaa    car_save+61
                staa    161,x
                ldaa    car_save+62
                staa    162,x
                ldaa    car_save+63
                staa    163,x
                ldaa    car_save+64
                staa    192,x
                ldaa    car_save+65
                staa    193,x
                ldaa    car_save+66
                staa    194,x
                ldaa    car_save+67
                staa    195,x
                ldab    #224
                abx
                ldaa    car_save+68
                staa    0,x
                ldaa    car_save+69
                staa    1,x
                ldaa    car_save+70
                staa    2,x
                ldaa    car_save+71
                staa    3,x
                ldaa    car_save+72
                staa    32,x
                ldaa    car_save+73
                staa    33,x
                ldaa    car_save+74
                staa    34,x
                ldaa    car_save+75
                staa    64,x
                ldaa    car_save+76
                staa    65,x
                ldaa    car_save+77
                staa    66,x
                ldaa    car_save+78
                staa    96,x
                ldaa    car_save+79
                staa    97,x
                ldaa    car_save+80
                staa    98,x
                ldaa    car_save+81
                staa    128,x
                ldaa    car_save+82
                staa    129,x
                ldaa    car_save+83
                staa    130,x
                rts
car_t1:
                ldaa    car_save+0
                bita    #$AA
                beq     ct1_0
                jmp     ct_hit1
ct1_0:
                ldaa    car_save+1
                bita    #$A0
                beq     ct1_1
                jmp     ct_hit1
ct1_1:
                ldaa    car_save+2
                bita    #$AA
                beq     ct1_2
                jmp     ct_hit1
ct1_2:
                ldaa    car_save+3
                bita    #$A0
                beq     ct1_3
                jmp     ct_hit1
ct1_3:
                ldaa    car_save+4
                bita    #$02
                beq     ct1_4
                jmp     ct_hit1
ct1_4:
                ldaa    car_save+5
                bita    #$AA
                beq     ct1_5
                jmp     ct_hit1
ct1_5:
                ldaa    car_save+6
                bita    #$A8
                beq     ct1_6
                jmp     ct_hit1
ct1_6:
                ldaa    car_save+7
                bita    #$02
                beq     ct1_7
                jmp     ct_hit1
ct1_7:
                ldaa    car_save+8
                bita    #$AA
                beq     ct1_8
                jmp     ct_hit1
ct1_8:
                ldaa    car_save+9
                bita    #$A8
                beq     ct1_9
                jmp     ct_hit1
ct1_9:
                ldaa    car_save+10
                bita    #$0A
                beq     ct1_10
                jmp     ct_hit1
ct1_10:
                ldaa    car_save+11
                bita    #$AA
                beq     ct1_11
                jmp     ct_hit1
ct1_11:
                ldaa    car_save+12
                bita    #$AA
                beq     ct1_12
                jmp     ct_hit1
ct1_12:
                ldaa    car_save+13
                bita    #$0A
                beq     ct1_13
                jmp     ct_hit1
ct1_13:
                ldaa    car_save+14
                bita    #$AA
                beq     ct1_14
                jmp     ct_hit1
ct1_14:
                ldaa    car_save+15
                bita    #$AA
                beq     ct1_15
                jmp     ct_hit1
ct1_15:
                ldaa    car_save+16
                bita    #$0A
                beq     ct1_16
                jmp     ct_hit1
ct1_16:
                ldaa    car_save+17
                bita    #$AA
                beq     ct1_17
                jmp     ct_hit1
ct1_17:
                ldaa    car_save+18
                bita    #$AA
                beq     ct1_18
                jmp     ct_hit1
ct1_18:
                ldaa    car_save+19
                bita    #$0A
                beq     ct1_19
                jmp     ct_hit1
ct1_19:
                ldaa    car_save+20
                bita    #$AA
                beq     ct1_20
                jmp     ct_hit1
ct1_20:
                ldaa    car_save+21
                bita    #$AA
                beq     ct1_21
                jmp     ct_hit1
ct1_21:
                ldaa    car_save+22
                bita    #$2A
                beq     ct1_22
                jmp     ct_hit1
ct1_22:
                ldaa    car_save+23
                bita    #$AA
                beq     ct1_23
                jmp     ct_hit1
ct1_23:
                ldaa    car_save+24
                bita    #$AA
                beq     ct1_24
                jmp     ct_hit1
ct1_24:
                ldaa    car_save+25
                bita    #$80
                beq     ct1_25
                jmp     ct_hit1
ct1_25:
                ldaa    car_save+26
                bita    #$2A
                beq     ct1_26
                jmp     ct_hit1
ct1_26:
                ldaa    car_save+27
                bita    #$AA
                beq     ct1_27
                jmp     ct_hit1
ct1_27:
                ldaa    car_save+28
                bita    #$AA
                beq     ct1_28
                jmp     ct_hit1
ct1_28:
                ldaa    car_save+29
                bita    #$80
                beq     ct1_29
                jmp     ct_hit1
ct1_29:
                ldaa    car_save+30
                bita    #$2A
                beq     ct1_30
                jmp     ct_hit1
ct1_30:
                ldaa    car_save+31
                bita    #$AA
                beq     ct1_31
                jmp     ct_hit1
ct1_31:
                ldaa    car_save+32
                bita    #$AA
                beq     ct1_32
                jmp     ct_hit1
ct1_32:
                ldaa    car_save+33
                bita    #$80
                beq     ct1_33
                jmp     ct_hit1
ct1_33:
                ldaa    car_save+34
                bita    #$2A
                beq     ct1_34
                jmp     ct_hit1
ct1_34:
                ldaa    car_save+35
                bita    #$AA
                beq     ct1_35
                jmp     ct_hit1
ct1_35:
                ldaa    car_save+36
                bita    #$AA
                beq     ct1_36
                jmp     ct_hit1
ct1_36:
                ldaa    car_save+37
                bita    #$80
                beq     ct1_37
                jmp     ct_hit1
ct1_37:
                ldaa    car_save+38
                bita    #$0A
                beq     ct1_38
                jmp     ct_hit1
ct1_38:
                ldaa    car_save+39
                bita    #$AA
                beq     ct1_39
                jmp     ct_hit1
ct1_39:
                ldaa    car_save+40
                bita    #$AA
                beq     ct1_40
                jmp     ct_hit1
ct1_40:
                ldaa    car_save+41
                bita    #$0A
                beq     ct1_41
                jmp     ct_hit1
ct1_41:
                ldaa    car_save+42
                bita    #$AA
                beq     ct1_42
                jmp     ct_hit1
ct1_42:
                ldaa    car_save+43
                bita    #$AA
                beq     ct1_43
                jmp     ct_hit1
ct1_43:
                ldaa    car_save+44
                bita    #$0A
                beq     ct1_44
                jmp     ct_hit1
ct1_44:
                ldaa    car_save+45
                bita    #$AA
                beq     ct1_45
                jmp     ct_hit1
ct1_45:
                ldaa    car_save+46
                bita    #$AA
                beq     ct1_46
                jmp     ct_hit1
ct1_46:
                ldaa    car_save+47
                bita    #$0A
                beq     ct1_47
                jmp     ct_hit1
ct1_47:
                ldaa    car_save+48
                bita    #$AA
                beq     ct1_48
                jmp     ct_hit1
ct1_48:
                ldaa    car_save+49
                bita    #$AA
                beq     ct1_49
                jmp     ct_hit1
ct1_49:
                ldaa    car_save+50
                bita    #$0A
                beq     ct1_50
                jmp     ct_hit1
ct1_50:
                ldaa    car_save+51
                bita    #$AA
                beq     ct1_51
                jmp     ct_hit1
ct1_51:
                ldaa    car_save+52
                bita    #$AA
                beq     ct1_52
                jmp     ct_hit1
ct1_52:
                ldaa    car_save+53
                bita    #$0A
                beq     ct1_53
                jmp     ct_hit1
ct1_53:
                ldaa    car_save+54
                bita    #$AA
                beq     ct1_54
                jmp     ct_hit1
ct1_54:
                ldaa    car_save+55
                bita    #$AA
                beq     ct1_55
                jmp     ct_hit1
ct1_55:
                ldaa    car_save+56
                bita    #$2A
                beq     ct1_56
                jmp     ct_hit1
ct1_56:
                ldaa    car_save+57
                bita    #$AA
                beq     ct1_57
                jmp     ct_hit1
ct1_57:
                ldaa    car_save+58
                bita    #$AA
                beq     ct1_58
                jmp     ct_hit1
ct1_58:
                ldaa    car_save+59
                bita    #$80
                beq     ct1_59
                jmp     ct_hit1
ct1_59:
                ldaa    car_save+60
                bita    #$2A
                beq     ct1_60
                jmp     ct_hit1
ct1_60:
                ldaa    car_save+61
                bita    #$AA
                beq     ct1_61
                jmp     ct_hit1
ct1_61:
                ldaa    car_save+62
                bita    #$AA
                beq     ct1_62
                jmp     ct_hit1
ct1_62:
                ldaa    car_save+63
                bita    #$80
                beq     ct1_63
                jmp     ct_hit1
ct1_63:
                ldaa    car_save+64
                bita    #$2A
                beq     ct1_64
                jmp     ct_hit1
ct1_64:
                ldaa    car_save+65
                bita    #$AA
                beq     ct1_65
                jmp     ct_hit1
ct1_65:
                ldaa    car_save+66
                bita    #$AA
                beq     ct1_66
                jmp     ct_hit1
ct1_66:
                ldaa    car_save+67
                bita    #$80
                beq     ct1_67
                jmp     ct_hit1
ct1_67:
                ldaa    car_save+68
                bita    #$2A
                beq     ct1_68
                jmp     ct_hit1
ct1_68:
                ldaa    car_save+69
                bita    #$AA
                beq     ct1_69
                jmp     ct_hit1
ct1_69:
                ldaa    car_save+70
                bita    #$AA
                beq     ct1_70
                jmp     ct_hit1
ct1_70:
                ldaa    car_save+71
                bita    #$80
                beq     ct1_71
                jmp     ct_hit1
ct1_71:
                ldaa    car_save+72
                bita    #$02
                beq     ct1_72
                jmp     ct_hit1
ct1_72:
                ldaa    car_save+73
                bita    #$AA
                beq     ct1_73
                jmp     ct_hit1
ct1_73:
                ldaa    car_save+74
                bita    #$A8
                beq     ct1_74
                jmp     ct_hit1
ct1_74:
                ldaa    car_save+75
                bita    #$02
                beq     ct1_75
                jmp     ct_hit1
ct1_75:
                ldaa    car_save+76
                bita    #$AA
                beq     ct1_76
                jmp     ct_hit1
ct1_76:
                ldaa    car_save+77
                bita    #$A8
                beq     ct1_77
                jmp     ct_hit1
ct1_77:
                ldaa    car_save+78
                bita    #$02
                beq     ct1_78
                jmp     ct_hit1
ct1_78:
                ldaa    car_save+79
                bita    #$80
                beq     ct1_79
                jmp     ct_hit1
ct1_79:
                ldaa    car_save+80
                bita    #$28
                beq     ct1_80
                jmp     ct_hit1
ct1_80:
                ldaa    car_save+81
                bita    #$02
                beq     ct1_81
                jmp     ct_hit1
ct1_81:
                ldaa    car_save+82
                bita    #$80
                beq     ct1_82
                jmp     ct_hit1
ct1_82:
                ldaa    car_save+83
                bita    #$28
                beq     ct1_83
                jmp     ct_hit1
ct1_83:
                clra                    ; (Z: no crash)
                rts
ct_hit1:       ldaa    #1              ; (not Z: a crash)
                rts
car_d2:
                ldaa    1,x
                staa    car_save+0
                anda    #$C0
                oraa    #$35
                staa    1,x
                ldaa    2,x
                staa    car_save+1
                anda    #$03
                oraa    #$5C
                staa    2,x
                ldaa    33,x
                staa    car_save+2
                anda    #$C0
                oraa    #$35
                staa    33,x
                ldaa    34,x
                staa    car_save+3
                anda    #$03
                oraa    #$5C
                staa    34,x
                ldaa    65,x
                staa    car_save+4
                ldaa    #$55
                staa    65,x
                ldaa    66,x
                staa    car_save+5
                ldaa    #$55
                staa    66,x
                ldaa    97,x
                staa    car_save+6
                ldaa    #$55
                staa    97,x
                ldaa    98,x
                staa    car_save+7
                ldaa    #$55
                staa    98,x
                ldaa    128,x
                staa    car_save+8
                anda    #$FC
                oraa    #$01
                staa    128,x
                ldaa    129,x
                staa    car_save+9
                ldaa    #$6A
                staa    129,x
                ldaa    130,x
                staa    car_save+10
                ldaa    #$A9
                staa    130,x
                ldaa    131,x
                staa    car_save+11
                anda    #$3F
                oraa    #$40
                staa    131,x
                ldaa    160,x
                staa    car_save+12
                anda    #$FC
                oraa    #$01
                staa    160,x
                ldaa    161,x
                staa    car_save+13
                ldaa    #$6A
                staa    161,x
                ldaa    162,x
                staa    car_save+14
                ldaa    #$A9
                staa    162,x
                ldaa    163,x
                staa    car_save+15
                anda    #$3F
                oraa    #$40
                staa    163,x
                ldaa    192,x
                staa    car_save+16
                anda    #$FC
                oraa    #$01
                staa    192,x
                ldaa    193,x
                staa    car_save+17
                ldaa    #$6A
                staa    193,x
                ldaa    194,x
                staa    car_save+18
                ldaa    #$A9
                staa    194,x
                ldaa    195,x
                staa    car_save+19
                anda    #$3F
                oraa    #$40
                staa    195,x
                ldab    #224
                abx
                ldaa    0,x
                staa    car_save+20
                anda    #$FC
                oraa    #$01
                staa    0,x
                ldaa    1,x
                staa    car_save+21
                ldaa    #$6A
                staa    1,x
                ldaa    2,x
                staa    car_save+22
                ldaa    #$A9
                staa    2,x
                ldaa    3,x
                staa    car_save+23
                anda    #$3F
                oraa    #$40
                staa    3,x
                ldaa    32,x
                staa    car_save+24
                anda    #$F0
                oraa    #$0F
                staa    32,x
                ldaa    33,x
                staa    car_save+25
                ldaa    #$55
                staa    33,x
                ldaa    34,x
                staa    car_save+26
                ldaa    #$55
                staa    34,x
                ldaa    35,x
                staa    car_save+27
                anda    #$0F
                oraa    #$F0
                staa    35,x
                ldaa    64,x
                staa    car_save+28
                anda    #$F0
                oraa    #$0F
                staa    64,x
                ldaa    65,x
                staa    car_save+29
                ldaa    #$55
                staa    65,x
                ldaa    66,x
                staa    car_save+30
                ldaa    #$55
                staa    66,x
                ldaa    67,x
                staa    car_save+31
                anda    #$0F
                oraa    #$F0
                staa    67,x
                ldaa    96,x
                staa    car_save+32
                anda    #$F0
                oraa    #$0F
                staa    96,x
                ldaa    97,x
                staa    car_save+33
                ldaa    #$55
                staa    97,x
                ldaa    98,x
                staa    car_save+34
                ldaa    #$55
                staa    98,x
                ldaa    99,x
                staa    car_save+35
                anda    #$0F
                oraa    #$F0
                staa    99,x
                ldaa    128,x
                staa    car_save+36
                anda    #$F0
                oraa    #$0F
                staa    128,x
                ldaa    129,x
                staa    car_save+37
                ldaa    #$55
                staa    129,x
                ldaa    130,x
                staa    car_save+38
                ldaa    #$55
                staa    130,x
                ldaa    131,x
                staa    car_save+39
                anda    #$0F
                oraa    #$F0
                staa    131,x
                ldaa    160,x
                staa    car_save+40
                anda    #$FC
                oraa    #$01
                staa    160,x
                ldaa    161,x
                staa    car_save+41
                ldaa    #$55
                staa    161,x
                ldaa    162,x
                staa    car_save+42
                ldaa    #$55
                staa    162,x
                ldaa    163,x
                staa    car_save+43
                anda    #$3F
                oraa    #$40
                staa    163,x
                ldaa    192,x
                staa    car_save+44
                anda    #$FC
                oraa    #$01
                staa    192,x
                ldaa    193,x
                staa    car_save+45
                ldaa    #$55
                staa    193,x
                ldaa    194,x
                staa    car_save+46
                ldaa    #$55
                staa    194,x
                ldaa    195,x
                staa    car_save+47
                anda    #$3F
                oraa    #$40
                staa    195,x
                ldab    #224
                abx
                ldaa    0,x
                staa    car_save+48
                anda    #$FC
                oraa    #$01
                staa    0,x
                ldaa    1,x
                staa    car_save+49
                ldaa    #$55
                staa    1,x
                ldaa    2,x
                staa    car_save+50
                ldaa    #$55
                staa    2,x
                ldaa    3,x
                staa    car_save+51
                anda    #$3F
                oraa    #$40
                staa    3,x
                ldaa    32,x
                staa    car_save+52
                anda    #$FC
                oraa    #$01
                staa    32,x
                ldaa    33,x
                staa    car_save+53
                ldaa    #$55
                staa    33,x
                ldaa    34,x
                staa    car_save+54
                ldaa    #$55
                staa    34,x
                ldaa    35,x
                staa    car_save+55
                anda    #$3F
                oraa    #$40
                staa    35,x
                ldaa    64,x
                staa    car_save+56
                anda    #$FC
                oraa    #$01
                staa    64,x
                ldaa    65,x
                staa    car_save+57
                ldaa    #$6A
                staa    65,x
                ldaa    66,x
                staa    car_save+58
                ldaa    #$A9
                staa    66,x
                ldaa    67,x
                staa    car_save+59
                anda    #$3F
                oraa    #$40
                staa    67,x
                ldaa    96,x
                staa    car_save+60
                anda    #$FC
                oraa    #$01
                staa    96,x
                ldaa    97,x
                staa    car_save+61
                ldaa    #$6A
                staa    97,x
                ldaa    98,x
                staa    car_save+62
                ldaa    #$A9
                staa    98,x
                ldaa    99,x
                staa    car_save+63
                anda    #$3F
                oraa    #$40
                staa    99,x
                ldaa    128,x
                staa    car_save+64
                anda    #$F0
                oraa    #$0F
                staa    128,x
                ldaa    129,x
                staa    car_save+65
                ldaa    #$55
                staa    129,x
                ldaa    130,x
                staa    car_save+66
                ldaa    #$55
                staa    130,x
                ldaa    131,x
                staa    car_save+67
                anda    #$0F
                oraa    #$F0
                staa    131,x
                ldaa    160,x
                staa    car_save+68
                anda    #$F0
                oraa    #$0F
                staa    160,x
                ldaa    161,x
                staa    car_save+69
                ldaa    #$55
                staa    161,x
                ldaa    162,x
                staa    car_save+70
                ldaa    #$55
                staa    162,x
                ldaa    163,x
                staa    car_save+71
                anda    #$0F
                oraa    #$F0
                staa    163,x
                ldaa    192,x
                staa    car_save+72
                anda    #$F0
                oraa    #$0F
                staa    192,x
                ldaa    193,x
                staa    car_save+73
                ldaa    #$55
                staa    193,x
                ldaa    194,x
                staa    car_save+74
                ldaa    #$55
                staa    194,x
                ldaa    195,x
                staa    car_save+75
                anda    #$0F
                oraa    #$F0
                staa    195,x
                ldab    #224
                abx
                ldaa    0,x
                staa    car_save+76
                anda    #$F0
                oraa    #$0F
                staa    0,x
                ldaa    1,x
                staa    car_save+77
                ldaa    #$55
                staa    1,x
                ldaa    2,x
                staa    car_save+78
                ldaa    #$55
                staa    2,x
                ldaa    3,x
                staa    car_save+79
                anda    #$0F
                oraa    #$F0
                staa    3,x
                ldaa    33,x
                staa    car_save+80
                ldaa    #$55
                staa    33,x
                ldaa    34,x
                staa    car_save+81
                ldaa    #$55
                staa    34,x
                ldaa    65,x
                staa    car_save+82
                ldaa    #$55
                staa    65,x
                ldaa    66,x
                staa    car_save+83
                ldaa    #$55
                staa    66,x
                ldaa    97,x
                staa    car_save+84
                anda    #$0F
                oraa    #$F0
                staa    97,x
                ldaa    98,x
                staa    car_save+85
                anda    #$F0
                oraa    #$0F
                staa    98,x
                ldaa    129,x
                staa    car_save+86
                anda    #$0F
                oraa    #$F0
                staa    129,x
                ldaa    130,x
                staa    car_save+87
                anda    #$F0
                oraa    #$0F
                staa    130,x
                rts
car_e2:
                ldaa    car_save+0
                staa    1,x
                ldaa    car_save+1
                staa    2,x
                ldaa    car_save+2
                staa    33,x
                ldaa    car_save+3
                staa    34,x
                ldaa    car_save+4
                staa    65,x
                ldaa    car_save+5
                staa    66,x
                ldaa    car_save+6
                staa    97,x
                ldaa    car_save+7
                staa    98,x
                ldaa    car_save+8
                staa    128,x
                ldaa    car_save+9
                staa    129,x
                ldaa    car_save+10
                staa    130,x
                ldaa    car_save+11
                staa    131,x
                ldaa    car_save+12
                staa    160,x
                ldaa    car_save+13
                staa    161,x
                ldaa    car_save+14
                staa    162,x
                ldaa    car_save+15
                staa    163,x
                ldaa    car_save+16
                staa    192,x
                ldaa    car_save+17
                staa    193,x
                ldaa    car_save+18
                staa    194,x
                ldaa    car_save+19
                staa    195,x
                ldab    #224
                abx
                ldaa    car_save+20
                staa    0,x
                ldaa    car_save+21
                staa    1,x
                ldaa    car_save+22
                staa    2,x
                ldaa    car_save+23
                staa    3,x
                ldaa    car_save+24
                staa    32,x
                ldaa    car_save+25
                staa    33,x
                ldaa    car_save+26
                staa    34,x
                ldaa    car_save+27
                staa    35,x
                ldaa    car_save+28
                staa    64,x
                ldaa    car_save+29
                staa    65,x
                ldaa    car_save+30
                staa    66,x
                ldaa    car_save+31
                staa    67,x
                ldaa    car_save+32
                staa    96,x
                ldaa    car_save+33
                staa    97,x
                ldaa    car_save+34
                staa    98,x
                ldaa    car_save+35
                staa    99,x
                ldaa    car_save+36
                staa    128,x
                ldaa    car_save+37
                staa    129,x
                ldaa    car_save+38
                staa    130,x
                ldaa    car_save+39
                staa    131,x
                ldaa    car_save+40
                staa    160,x
                ldaa    car_save+41
                staa    161,x
                ldaa    car_save+42
                staa    162,x
                ldaa    car_save+43
                staa    163,x
                ldaa    car_save+44
                staa    192,x
                ldaa    car_save+45
                staa    193,x
                ldaa    car_save+46
                staa    194,x
                ldaa    car_save+47
                staa    195,x
                ldab    #224
                abx
                ldaa    car_save+48
                staa    0,x
                ldaa    car_save+49
                staa    1,x
                ldaa    car_save+50
                staa    2,x
                ldaa    car_save+51
                staa    3,x
                ldaa    car_save+52
                staa    32,x
                ldaa    car_save+53
                staa    33,x
                ldaa    car_save+54
                staa    34,x
                ldaa    car_save+55
                staa    35,x
                ldaa    car_save+56
                staa    64,x
                ldaa    car_save+57
                staa    65,x
                ldaa    car_save+58
                staa    66,x
                ldaa    car_save+59
                staa    67,x
                ldaa    car_save+60
                staa    96,x
                ldaa    car_save+61
                staa    97,x
                ldaa    car_save+62
                staa    98,x
                ldaa    car_save+63
                staa    99,x
                ldaa    car_save+64
                staa    128,x
                ldaa    car_save+65
                staa    129,x
                ldaa    car_save+66
                staa    130,x
                ldaa    car_save+67
                staa    131,x
                ldaa    car_save+68
                staa    160,x
                ldaa    car_save+69
                staa    161,x
                ldaa    car_save+70
                staa    162,x
                ldaa    car_save+71
                staa    163,x
                ldaa    car_save+72
                staa    192,x
                ldaa    car_save+73
                staa    193,x
                ldaa    car_save+74
                staa    194,x
                ldaa    car_save+75
                staa    195,x
                ldab    #224
                abx
                ldaa    car_save+76
                staa    0,x
                ldaa    car_save+77
                staa    1,x
                ldaa    car_save+78
                staa    2,x
                ldaa    car_save+79
                staa    3,x
                ldaa    car_save+80
                staa    33,x
                ldaa    car_save+81
                staa    34,x
                ldaa    car_save+82
                staa    65,x
                ldaa    car_save+83
                staa    66,x
                ldaa    car_save+84
                staa    97,x
                ldaa    car_save+85
                staa    98,x
                ldaa    car_save+86
                staa    129,x
                ldaa    car_save+87
                staa    130,x
                rts
car_t2:
                ldaa    car_save+0
                bita    #$2A
                beq     ct2_0
                jmp     ct_hit2
ct2_0:
                ldaa    car_save+1
                bita    #$A8
                beq     ct2_1
                jmp     ct_hit2
ct2_1:
                ldaa    car_save+2
                bita    #$2A
                beq     ct2_2
                jmp     ct_hit2
ct2_2:
                ldaa    car_save+3
                bita    #$A8
                beq     ct2_3
                jmp     ct_hit2
ct2_3:
                ldaa    car_save+4
                bita    #$AA
                beq     ct2_4
                jmp     ct_hit2
ct2_4:
                ldaa    car_save+5
                bita    #$AA
                beq     ct2_5
                jmp     ct_hit2
ct2_5:
                ldaa    car_save+6
                bita    #$AA
                beq     ct2_6
                jmp     ct_hit2
ct2_6:
                ldaa    car_save+7
                bita    #$AA
                beq     ct2_7
                jmp     ct_hit2
ct2_7:
                ldaa    car_save+8
                bita    #$02
                beq     ct2_8
                jmp     ct_hit2
ct2_8:
                ldaa    car_save+9
                bita    #$AA
                beq     ct2_9
                jmp     ct_hit2
ct2_9:
                ldaa    car_save+10
                bita    #$AA
                beq     ct2_10
                jmp     ct_hit2
ct2_10:
                ldaa    car_save+11
                bita    #$80
                beq     ct2_11
                jmp     ct_hit2
ct2_11:
                ldaa    car_save+12
                bita    #$02
                beq     ct2_12
                jmp     ct_hit2
ct2_12:
                ldaa    car_save+13
                bita    #$AA
                beq     ct2_13
                jmp     ct_hit2
ct2_13:
                ldaa    car_save+14
                bita    #$AA
                beq     ct2_14
                jmp     ct_hit2
ct2_14:
                ldaa    car_save+15
                bita    #$80
                beq     ct2_15
                jmp     ct_hit2
ct2_15:
                ldaa    car_save+16
                bita    #$02
                beq     ct2_16
                jmp     ct_hit2
ct2_16:
                ldaa    car_save+17
                bita    #$AA
                beq     ct2_17
                jmp     ct_hit2
ct2_17:
                ldaa    car_save+18
                bita    #$AA
                beq     ct2_18
                jmp     ct_hit2
ct2_18:
                ldaa    car_save+19
                bita    #$80
                beq     ct2_19
                jmp     ct_hit2
ct2_19:
                ldaa    car_save+20
                bita    #$02
                beq     ct2_20
                jmp     ct_hit2
ct2_20:
                ldaa    car_save+21
                bita    #$AA
                beq     ct2_21
                jmp     ct_hit2
ct2_21:
                ldaa    car_save+22
                bita    #$AA
                beq     ct2_22
                jmp     ct_hit2
ct2_22:
                ldaa    car_save+23
                bita    #$80
                beq     ct2_23
                jmp     ct_hit2
ct2_23:
                ldaa    car_save+24
                bita    #$0A
                beq     ct2_24
                jmp     ct_hit2
ct2_24:
                ldaa    car_save+25
                bita    #$AA
                beq     ct2_25
                jmp     ct_hit2
ct2_25:
                ldaa    car_save+26
                bita    #$AA
                beq     ct2_26
                jmp     ct_hit2
ct2_26:
                ldaa    car_save+27
                bita    #$A0
                beq     ct2_27
                jmp     ct_hit2
ct2_27:
                ldaa    car_save+28
                bita    #$0A
                beq     ct2_28
                jmp     ct_hit2
ct2_28:
                ldaa    car_save+29
                bita    #$AA
                beq     ct2_29
                jmp     ct_hit2
ct2_29:
                ldaa    car_save+30
                bita    #$AA
                beq     ct2_30
                jmp     ct_hit2
ct2_30:
                ldaa    car_save+31
                bita    #$A0
                beq     ct2_31
                jmp     ct_hit2
ct2_31:
                ldaa    car_save+32
                bita    #$0A
                beq     ct2_32
                jmp     ct_hit2
ct2_32:
                ldaa    car_save+33
                bita    #$AA
                beq     ct2_33
                jmp     ct_hit2
ct2_33:
                ldaa    car_save+34
                bita    #$AA
                beq     ct2_34
                jmp     ct_hit2
ct2_34:
                ldaa    car_save+35
                bita    #$A0
                beq     ct2_35
                jmp     ct_hit2
ct2_35:
                ldaa    car_save+36
                bita    #$0A
                beq     ct2_36
                jmp     ct_hit2
ct2_36:
                ldaa    car_save+37
                bita    #$AA
                beq     ct2_37
                jmp     ct_hit2
ct2_37:
                ldaa    car_save+38
                bita    #$AA
                beq     ct2_38
                jmp     ct_hit2
ct2_38:
                ldaa    car_save+39
                bita    #$A0
                beq     ct2_39
                jmp     ct_hit2
ct2_39:
                ldaa    car_save+40
                bita    #$02
                beq     ct2_40
                jmp     ct_hit2
ct2_40:
                ldaa    car_save+41
                bita    #$AA
                beq     ct2_41
                jmp     ct_hit2
ct2_41:
                ldaa    car_save+42
                bita    #$AA
                beq     ct2_42
                jmp     ct_hit2
ct2_42:
                ldaa    car_save+43
                bita    #$80
                beq     ct2_43
                jmp     ct_hit2
ct2_43:
                ldaa    car_save+44
                bita    #$02
                beq     ct2_44
                jmp     ct_hit2
ct2_44:
                ldaa    car_save+45
                bita    #$AA
                beq     ct2_45
                jmp     ct_hit2
ct2_45:
                ldaa    car_save+46
                bita    #$AA
                beq     ct2_46
                jmp     ct_hit2
ct2_46:
                ldaa    car_save+47
                bita    #$80
                beq     ct2_47
                jmp     ct_hit2
ct2_47:
                ldaa    car_save+48
                bita    #$02
                beq     ct2_48
                jmp     ct_hit2
ct2_48:
                ldaa    car_save+49
                bita    #$AA
                beq     ct2_49
                jmp     ct_hit2
ct2_49:
                ldaa    car_save+50
                bita    #$AA
                beq     ct2_50
                jmp     ct_hit2
ct2_50:
                ldaa    car_save+51
                bita    #$80
                beq     ct2_51
                jmp     ct_hit2
ct2_51:
                ldaa    car_save+52
                bita    #$02
                beq     ct2_52
                jmp     ct_hit2
ct2_52:
                ldaa    car_save+53
                bita    #$AA
                beq     ct2_53
                jmp     ct_hit2
ct2_53:
                ldaa    car_save+54
                bita    #$AA
                beq     ct2_54
                jmp     ct_hit2
ct2_54:
                ldaa    car_save+55
                bita    #$80
                beq     ct2_55
                jmp     ct_hit2
ct2_55:
                ldaa    car_save+56
                bita    #$02
                beq     ct2_56
                jmp     ct_hit2
ct2_56:
                ldaa    car_save+57
                bita    #$AA
                beq     ct2_57
                jmp     ct_hit2
ct2_57:
                ldaa    car_save+58
                bita    #$AA
                beq     ct2_58
                jmp     ct_hit2
ct2_58:
                ldaa    car_save+59
                bita    #$80
                beq     ct2_59
                jmp     ct_hit2
ct2_59:
                ldaa    car_save+60
                bita    #$02
                beq     ct2_60
                jmp     ct_hit2
ct2_60:
                ldaa    car_save+61
                bita    #$AA
                beq     ct2_61
                jmp     ct_hit2
ct2_61:
                ldaa    car_save+62
                bita    #$AA
                beq     ct2_62
                jmp     ct_hit2
ct2_62:
                ldaa    car_save+63
                bita    #$80
                beq     ct2_63
                jmp     ct_hit2
ct2_63:
                ldaa    car_save+64
                bita    #$0A
                beq     ct2_64
                jmp     ct_hit2
ct2_64:
                ldaa    car_save+65
                bita    #$AA
                beq     ct2_65
                jmp     ct_hit2
ct2_65:
                ldaa    car_save+66
                bita    #$AA
                beq     ct2_66
                jmp     ct_hit2
ct2_66:
                ldaa    car_save+67
                bita    #$A0
                beq     ct2_67
                jmp     ct_hit2
ct2_67:
                ldaa    car_save+68
                bita    #$0A
                beq     ct2_68
                jmp     ct_hit2
ct2_68:
                ldaa    car_save+69
                bita    #$AA
                beq     ct2_69
                jmp     ct_hit2
ct2_69:
                ldaa    car_save+70
                bita    #$AA
                beq     ct2_70
                jmp     ct_hit2
ct2_70:
                ldaa    car_save+71
                bita    #$A0
                beq     ct2_71
                jmp     ct_hit2
ct2_71:
                ldaa    car_save+72
                bita    #$0A
                beq     ct2_72
                jmp     ct_hit2
ct2_72:
                ldaa    car_save+73
                bita    #$AA
                beq     ct2_73
                jmp     ct_hit2
ct2_73:
                ldaa    car_save+74
                bita    #$AA
                beq     ct2_74
                jmp     ct_hit2
ct2_74:
                ldaa    car_save+75
                bita    #$A0
                beq     ct2_75
                jmp     ct_hit2
ct2_75:
                ldaa    car_save+76
                bita    #$0A
                beq     ct2_76
                jmp     ct_hit2
ct2_76:
                ldaa    car_save+77
                bita    #$AA
                beq     ct2_77
                jmp     ct_hit2
ct2_77:
                ldaa    car_save+78
                bita    #$AA
                beq     ct2_78
                jmp     ct_hit2
ct2_78:
                ldaa    car_save+79
                bita    #$A0
                beq     ct2_79
                jmp     ct_hit2
ct2_79:
                ldaa    car_save+80
                bita    #$AA
                beq     ct2_80
                jmp     ct_hit2
ct2_80:
                ldaa    car_save+81
                bita    #$AA
                beq     ct2_81
                jmp     ct_hit2
ct2_81:
                ldaa    car_save+82
                bita    #$AA
                beq     ct2_82
                jmp     ct_hit2
ct2_82:
                ldaa    car_save+83
                bita    #$AA
                beq     ct2_83
                jmp     ct_hit2
ct2_83:
                ldaa    car_save+84
                bita    #$A0
                beq     ct2_84
                jmp     ct_hit2
ct2_84:
                ldaa    car_save+85
                bita    #$0A
                beq     ct2_85
                jmp     ct_hit2
ct2_85:
                ldaa    car_save+86
                bita    #$A0
                beq     ct2_86
                jmp     ct_hit2
ct2_86:
                ldaa    car_save+87
                bita    #$0A
                beq     ct2_87
                jmp     ct_hit2
ct2_87:
                clra                    ; (Z: no crash)
                rts
ct_hit2:       ldaa    #1              ; (not Z: a crash)
                rts
car_d3:
                ldaa    1,x
                staa    car_save+0
                anda    #$F0
                oraa    #$0D
                staa    1,x
                ldaa    2,x
                staa    car_save+1
                ldaa    #$57
                staa    2,x
                ldaa    33,x
                staa    car_save+2
                anda    #$F0
                oraa    #$0D
                staa    33,x
                ldaa    34,x
                staa    car_save+3
                ldaa    #$57
                staa    34,x
                ldaa    65,x
                staa    car_save+4
                anda    #$C0
                oraa    #$15
                staa    65,x
                ldaa    66,x
                staa    car_save+5
                ldaa    #$55
                staa    66,x
                ldaa    67,x
                staa    car_save+6
                anda    #$3F
                oraa    #$40
                staa    67,x
                ldaa    97,x
                staa    car_save+7
                anda    #$C0
                oraa    #$15
                staa    97,x
                ldaa    98,x
                staa    car_save+8
                ldaa    #$55
                staa    98,x
                ldaa    99,x
                staa    car_save+9
                anda    #$3F
                oraa    #$40
                staa    99,x
                ldaa    129,x
                staa    car_save+10
                ldaa    #$5A
                staa    129,x
                ldaa    130,x
                staa    car_save+11
                ldaa    #$AA
                staa    130,x
                ldaa    131,x
                staa    car_save+12
                anda    #$0F
                oraa    #$50
                staa    131,x
                ldaa    161,x
                staa    car_save+13
                ldaa    #$5A
                staa    161,x
                ldaa    162,x
                staa    car_save+14
                ldaa    #$AA
                staa    162,x
                ldaa    163,x
                staa    car_save+15
                anda    #$0F
                oraa    #$50
                staa    163,x
                ldaa    193,x
                staa    car_save+16
                ldaa    #$5A
                staa    193,x
                ldaa    194,x
                staa    car_save+17
                ldaa    #$AA
                staa    194,x
                ldaa    195,x
                staa    car_save+18
                anda    #$0F
                oraa    #$50
                staa    195,x
                ldab    #224
                abx
                ldaa    1,x
                staa    car_save+19
                ldaa    #$5A
                staa    1,x
                ldaa    2,x
                staa    car_save+20
                ldaa    #$AA
                staa    2,x
                ldaa    3,x
                staa    car_save+21
                anda    #$0F
                oraa    #$50
                staa    3,x
                ldaa    32,x
                staa    car_save+22
                anda    #$FC
                oraa    #$03
                staa    32,x
                ldaa    33,x
                staa    car_save+23
                ldaa    #$D5
                staa    33,x
                ldaa    34,x
                staa    car_save+24
                ldaa    #$55
                staa    34,x
                ldaa    35,x
                staa    car_save+25
                anda    #$03
                oraa    #$7C
                staa    35,x
                ldaa    64,x
                staa    car_save+26
                anda    #$FC
                oraa    #$03
                staa    64,x
                ldaa    65,x
                staa    car_save+27
                ldaa    #$D5
                staa    65,x
                ldaa    66,x
                staa    car_save+28
                ldaa    #$55
                staa    66,x
                ldaa    67,x
                staa    car_save+29
                anda    #$03
                oraa    #$7C
                staa    67,x
                ldaa    96,x
                staa    car_save+30
                anda    #$FC
                oraa    #$03
                staa    96,x
                ldaa    97,x
                staa    car_save+31
                ldaa    #$D5
                staa    97,x
                ldaa    98,x
                staa    car_save+32
                ldaa    #$55
                staa    98,x
                ldaa    99,x
                staa    car_save+33
                anda    #$03
                oraa    #$7C
                staa    99,x
                ldaa    128,x
                staa    car_save+34
                anda    #$FC
                oraa    #$03
                staa    128,x
                ldaa    129,x
                staa    car_save+35
                ldaa    #$D5
                staa    129,x
                ldaa    130,x
                staa    car_save+36
                ldaa    #$55
                staa    130,x
                ldaa    131,x
                staa    car_save+37
                anda    #$03
                oraa    #$7C
                staa    131,x
                ldaa    161,x
                staa    car_save+38
                ldaa    #$55
                staa    161,x
                ldaa    162,x
                staa    car_save+39
                ldaa    #$55
                staa    162,x
                ldaa    163,x
                staa    car_save+40
                anda    #$0F
                oraa    #$50
                staa    163,x
                ldaa    193,x
                staa    car_save+41
                ldaa    #$55
                staa    193,x
                ldaa    194,x
                staa    car_save+42
                ldaa    #$55
                staa    194,x
                ldaa    195,x
                staa    car_save+43
                anda    #$0F
                oraa    #$50
                staa    195,x
                ldab    #224
                abx
                ldaa    1,x
                staa    car_save+44
                ldaa    #$55
                staa    1,x
                ldaa    2,x
                staa    car_save+45
                ldaa    #$55
                staa    2,x
                ldaa    3,x
                staa    car_save+46
                anda    #$0F
                oraa    #$50
                staa    3,x
                ldaa    33,x
                staa    car_save+47
                ldaa    #$55
                staa    33,x
                ldaa    34,x
                staa    car_save+48
                ldaa    #$55
                staa    34,x
                ldaa    35,x
                staa    car_save+49
                anda    #$0F
                oraa    #$50
                staa    35,x
                ldaa    65,x
                staa    car_save+50
                ldaa    #$5A
                staa    65,x
                ldaa    66,x
                staa    car_save+51
                ldaa    #$AA
                staa    66,x
                ldaa    67,x
                staa    car_save+52
                anda    #$0F
                oraa    #$50
                staa    67,x
                ldaa    97,x
                staa    car_save+53
                ldaa    #$5A
                staa    97,x
                ldaa    98,x
                staa    car_save+54
                ldaa    #$AA
                staa    98,x
                ldaa    99,x
                staa    car_save+55
                anda    #$0F
                oraa    #$50
                staa    99,x
                ldaa    128,x
                staa    car_save+56
                anda    #$FC
                oraa    #$03
                staa    128,x
                ldaa    129,x
                staa    car_save+57
                ldaa    #$D5
                staa    129,x
                ldaa    130,x
                staa    car_save+58
                ldaa    #$55
                staa    130,x
                ldaa    131,x
                staa    car_save+59
                anda    #$03
                oraa    #$7C
                staa    131,x
                ldaa    160,x
                staa    car_save+60
                anda    #$FC
                oraa    #$03
                staa    160,x
                ldaa    161,x
                staa    car_save+61
                ldaa    #$D5
                staa    161,x
                ldaa    162,x
                staa    car_save+62
                ldaa    #$55
                staa    162,x
                ldaa    163,x
                staa    car_save+63
                anda    #$03
                oraa    #$7C
                staa    163,x
                ldaa    192,x
                staa    car_save+64
                anda    #$FC
                oraa    #$03
                staa    192,x
                ldaa    193,x
                staa    car_save+65
                ldaa    #$D5
                staa    193,x
                ldaa    194,x
                staa    car_save+66
                ldaa    #$55
                staa    194,x
                ldaa    195,x
                staa    car_save+67
                anda    #$03
                oraa    #$7C
                staa    195,x
                ldab    #224
                abx
                ldaa    0,x
                staa    car_save+68
                anda    #$FC
                oraa    #$03
                staa    0,x
                ldaa    1,x
                staa    car_save+69
                ldaa    #$D5
                staa    1,x
                ldaa    2,x
                staa    car_save+70
                ldaa    #$55
                staa    2,x
                ldaa    3,x
                staa    car_save+71
                anda    #$03
                oraa    #$7C
                staa    3,x
                ldaa    33,x
                staa    car_save+72
                anda    #$C0
                oraa    #$15
                staa    33,x
                ldaa    34,x
                staa    car_save+73
                ldaa    #$55
                staa    34,x
                ldaa    35,x
                staa    car_save+74
                anda    #$3F
                oraa    #$40
                staa    35,x
                ldaa    65,x
                staa    car_save+75
                anda    #$C0
                oraa    #$15
                staa    65,x
                ldaa    66,x
                staa    car_save+76
                ldaa    #$55
                staa    66,x
                ldaa    67,x
                staa    car_save+77
                anda    #$3F
                oraa    #$40
                staa    67,x
                ldaa    97,x
                staa    car_save+78
                anda    #$C3
                oraa    #$3C
                staa    97,x
                ldaa    98,x
                staa    car_save+79
                anda    #$FC
                oraa    #$03
                staa    98,x
                ldaa    99,x
                staa    car_save+80
                anda    #$3F
                oraa    #$C0
                staa    99,x
                ldaa    129,x
                staa    car_save+81
                anda    #$C3
                oraa    #$3C
                staa    129,x
                ldaa    130,x
                staa    car_save+82
                anda    #$FC
                oraa    #$03
                staa    130,x
                ldaa    131,x
                staa    car_save+83
                anda    #$3F
                oraa    #$C0
                staa    131,x
                rts
car_e3:
                ldaa    car_save+0
                staa    1,x
                ldaa    car_save+1
                staa    2,x
                ldaa    car_save+2
                staa    33,x
                ldaa    car_save+3
                staa    34,x
                ldaa    car_save+4
                staa    65,x
                ldaa    car_save+5
                staa    66,x
                ldaa    car_save+6
                staa    67,x
                ldaa    car_save+7
                staa    97,x
                ldaa    car_save+8
                staa    98,x
                ldaa    car_save+9
                staa    99,x
                ldaa    car_save+10
                staa    129,x
                ldaa    car_save+11
                staa    130,x
                ldaa    car_save+12
                staa    131,x
                ldaa    car_save+13
                staa    161,x
                ldaa    car_save+14
                staa    162,x
                ldaa    car_save+15
                staa    163,x
                ldaa    car_save+16
                staa    193,x
                ldaa    car_save+17
                staa    194,x
                ldaa    car_save+18
                staa    195,x
                ldab    #224
                abx
                ldaa    car_save+19
                staa    1,x
                ldaa    car_save+20
                staa    2,x
                ldaa    car_save+21
                staa    3,x
                ldaa    car_save+22
                staa    32,x
                ldaa    car_save+23
                staa    33,x
                ldaa    car_save+24
                staa    34,x
                ldaa    car_save+25
                staa    35,x
                ldaa    car_save+26
                staa    64,x
                ldaa    car_save+27
                staa    65,x
                ldaa    car_save+28
                staa    66,x
                ldaa    car_save+29
                staa    67,x
                ldaa    car_save+30
                staa    96,x
                ldaa    car_save+31
                staa    97,x
                ldaa    car_save+32
                staa    98,x
                ldaa    car_save+33
                staa    99,x
                ldaa    car_save+34
                staa    128,x
                ldaa    car_save+35
                staa    129,x
                ldaa    car_save+36
                staa    130,x
                ldaa    car_save+37
                staa    131,x
                ldaa    car_save+38
                staa    161,x
                ldaa    car_save+39
                staa    162,x
                ldaa    car_save+40
                staa    163,x
                ldaa    car_save+41
                staa    193,x
                ldaa    car_save+42
                staa    194,x
                ldaa    car_save+43
                staa    195,x
                ldab    #224
                abx
                ldaa    car_save+44
                staa    1,x
                ldaa    car_save+45
                staa    2,x
                ldaa    car_save+46
                staa    3,x
                ldaa    car_save+47
                staa    33,x
                ldaa    car_save+48
                staa    34,x
                ldaa    car_save+49
                staa    35,x
                ldaa    car_save+50
                staa    65,x
                ldaa    car_save+51
                staa    66,x
                ldaa    car_save+52
                staa    67,x
                ldaa    car_save+53
                staa    97,x
                ldaa    car_save+54
                staa    98,x
                ldaa    car_save+55
                staa    99,x
                ldaa    car_save+56
                staa    128,x
                ldaa    car_save+57
                staa    129,x
                ldaa    car_save+58
                staa    130,x
                ldaa    car_save+59
                staa    131,x
                ldaa    car_save+60
                staa    160,x
                ldaa    car_save+61
                staa    161,x
                ldaa    car_save+62
                staa    162,x
                ldaa    car_save+63
                staa    163,x
                ldaa    car_save+64
                staa    192,x
                ldaa    car_save+65
                staa    193,x
                ldaa    car_save+66
                staa    194,x
                ldaa    car_save+67
                staa    195,x
                ldab    #224
                abx
                ldaa    car_save+68
                staa    0,x
                ldaa    car_save+69
                staa    1,x
                ldaa    car_save+70
                staa    2,x
                ldaa    car_save+71
                staa    3,x
                ldaa    car_save+72
                staa    33,x
                ldaa    car_save+73
                staa    34,x
                ldaa    car_save+74
                staa    35,x
                ldaa    car_save+75
                staa    65,x
                ldaa    car_save+76
                staa    66,x
                ldaa    car_save+77
                staa    67,x
                ldaa    car_save+78
                staa    97,x
                ldaa    car_save+79
                staa    98,x
                ldaa    car_save+80
                staa    99,x
                ldaa    car_save+81
                staa    129,x
                ldaa    car_save+82
                staa    130,x
                ldaa    car_save+83
                staa    131,x
                rts
car_t3:
                ldaa    car_save+0
                bita    #$0A
                beq     ct3_0
                jmp     ct_hit3
ct3_0:
                ldaa    car_save+1
                bita    #$AA
                beq     ct3_1
                jmp     ct_hit3
ct3_1:
                ldaa    car_save+2
                bita    #$0A
                beq     ct3_2
                jmp     ct_hit3
ct3_2:
                ldaa    car_save+3
                bita    #$AA
                beq     ct3_3
                jmp     ct_hit3
ct3_3:
                ldaa    car_save+4
                bita    #$2A
                beq     ct3_4
                jmp     ct_hit3
ct3_4:
                ldaa    car_save+5
                bita    #$AA
                beq     ct3_5
                jmp     ct_hit3
ct3_5:
                ldaa    car_save+6
                bita    #$80
                beq     ct3_6
                jmp     ct_hit3
ct3_6:
                ldaa    car_save+7
                bita    #$2A
                beq     ct3_7
                jmp     ct_hit3
ct3_7:
                ldaa    car_save+8
                bita    #$AA
                beq     ct3_8
                jmp     ct_hit3
ct3_8:
                ldaa    car_save+9
                bita    #$80
                beq     ct3_9
                jmp     ct_hit3
ct3_9:
                ldaa    car_save+10
                bita    #$AA
                beq     ct3_10
                jmp     ct_hit3
ct3_10:
                ldaa    car_save+11
                bita    #$AA
                beq     ct3_11
                jmp     ct_hit3
ct3_11:
                ldaa    car_save+12
                bita    #$A0
                beq     ct3_12
                jmp     ct_hit3
ct3_12:
                ldaa    car_save+13
                bita    #$AA
                beq     ct3_13
                jmp     ct_hit3
ct3_13:
                ldaa    car_save+14
                bita    #$AA
                beq     ct3_14
                jmp     ct_hit3
ct3_14:
                ldaa    car_save+15
                bita    #$A0
                beq     ct3_15
                jmp     ct_hit3
ct3_15:
                ldaa    car_save+16
                bita    #$AA
                beq     ct3_16
                jmp     ct_hit3
ct3_16:
                ldaa    car_save+17
                bita    #$AA
                beq     ct3_17
                jmp     ct_hit3
ct3_17:
                ldaa    car_save+18
                bita    #$A0
                beq     ct3_18
                jmp     ct_hit3
ct3_18:
                ldaa    car_save+19
                bita    #$AA
                beq     ct3_19
                jmp     ct_hit3
ct3_19:
                ldaa    car_save+20
                bita    #$AA
                beq     ct3_20
                jmp     ct_hit3
ct3_20:
                ldaa    car_save+21
                bita    #$A0
                beq     ct3_21
                jmp     ct_hit3
ct3_21:
                ldaa    car_save+22
                bita    #$02
                beq     ct3_22
                jmp     ct_hit3
ct3_22:
                ldaa    car_save+23
                bita    #$AA
                beq     ct3_23
                jmp     ct_hit3
ct3_23:
                ldaa    car_save+24
                bita    #$AA
                beq     ct3_24
                jmp     ct_hit3
ct3_24:
                ldaa    car_save+25
                bita    #$A8
                beq     ct3_25
                jmp     ct_hit3
ct3_25:
                ldaa    car_save+26
                bita    #$02
                beq     ct3_26
                jmp     ct_hit3
ct3_26:
                ldaa    car_save+27
                bita    #$AA
                beq     ct3_27
                jmp     ct_hit3
ct3_27:
                ldaa    car_save+28
                bita    #$AA
                beq     ct3_28
                jmp     ct_hit3
ct3_28:
                ldaa    car_save+29
                bita    #$A8
                beq     ct3_29
                jmp     ct_hit3
ct3_29:
                ldaa    car_save+30
                bita    #$02
                beq     ct3_30
                jmp     ct_hit3
ct3_30:
                ldaa    car_save+31
                bita    #$AA
                beq     ct3_31
                jmp     ct_hit3
ct3_31:
                ldaa    car_save+32
                bita    #$AA
                beq     ct3_32
                jmp     ct_hit3
ct3_32:
                ldaa    car_save+33
                bita    #$A8
                beq     ct3_33
                jmp     ct_hit3
ct3_33:
                ldaa    car_save+34
                bita    #$02
                beq     ct3_34
                jmp     ct_hit3
ct3_34:
                ldaa    car_save+35
                bita    #$AA
                beq     ct3_35
                jmp     ct_hit3
ct3_35:
                ldaa    car_save+36
                bita    #$AA
                beq     ct3_36
                jmp     ct_hit3
ct3_36:
                ldaa    car_save+37
                bita    #$A8
                beq     ct3_37
                jmp     ct_hit3
ct3_37:
                ldaa    car_save+38
                bita    #$AA
                beq     ct3_38
                jmp     ct_hit3
ct3_38:
                ldaa    car_save+39
                bita    #$AA
                beq     ct3_39
                jmp     ct_hit3
ct3_39:
                ldaa    car_save+40
                bita    #$A0
                beq     ct3_40
                jmp     ct_hit3
ct3_40:
                ldaa    car_save+41
                bita    #$AA
                beq     ct3_41
                jmp     ct_hit3
ct3_41:
                ldaa    car_save+42
                bita    #$AA
                beq     ct3_42
                jmp     ct_hit3
ct3_42:
                ldaa    car_save+43
                bita    #$A0
                beq     ct3_43
                jmp     ct_hit3
ct3_43:
                ldaa    car_save+44
                bita    #$AA
                beq     ct3_44
                jmp     ct_hit3
ct3_44:
                ldaa    car_save+45
                bita    #$AA
                beq     ct3_45
                jmp     ct_hit3
ct3_45:
                ldaa    car_save+46
                bita    #$A0
                beq     ct3_46
                jmp     ct_hit3
ct3_46:
                ldaa    car_save+47
                bita    #$AA
                beq     ct3_47
                jmp     ct_hit3
ct3_47:
                ldaa    car_save+48
                bita    #$AA
                beq     ct3_48
                jmp     ct_hit3
ct3_48:
                ldaa    car_save+49
                bita    #$A0
                beq     ct3_49
                jmp     ct_hit3
ct3_49:
                ldaa    car_save+50
                bita    #$AA
                beq     ct3_50
                jmp     ct_hit3
ct3_50:
                ldaa    car_save+51
                bita    #$AA
                beq     ct3_51
                jmp     ct_hit3
ct3_51:
                ldaa    car_save+52
                bita    #$A0
                beq     ct3_52
                jmp     ct_hit3
ct3_52:
                ldaa    car_save+53
                bita    #$AA
                beq     ct3_53
                jmp     ct_hit3
ct3_53:
                ldaa    car_save+54
                bita    #$AA
                beq     ct3_54
                jmp     ct_hit3
ct3_54:
                ldaa    car_save+55
                bita    #$A0
                beq     ct3_55
                jmp     ct_hit3
ct3_55:
                ldaa    car_save+56
                bita    #$02
                beq     ct3_56
                jmp     ct_hit3
ct3_56:
                ldaa    car_save+57
                bita    #$AA
                beq     ct3_57
                jmp     ct_hit3
ct3_57:
                ldaa    car_save+58
                bita    #$AA
                beq     ct3_58
                jmp     ct_hit3
ct3_58:
                ldaa    car_save+59
                bita    #$A8
                beq     ct3_59
                jmp     ct_hit3
ct3_59:
                ldaa    car_save+60
                bita    #$02
                beq     ct3_60
                jmp     ct_hit3
ct3_60:
                ldaa    car_save+61
                bita    #$AA
                beq     ct3_61
                jmp     ct_hit3
ct3_61:
                ldaa    car_save+62
                bita    #$AA
                beq     ct3_62
                jmp     ct_hit3
ct3_62:
                ldaa    car_save+63
                bita    #$A8
                beq     ct3_63
                jmp     ct_hit3
ct3_63:
                ldaa    car_save+64
                bita    #$02
                beq     ct3_64
                jmp     ct_hit3
ct3_64:
                ldaa    car_save+65
                bita    #$AA
                beq     ct3_65
                jmp     ct_hit3
ct3_65:
                ldaa    car_save+66
                bita    #$AA
                beq     ct3_66
                jmp     ct_hit3
ct3_66:
                ldaa    car_save+67
                bita    #$A8
                beq     ct3_67
                jmp     ct_hit3
ct3_67:
                ldaa    car_save+68
                bita    #$02
                beq     ct3_68
                jmp     ct_hit3
ct3_68:
                ldaa    car_save+69
                bita    #$AA
                beq     ct3_69
                jmp     ct_hit3
ct3_69:
                ldaa    car_save+70
                bita    #$AA
                beq     ct3_70
                jmp     ct_hit3
ct3_70:
                ldaa    car_save+71
                bita    #$A8
                beq     ct3_71
                jmp     ct_hit3
ct3_71:
                ldaa    car_save+72
                bita    #$2A
                beq     ct3_72
                jmp     ct_hit3
ct3_72:
                ldaa    car_save+73
                bita    #$AA
                beq     ct3_73
                jmp     ct_hit3
ct3_73:
                ldaa    car_save+74
                bita    #$80
                beq     ct3_74
                jmp     ct_hit3
ct3_74:
                ldaa    car_save+75
                bita    #$2A
                beq     ct3_75
                jmp     ct_hit3
ct3_75:
                ldaa    car_save+76
                bita    #$AA
                beq     ct3_76
                jmp     ct_hit3
ct3_76:
                ldaa    car_save+77
                bita    #$80
                beq     ct3_77
                jmp     ct_hit3
ct3_77:
                ldaa    car_save+78
                bita    #$28
                beq     ct3_78
                jmp     ct_hit3
ct3_78:
                ldaa    car_save+79
                bita    #$02
                beq     ct3_79
                jmp     ct_hit3
ct3_79:
                ldaa    car_save+80
                bita    #$80
                beq     ct3_80
                jmp     ct_hit3
ct3_80:
                ldaa    car_save+81
                bita    #$28
                beq     ct3_81
                jmp     ct_hit3
ct3_81:
                ldaa    car_save+82
                bita    #$02
                beq     ct3_82
                jmp     ct_hit3
ct3_82:
                ldaa    car_save+83
                bita    #$80
                beq     ct3_83
                jmp     ct_hit3
ct3_83:
                clra                    ; (Z: no crash)
                rts
ct_hit3:       ldaa    #1              ; (not Z: a crash)
                rts
car_dt:         fdb     car_d0,car_d1,car_d2,car_d3
car_et:         fdb     car_e0,car_e1,car_e2,car_e3
car_tt:         fdb     car_t0,car_t1,car_t2,car_t3
CAR_W           equ     12
CAR_H           equ     26
CAR_SAVE        equ     88
