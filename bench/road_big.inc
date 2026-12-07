; road_big.inc: made by tools/carspr.py big: the big cars' stores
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
