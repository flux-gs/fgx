                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from row_rank2.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                PEI     _fcc_img16
                PEI     _fcc_img17
                TSC
                SEC
                SBC     #main_FRAMESIZE-4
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
                LDA     #6656
                LDX     #0
                STX     _fcc_long_hi
                PEI     _fcc_long_hi
                PHA
                FGX2_FARCALL malloc
                PLY
                PLY
                LDA     _fcc_fpr0
                STA     sp
                LDA     _fcc_fpr0+2
                STA     sp+2
                LDA     #5940
                LDX     #0
                STX     _fcc_long_hi
                PEI     _fcc_long_hi
                PHA
                FGX2_FARCALL malloc
                PLY
                PLY
                LDA     _fcc_fpr0
                STA     _row_rank2_mp
                LDA     _fcc_fpr0+2
                STA     _row_rank2_mp+2
                LDA     sp+2
                AND     #$00FF
                ORA     sp
                BEQ     _row_rank2_L1
                LDA     _row_rank2_mp+2
                AND     #$00FF
                ORA     _row_rank2_mp
                BNE     _row_rank2_L0
_row_rank2_L1
                LDA     #1
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_row_rank2_L0
                LDA     #512
                TAX
                CMP     #512
                BNE     _row_rank2_L2
                LDA     #512
                TAX
                CMP     #512
                BNE     _row_rank2_L2
                LDA     #256
                TAX
                CMP     #256
                BNE     _row_rank2_L2
                LDA     #396
                TAX
                CMP     #396
                BNE     _row_rank2_L2
                LDA     #36
                TAX
                CMP     #36
                BNE     _row_rank2_L2
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #8
                STA     1,S   ; fccstk d=0 b=1
_row_rank2_L2
                LDA     #0
                STA     _fcc_img16
_row_rank2_L3
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                TAX
                SEC
                SBC     #13
                BVC     _row_rank2_L6
                EOR     #$8000
_row_rank2_L6
                BMI     *+5
                BRL     _row_rank2_L5
                LDA     #0
                STA     _fcc_img17
_row_rank2_L7
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img17
                TAX
                SEC
                SBC     #2
                BVC     _row_rank2_L10
                EOR     #$8000
_row_rank2_L10
                BMI     *+5
                BRL     _row_rank2_L9
                PEA     256
                LDA     #0
                PHA
                LDA     sp+2
                STA     _fcc_fpr0+2
                LDA     sp
                STA     _fcc_fpr0
                LDA     _fcc_img16
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDX     _fcc_img17
                LDA     #256
                STA     _fcc_tmp_b
                TXA
                JSR     _fcc_mul16
                CLC
                ADC     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL memset
                PLY
                PLY
                PLY
                PLY
                LDA     sp+2
                STA     _fcc_fpr0+2
                LDA     sp
                STA     _fcc_fpr0
                LDA     _fcc_img16
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_img17
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     #97
                CLC
                ADC     _fcc_img16
                AND     #$00FF
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                LDA     sp+2
                STA     _fcc_fpr0+2
                LDA     sp
                STA     _fcc_fpr0
                LDA     _fcc_img16
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_img17
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                CLC
                ADC     #255
                STA     _fcc_fpr0
                LDA     _fcc_img17
                AND     #$00FF
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
_row_rank2_L8
                INC     _fcc_img17
                BRL     _row_rank2_L7
_row_rank2_L9
_row_rank2_L4
                INC     _fcc_img16
                BRL     _row_rank2_L3
_row_rank2_L5
                LDA     sp+2
                STA     _fcc_fpr0+2
                LDA     sp
                STA     _fcc_fpr0
                LDA     #5
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDX     #1
                LDA     #256
                STA     _fcc_tmp_b
                TXA
                JSR     _fcc_mul16
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     9,S   ; fccstk d=0 b=9
                LDA     _fcc_fpr0
                STA     7,S   ; fccstk d=0 b=7
                LDA     sp+2
                STA     _fcc_fpr1+2
                LDA     sp
                STA     _fcc_fpr1
                LDA     #5
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_fpr1
                STA     _fcc_fpr1
                LDA     #256
                CLC
                ADC     _fcc_fpr1
                STA     _fcc_fpr1
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BEQ     *+5
                BRL     _row_rank2_L11
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BEQ     *+5
                BRL     _row_rank2_L11
                LDA     9,S   ; fccstk d=0 b=9
                STA     _fcc_ptr+2
                LDA     7,S   ; fccstk d=0 b=7
                PHA
                LDA     #0
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                TAX
                CMP     #102
                BEQ     *+5
                BRL     _row_rank2_L11
                LDA     9,S   ; fccstk d=0 b=9
                STA     _fcc_ptr+2
                LDA     7,S   ; fccstk d=0 b=7
                PHA
                LDA     #255
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                TAX
                CMP     #1
                BEQ     *+5
                BRL     _row_rank2_L11
                LDA     sp+2
                STA     _fcc_fpr0+2
                LDA     sp
                STA     _fcc_fpr0
                LDA     #12
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDX     #0
                LDA     #256
                STA     _fcc_tmp_b
                TXA
                JSR     _fcc_mul16
                TAX
                STZ     _fcc_tmp_b
                TXA
                CLC
                ADC     _fcc_tmp_b
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                TAX
                CMP     #109
                BNE     _row_rank2_L11
                LDA     sp+2
                STA     _fcc_fpr0+2
                LDA     sp
                STA     _fcc_fpr0
                LDA     #12
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDX     #1
                LDA     #256
                STA     _fcc_tmp_b
                TXA
                JSR     _fcc_mul16
                CLC
                ADC     #255
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                TAX
                CMP     #1
                BNE     _row_rank2_L11
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #8
                STA     1,S   ; fccstk d=0 b=1
_row_rank2_L11
                LDA     #0
                STA     _fcc_img16
_row_rank2_L12
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                TAX
                SEC
                SBC     #15
                BVC     _row_rank2_L15
                EOR     #$8000
_row_rank2_L15
                BMI     *+5
                BRL     _row_rank2_L14
                LDA     #0
                STA     _fcc_img17
_row_rank2_L16
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img17
                TAX
                SEC
                SBC     #11
                BVC     _row_rank2_L19
                EOR     #$8000
_row_rank2_L19
                BPL     _row_rank2_L18
                LDA     _row_rank2_mp+2
                STA     _fcc_fpr0+2
                LDA     _row_rank2_mp
                STA     _fcc_fpr0
                LDA     _fcc_img16
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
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
                LDA     _fcc_img17
                STA     _fcc_tmp_b
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                CLC
                ADC     #34
                STA     _fcc_fpr0
                LDA     _fcc_img16
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_img17
                STA     [_fcc_fpr0]
_row_rank2_L17
                INC     _fcc_img17
                BRA     _row_rank2_L16
_row_rank2_L18
_row_rank2_L13
                INC     _fcc_img16
                BRL     _row_rank2_L12
_row_rank2_L14
                LDA     _row_rank2_mp+2
                STA     _fcc_fpr0+2
                LDA     _row_rank2_mp
                STA     _fcc_fpr0
                LDA     #14
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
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
                LDX     #10
                LDA     #18
                STA     _fcc_tmp_b
                TXA
                JSR     _fcc_mul16
                CLC
                ADC     #17
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                CMP     #1410
                BEQ     *+5
                BRL     _row_rank2_L20
                LDA     _row_rank2_mp+2
                STA     _fcc_fpr0+2
                LDA     _row_rank2_mp
                STA     _fcc_fpr0
                LDA     #3
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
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
                LDX     #0
                LDA     #18
                STA     _fcc_tmp_b
                TXA
                JSR     _fcc_mul16
                CLC
                ADC     #17
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                CMP     #300
                BEQ     *+5
                BRL     _row_rank2_L20
                LDA     _row_rank2_mp+2
                STA     _fcc_fpr0+2
                LDA     _row_rank2_mp
                CLC
                ADC     #396
                STA     _fcc_fpr0
                LDA     _row_rank2_mp+2
                STA     _fcc_fpr1+2
                LDA     _row_rank2_mp
                STA     _fcc_fpr1
                LDA     #198
                ASL
                CLC
                ADC     _fcc_fpr1
                STA     _fcc_fpr1
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BEQ     *+5
                BRL     _row_rank2_L20
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BEQ     *+5
                BRL     _row_rank2_L20
                LDA     _row_rank2_mp+2
                STA     _fcc_fpr0+2
                LDA     _row_rank2_mp
                CLC
                ADC     #792
                CLC
                ADC     #108
                CLC
                ADC     #10
                STA     _fcc_fpr0
                LDA     _row_rank2_mp+2
                STA     _fcc_fpr1+2
                LDA     _row_rank2_mp
                STA     _fcc_fpr1
                LDA     #2
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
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
                ADC     _fcc_fpr1
                STA     _fcc_fpr1
                LDA     #3
                ASL
                ASL
                ASL
                CLC
                ADC     #3
                ASL
                ASL
                CLC
                ADC     _fcc_fpr1
                STA     _fcc_fpr1
                LDA     #5
                ASL
                CLC
                ADC     _fcc_fpr1
                STA     _fcc_fpr1
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BNE     _row_rank2_L20
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BNE     _row_rank2_L20
                LDA     _row_rank2_mp+2
                STA     _fcc_fpr0+2
                LDA     _row_rank2_mp
                STA     _fcc_fpr0
                LDA     #14
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                TAX
                LDA     #10
                ASL
                ASL
                ASL
                CLC
                ADC     #10
                ASL
                STA     _fcc_tmp_b
                TXA
                CLC
                ADC     _fcc_tmp_b
                CLC
                ADC     #17
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                CMP     #1410
                BNE     _row_rank2_L20
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #8
                STA     1,S   ; fccstk d=0 b=1
_row_rank2_L20
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #10
                STA     sp
                LDA     _fcc_fpr0+2
                STA     sp+2
                STA     _fcc_fpr0+2
                LDA     sp
                CLC
                ADC     #1024
                CLC
                ADC     #256
                CLC
                ADC     #3
                STA     _fcc_fpr0
                LDA     #122
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #10
                PHA
                LDA     #2
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                PHA
                LDA     #1
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     1,S
                STA     1,S
                LDA     #3
                CLC
                ADC     1,S
                STA     1,S
                PLA
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                TAX
                CMP     #122
                BNE     _row_rank2_L21
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #18
                STA     1,S   ; fccstk d=0 b=1
_row_rank2_L21
                LDA     1,S   ; fccstk d=0 b=1
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
main_bandx
                PLA
                STA     _fcc_img17
                PLA
                STA     _fcc_img16
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     1550
main_STKGUARD    EQU     1
                FGX2_RELOC_COUNT 5
