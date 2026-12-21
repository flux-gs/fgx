                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from uchar_arith_int.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #main_FRAMESIZE
                DO      main_STKGUARD
                BCC     main_stkovf
                CMP     _fcc_stkfloor
                BCS     main_stkok
main_stkovf       JMP     _fcc_stkoflow
                FIN
main_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #3
                STA     1,S   ; fccstk d=0 b=1
                LDX     m
                LDA     #2
                TAY
                LDA     flag
                AND     #$00FF
                ASL
                ASL
                STA     _fcc_tmp_b
                TYA
                CLC
                ADC     _fcc_tmp_b
                STA     _fcc_tmp_b
                TXA
                SEC
                SBC     _fcc_tmp_b
                BVC     _uchar_arith_int_L1
                EOR     #$8000
_uchar_arith_int_L1
                BMI     _uchar_arith_int_L0
                LDA     #1
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_uchar_arith_int_L0
                LDX     m
                LDA     flag
                AND     #$00FF
                ASL
                ASL
                STA     _fcc_tmp_b
                TXA
                SEC
                SBC     _fcc_tmp_b
                BVC     _uchar_arith_int_L3
                EOR     #$8000
_uchar_arith_int_L3
                BMI     _uchar_arith_int_L2
                LDA     #2
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_uchar_arith_int_L2
                LDX     m
                LDA     flag
                AND     #$00FF
                TAY
                TYA
                INC
                INC
                STA     _fcc_tmp_b
                TXA
                SEC
                SBC     _fcc_tmp_b
                BVC     _uchar_arith_int_L5
                EOR     #$8000
_uchar_arith_int_L5
                BMI     _uchar_arith_int_L4
                LDA     #3
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_uchar_arith_int_L4
                LDX     m
                LDA     flag
                AND     #$00FF
                STA     _fcc_tmp_b
                TXA
                SEC
                SBC     _fcc_tmp_b
                BVC     _uchar_arith_int_L7
                EOR     #$8000
_uchar_arith_int_L7
                BMI     _uchar_arith_int_L6
                LDA     #4
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_uchar_arith_int_L6
                LDX     m
                LDA     flag
                AND     #$00FF
                STA     _fcc_tmp_b
                TXA
                SEC
                SBC     _fcc_tmp_b
                BVC     _uchar_arith_int_L9
                EOR     #$8000
_uchar_arith_int_L9
                BMI     _uchar_arith_int_L8
                LDA     #5
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_uchar_arith_int_L8
                LDA     #$FFFF
                PHA
                LDA     3,S   ; fccstk d=2 b=1
                AND     #$00FF
                STA     _fcc_tmp_b
                PLA
                SEC
                SBC     _fcc_tmp_b
                BVC     _uchar_arith_int_L11
                EOR     #$8000
_uchar_arith_int_L11
                BMI     _uchar_arith_int_L10
                LDA     #6
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_uchar_arith_int_L10
                LDA     flag
                AND     #$00FF
                TAX
                DEC
                CMP     #$8000
                BCC     _uchar_arith_int_L13
                INC
_uchar_arith_int_L13
                CMP     #$8000
                ROR
                BEQ     _uchar_arith_int_L12
                LDA     #7
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_uchar_arith_int_L12
                LDA     flag
                AND     #$00FF
                TAX
                DEC
                CMP     #$8000
                ROR
                CMP     #$FFFF
                BEQ     _uchar_arith_int_L14
                LDA     #8
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_uchar_arith_int_L14
                LDX     m
                LDA     vf
                AND     #$00FF
                ASL
                ASL
                TAY
                TYA
                INC
                INC
                STA     _fcc_tmp_b
                TXA
                SEC
                SBC     _fcc_tmp_b
                BVC     _uchar_arith_int_L16
                EOR     #$8000
_uchar_arith_int_L16
                BMI     _uchar_arith_int_L15
                LDA     #9
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_uchar_arith_int_L15
                LDA     flag
                AND     #$00FF
                ASL
                ASL
                TAX
                SEC
                SBC     #8
                BMI     _uchar_arith_int_L17
                LDA     #10
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_uchar_arith_int_L17
                LDA     #42
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     2
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
