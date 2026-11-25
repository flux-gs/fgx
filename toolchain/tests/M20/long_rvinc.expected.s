                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from long_rvinc.c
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
                LDA     #0
                STA     _fcc_img1
                LDA     #3
                STA     _fcc_img2
                TAY
                JSR     _fcc_long_from_int
                LDA     _fcc_long_hi
                STA     _fcc_img3
                TYA
                LDA     #0
                STA     _fcc_img0
_long_rvinc_L0
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     #$FFFF
                JSR     _fcc_long_from_int
                STA     _fcc_long_b_lo
                LDA     _fcc_long_hi
                STA     _fcc_long_b_hi
                LDA     _fcc_img3
                STA     _fcc_long_hi
                LDA     _fcc_img2
                JSR     _fcc_long_add
                STA     _fcc_img2
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img3
                TYA
                LDX     #0
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                LDA     _fcc_long_hi
                SBC     _fcc_long_b_hi
                BVC     _long_rvinc_L2
                EOR     #$8000
_long_rvinc_L2
                BMI     _long_rvinc_L1
                LDA     _fcc_img0
                TAX
                SEC
                SBC     #50
                BVC     _long_rvinc_L3
                EOR     #$8000
_long_rvinc_L3
                BPL     _long_rvinc_L1
                INC     _fcc_img0
                BRA     _long_rvinc_L0
_long_rvinc_L1
                LDA     _fcc_img1
                CLC
                ADC     _fcc_img0
                STA     _fcc_img1
                LDA     #0
                STA     _fcc_img2
                TAY
                JSR     _fcc_long_from_int
                LDA     _fcc_long_hi
                STA     _fcc_img3
                TYA
                LDA     #0
                STA     _fcc_img0
_long_rvinc_L4
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     #$FFFF
                JSR     _fcc_long_from_int
                STA     _fcc_long_b_lo
                LDA     _fcc_long_hi
                STA     _fcc_long_b_hi
                LDA     _fcc_img3
                STA     _fcc_long_hi
                LDA     _fcc_img2
                JSR     _fcc_long_add
                STA     _fcc_img2
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img3
                TYA
                LDA     #1
                JSR     _fcc_long_from_int
                STA     _fcc_long_b_lo
                LDA     _fcc_long_hi
                STA     _fcc_long_b_hi
                LDA     _fcc_img3
                STA     _fcc_long_hi
                LDA     _fcc_img2
                JSR     _fcc_long_add
                LDX     #0
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                LDA     _fcc_long_hi
                SBC     _fcc_long_b_hi
                BVC     _long_rvinc_L6
                EOR     #$8000
_long_rvinc_L6
                BMI     _long_rvinc_L5
                LDA     _fcc_img0
                TAX
                SEC
                SBC     #50
                BVC     _long_rvinc_L7
                EOR     #$8000
_long_rvinc_L7
                BPL     _long_rvinc_L5
                INC     _fcc_img0
                BRA     _long_rvinc_L4
_long_rvinc_L5
                LDA     _fcc_img1
                TAX
                LDA     _fcc_img0
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                STA     _fcc_tmp_b
                TXA
                CLC
                ADC     _fcc_tmp_b
                STA     _fcc_img1
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     8
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
