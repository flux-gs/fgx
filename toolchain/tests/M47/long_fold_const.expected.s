                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from long_fold_const.c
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
                LDA     #$0101
                STA     _fcc_long_hi
                LDA     #$0101
                STA     _fcc_img2
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img3
                TYA
                STZ     _fcc_long_hi
                LDA     #$A769
                STA     _fcc_img4
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img5
                TYA
                STZ     _fcc_long_hi
                LDA     #$0001
                STA     _fcc_img0
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img1
                TYA
                LDA     #$0012
                STA     _fcc_long_hi
                LDA     #$3456
                STA     _fcc_img6
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img7
                TYA
                LDA     _fcc_img3
                STA     _fcc_long_hi
                LDA     _fcc_img2
                LDX     #257
                STX     _fcc_long_b_lo
                LDX     #257
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _long_fold_const_L1
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_fold_const_L0
_long_fold_const_L1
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
_long_fold_const_L0
                LDA     _fcc_img5
                STA     _fcc_long_hi
                LDA     _fcc_img4
                LDX     #42857
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _long_fold_const_L3
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_fold_const_L2
_long_fold_const_L3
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
_long_fold_const_L2
                LDA     _fcc_img1
                STA     _fcc_long_hi
                LDA     _fcc_img0
                LDX     #1
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _long_fold_const_L5
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_fold_const_L4
_long_fold_const_L5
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
_long_fold_const_L4
                LDA     _fcc_img1
                STA     _fcc_long_hi
                LDA     _fcc_img0
                LDX     #1
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _long_fold_const_L7
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_fold_const_L6
_long_fold_const_L7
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
_long_fold_const_L6
                LDA     _fcc_img7
                STA     _fcc_long_hi
                LDA     _fcc_img6
                LDX     #13398
                STX     _fcc_long_b_lo
                LDX     #18
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _long_fold_const_L9
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_fold_const_L8
_long_fold_const_L9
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
_long_fold_const_L8
                LDA     seven
                AND     #$00FF
                PHA
                LDA     #$0101
                STA     _fcc_long_hi
                LDA     #$0101
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                LDX     #0
                STX     _fcc_long_hi
                PEI     _fcc_long_hi
                PHA
                LDA     _fcc_long_b_lo
                LDX     _fcc_long_b_hi
                STX     _fcc_long_hi
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_mul
                LDX     #1799
                STX     _fcc_long_b_lo
                LDX     #1799
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _long_fold_const_L11
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_fold_const_L10
_long_fold_const_L11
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
_long_fold_const_L10
                LDA     #$8080
                STA     _fcc_long_hi
                LDA     #$8080
                LDX     #32896
                STX     _fcc_long_b_lo
                LDX     #32896
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _long_fold_const_L13
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_fold_const_L12
_long_fold_const_L13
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
_long_fold_const_L12
                LDA     #$7F7F
                STA     _fcc_long_hi
                LDA     #$7F7F
                LDX     #32639
                STX     _fcc_long_b_lo
                LDX     #32639
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _long_fold_const_L15
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_fold_const_L14
_long_fold_const_L15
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
_long_fold_const_L14
                STZ     _fcc_long_hi
                LDA     #$01FE
                LDX     #510
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _long_fold_const_L17
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_fold_const_L16
_long_fold_const_L17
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
_long_fold_const_L16
                LDA     #$0045
                STA     _fcc_long_hi
                LDA     #$6D70
                LDX     #28016
                STX     _fcc_long_b_lo
                LDX     #69
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _long_fold_const_L19
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_fold_const_L18
_long_fold_const_L19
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
_long_fold_const_L18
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
main_FRAMESIZE   EQU     16
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
