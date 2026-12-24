                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from far_objects.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                PEI     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img18
                TSC
                SEC
                SBC     #main_FRAMESIZE-6
                DO      main_STKGUARD
                BCC     main_stkovf
                CMP     _fcc_stkfloor
                BCS     main_stkok
main_stkovf       JMP     _fcc_stkoflow
                FIN
main_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #0
                STA     1,S   ; fccstk d=0 b=1
                LDA     #62400
                LDX     #0
                STX     _fcc_long_hi
                PEI     _fcc_long_hi
                PHA
                FGX2_FARCALL malloc
                PLY
                PLY
                LDA     _fcc_fpr0
                STA     weapons_p
                LDA     _fcc_fpr0+2
                STA     weapons_p+2
                LDA     #61440
                LDX     #0
                STX     _fcc_long_hi
                PEI     _fcc_long_hi
                PHA
                FGX2_FARCALL malloc
                PLY
                PLY
                LDA     _fcc_fpr0
                STA     enemyDat_p
                LDA     _fcc_fpr0+2
                STA     enemyDat_p+2
                LDA     #21410
                LDX     #0
                STX     _fcc_long_hi
                PEI     _fcc_long_hi
                PHA
                FGX2_FARCALL malloc
                PLY
                PLY
                LDA     _fcc_fpr0
                STA     megaData1_p
                LDA     _fcc_fpr0+2
                STA     megaData1_p+2
                LDA     weapons_p+2
                AND     #$00FF
                ORA     weapons_p
                BNE     _far_objects_L0
                LDA     #1
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-6
                TCS
                BRL     main_bandx
_far_objects_L0
                LDA     enemyDat_p+2
                AND     #$00FF
                ORA     enemyDat_p
                BNE     _far_objects_L1
                LDA     #2
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-6
                TCS
                BRL     main_bandx
_far_objects_L1
                LDA     megaData1_p+2
                AND     #$00FF
                ORA     megaData1_p
                BNE     _far_objects_L2
                LDA     #3
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-6
                TCS
                BRL     main_bandx
_far_objects_L2
                LDA     #62400
                TAX
                CMP     #62400
                BNE     _far_objects_L3
                LDA     #5200
                TAX
                CMP     #5200
                BNE     _far_objects_L3
                LDA     #5200
                TAX
                CMP     #5200
                BNE     _far_objects_L3
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #6
                STA     1,S   ; fccstk d=0 b=1
_far_objects_L3
                LDA     #0
                STA     _fcc_img18
_far_objects_L4
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img18
                TAX
                SEC
                SBC     #5200
                BVC     _far_objects_L7
                EOR     #$8000
_far_objects_L7
                BPL     _far_objects_L6
                LDA     weapons_p+2
                STA     _fcc_fpr0+2
                LDA     weapons_p
                STA     _fcc_fpr0
                LDA     _fcc_img18
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_img18
                STA     [_fcc_fpr0]
                LDA     weapons_p+2
                STA     _fcc_fpr0+2
                LDA     weapons_p
                STA     _fcc_fpr0
                LDA     _fcc_img18
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                INC
                INC
                CLC
                ADC     #3
                STA     _fcc_fpr0
                LDA     _fcc_img18
                AND     #$00FF
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
_far_objects_L5
                INC     _fcc_img18
                BRA     _far_objects_L4
_far_objects_L6
                LDA     weapons_p+2
                STA     _fcc_fpr0+2
                LDA     weapons_p
                STA     _fcc_fpr0
                LDA     #5199
                ASL
                CLC
                ADC     #5199
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                TAX
                CMP     #5199
                BEQ     *+5
                BRL     _far_objects_L8
                LDA     weapons_p+2
                STA     _fcc_fpr0+2
                LDA     weapons_p
                CLC
                ADC     #51852
                INC
                INC
                CLC
                ADC     #3
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                PHA
                LDA     #4321
                TAX
                AND     #255
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BNE     _far_objects_L8
                LDA     weapons_p+2
                STA     _fcc_fpr0+2
                LDA     weapons_p
                STA     _fcc_fpr0
                LDA     #10
                ASL
                CLC
                ADC     #10
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     weapons_p+2
                STA     _fcc_fpr1+2
                LDA     weapons_p
                STA     _fcc_fpr1
                LDA     #0
                ASL
                CLC
                ADC     #0
                ASL
                ASL
                CLC
                ADC     _fcc_fpr1
                STA     _fcc_fpr1
                LDA     #10
                ASL
                CLC
                ADC     #10
                ASL
                ASL
                CLC
                ADC     _fcc_fpr1
                STA     _fcc_fpr1
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BNE     _far_objects_L8
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BNE     _far_objects_L8
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #8
                STA     1,S   ; fccstk d=0 b=1
_far_objects_L8
                LDA     #0
                STA     _fcc_img18
_far_objects_L9
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img18
                TAX
                SEC
                SBC     #851
                BVC     _far_objects_L12
                EOR     #$8000
_far_objects_L12
                BPL     _far_objects_L11
                LDA     enemyDat_p+2
                STA     _fcc_fpr0+2
                LDA     enemyDat_p
                STA     _fcc_fpr0
                LDA     _fcc_img18
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_img18
                AND     #$00FF
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                LDA     enemyDat_p+2
                STA     _fcc_fpr0+2
                LDA     enemyDat_p
                STA     _fcc_fpr0
                LDA     _fcc_img18
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                CLC
                ADC     #4
                CLC
                ADC     #38
                STA     _fcc_fpr0
                LDA     _fcc_img18
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                STA     [_fcc_fpr0]
_far_objects_L10
                INC     _fcc_img18
                BRL     _far_objects_L9
_far_objects_L11
                LDA     enemyDat_p+2
                STA     _fcc_fpr0+2
                LDA     enemyDat_p
                STA     _fcc_fpr0
                LDA     #7
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                INC
                INC
                STA     _fcc_fpr0
                LDA     #$FFFD
                STA     [_fcc_fpr0]
                LDA     enemyDat_p+2
                STA     _fcc_fpr0+2
                LDA     enemyDat_p
                CLC
                ADC     #37400
                CLC
                ADC     #4
                CLC
                ADC     #38
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                CMP     #2550
                BNE     _far_objects_L13
                LDA     enemyDat_p+2
                STA     _fcc_fpr0+2
                LDA     enemyDat_p
                STA     _fcc_fpr0
                LDA     #200
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                CMP     #200
                BNE     _far_objects_L13
                LDA     enemyDat_p+2
                STA     _fcc_fpr0+2
                LDA     enemyDat_p
                STA     _fcc_fpr0
                LDA     #7
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDY     #2
                LDA     [_fcc_fpr0],Y
                CMP     #$FFFD
                BNE     _far_objects_L13
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #8
                STA     1,S   ; fccstk d=0 b=1
_far_objects_L13
                LDA     megaData1_p+2
                STA     _fcc_fpr0+2
                LDA     megaData1_p
                CLC
                ADC     #16744
                CLC
                ADC     #52
                STA     _fcc_fpr0
                LDA     megaData1_p+2
                STA     _fcc_fpr1+2
                LDA     megaData1_p
                CLC
                ADC     #16800
                CLC
                ADC     #4544
                STA     _fcc_fpr1
                STA     [_fcc_fpr0]
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr1+2
                LDY     #2
                STA     [_fcc_fpr0],Y
                REP     #$20
                MX      %00
                LDA     megaData1_p+2
                STA     _fcc_fpr0+2
                LDA     megaData1_p
                CLC
                ADC     #56
                STA     _fcc_fpr0
                LDA     #1
                ASL
                ASL
                STA     _fcc_tmp_b
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img17
                LDA     _fcc_fpr0
                STA     _fcc_img16
                LDA     _fcc_img17
                STA     _fcc_ptr+2
                LDA     _fcc_img16
                PHA
                LDA     #1
                ASL
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                TAY
                LDA     _fcc_ptr+2
                PHA
                TYA
                PHA
                LDA     megaData1_p+2
                STA     _fcc_fpr0+2
                LDA     megaData1_p
                CLC
                ADC     #16800
                CLC
                ADC     #128
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_ptr+2
                LDA     _fcc_fpr0
                STA     _fcc_tmp_b
                LDA     _fcc_ptr+2
                PHA
                LDA     3,S
                STA     _fcc_ptr
                LDA     5,S
                STA     _fcc_ptr+2
                LDA     _fcc_tmp_b
                STA     [_fcc_ptr]
                PLA
                LDY     #2
                SEP     #$20
                MX      %10
                STA     [_fcc_ptr],Y
                REP     #$20
                MX      %00
                PLA
                PLA
                LDA     megaData1_p+2
                STA     _fcc_fpr0+2
                LDA     megaData1_p
                CLC
                ADC     #16800
                CLC
                ADC     #128
                CLC
                ADC     #5
                STA     _fcc_fpr0
                LDA     #77
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                LDA     megaData1_p+2
                STA     _fcc_fpr0+2
                LDA     megaData1_p
                STA     _fcc_fpr0
                LDA     #9
                LDY     #21408
                STA     [_fcc_fpr0],Y
                LDA     megaData1_p+2
                STA     _fcc_fpr0+2
                LDA     megaData1_p
                CLC
                ADC     #56
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                PHA
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                CLC
                ADC     #5
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                CMP     #77
                BNE     _far_objects_L14
                LDA     megaData1_p+2
                STA     _fcc_fpr0+2
                LDA     megaData1_p
                STA     _fcc_fpr0
                LDY     #21408
                LDA     [_fcc_fpr0],Y
                CMP     #9
                BNE     _far_objects_L14
                LDA     megaData1_p+2
                STA     _fcc_fpr0+2
                LDA     megaData1_p
                CLC
                ADC     #16744
                CLC
                ADC     #52
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                PHA
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     megaData1_p+2
                STA     _fcc_fpr1+2
                LDA     megaData1_p
                CLC
                ADC     #16800
                CLC
                ADC     #4544
                STA     _fcc_fpr1
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BNE     _far_objects_L14
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BNE     _far_objects_L14
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #8
                STA     1,S   ; fccstk d=0 b=1
_far_objects_L14
                LDA     weapons_p+2
                AND     #$00FF
                STA     _fcc_long_hi
                LDA     weapons_p
                STZ     _fcc_long_hi
                LDX     #0
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _far_objects_L15
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _far_objects_L15
                LDA     enemyDat_p+2
                AND     #$00FF
                STA     _fcc_long_hi
                LDA     enemyDat_p
                STZ     _fcc_long_hi
                LDX     #0
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _far_objects_L15
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _far_objects_L15
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #6
                STA     1,S   ; fccstk d=0 b=1
_far_objects_L15
                LDA     megaData1_p+2
                STA     _fcc_fpr0+2
                LDA     megaData1_p
                CLC
                ADC     #16800
                CLC
                ADC     #320
                STA     _fcc_fpr0
                LDA     megaData1_p+2
                STA     _fcc_fpr1+2
                LDA     megaData1_p
                CLC
                ADC     #16800
                CLC
                ADC     #320
                STA     _fcc_fpr1
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BNE     _far_objects_L16
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BNE     _far_objects_L16
                LDA     megaData1_p+2
                STA     _fcc_fpr0+2
                LDA     megaData1_p
                CLC
                ADC     #16800
                CLC
                ADC     #320
                STA     _fcc_fpr0
                LDA     #1
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     megaData1_p+2
                STA     _fcc_fpr1+2
                LDA     megaData1_p
                CLC
                ADC     #16800
                CLC
                ADC     #320
                INC
                STA     _fcc_fpr1
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BNE     _far_objects_L16
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BNE     _far_objects_L16
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #6
                STA     1,S   ; fccstk d=0 b=1
_far_objects_L16
                LDA     1,S   ; fccstk d=0 b=1
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-6
                TCS
main_bandx
                PLA
                STA     _fcc_img18
                PLA
                STA     _fcc_img17
                PLA
                STA     _fcc_img16
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     14
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 5
