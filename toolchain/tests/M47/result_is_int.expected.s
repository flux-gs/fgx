                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from result_is_int.c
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
                LDA     ul+2
                STA     _fcc_long_hi
                LDA     ul
                LDX     #1
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_eq
                EOR     #$FFFF
                INC
                STA     _fcc_img0
                TAY
                JSR     _fcc_long_from_int
                LDA     _fcc_long_hi
                STA     _fcc_img1
                TYA
                LDA     _fcc_img1
                STA     _fcc_long_hi
                LDA     _fcc_img0
                LDX     #65535
                STX     _fcc_long_b_lo
                LDX     #65535
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _result_is_int_L1
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _result_is_int_L0
_result_is_int_L1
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
_result_is_int_L0
                LDX     u
                LDA     #2
                STA     _fcc_tmp_b
                TXA
                JSR     _fcc_ltu16
                EOR     #$FFFF
                INC
                STA     _fcc_img0
                TAY
                JSR     _fcc_long_from_int
                LDA     _fcc_long_hi
                STA     _fcc_img1
                TYA
                LDA     _fcc_img1
                STA     _fcc_long_hi
                LDA     _fcc_img0
                LDX     #65535
                STX     _fcc_long_b_lo
                LDX     #65535
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _result_is_int_L3
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _result_is_int_L2
_result_is_int_L3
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
_result_is_int_L2
                LDA     one
                CMP     #0
                BEQ     _result_is_int_L4
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFF
                ORA     _fcc_long_hi
                BEQ     _result_is_int_L4
                LDA     #1
                BRA     _result_is_int_L5
_result_is_int_L4
                LDA     #0
_result_is_int_L5
                EOR     #$FFFF
                INC
                STA     _fcc_img0
                TAY
                JSR     _fcc_long_from_int
                LDA     _fcc_long_hi
                STA     _fcc_img1
                TYA
                LDA     _fcc_img1
                STA     _fcc_long_hi
                LDA     _fcc_img0
                LDX     #65535
                STX     _fcc_long_b_lo
                LDX     #65535
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _result_is_int_L7
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _result_is_int_L6
_result_is_int_L7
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
_result_is_int_L6
                LDA     u
                CMP     #0
                BNE     _result_is_int_L8
                LDA     ul+2
                STA     _fcc_long_hi
                LDA     ul
                ORA     _fcc_long_hi
                BNE     _result_is_int_L8
                LDA     #0
                BRA     _result_is_int_L9
_result_is_int_L8
                LDA     #1
_result_is_int_L9
                EOR     #$FFFF
                INC
                STA     _fcc_img0
                TAY
                JSR     _fcc_long_from_int
                LDA     _fcc_long_hi
                STA     _fcc_img1
                TYA
                LDA     _fcc_img1
                STA     _fcc_long_hi
                LDA     _fcc_img0
                LDX     #65535
                STX     _fcc_long_b_lo
                LDX     #65535
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _result_is_int_L11
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _result_is_int_L10
_result_is_int_L11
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
_result_is_int_L10
                LDA     ul+2
                STA     _fcc_long_hi
                LDA     ul
                PEI     _fcc_long_hi
                PHA
                LDA     u
                LDX     #0
                STX     _fcc_long_hi
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_geu
                EOR     #$FFFF
                INC
                STA     _fcc_img0
                TAY
                JSR     _fcc_long_from_int
                LDA     _fcc_long_hi
                STA     _fcc_img1
                TYA
                LDA     _fcc_img1
                STA     _fcc_long_hi
                LDA     _fcc_img0
                LDX     #65535
                STX     _fcc_long_b_lo
                LDX     #65535
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _result_is_int_L13
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _result_is_int_L12
_result_is_int_L13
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
_result_is_int_L12
                LDA     uc
                AND     #$00FF
                EOR     #$FFFF
                INC
                STA     _fcc_img0
                TAY
                JSR     _fcc_long_from_int
                LDA     _fcc_long_hi
                STA     _fcc_img1
                TYA
                LDA     _fcc_img1
                STA     _fcc_long_hi
                LDA     _fcc_img0
                LDX     #65336
                STX     _fcc_long_b_lo
                LDX     #65535
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _result_is_int_L15
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _result_is_int_L14
_result_is_int_L15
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
_result_is_int_L14
                LDA     uc
                AND     #$00FF
                EOR     #$FFFF
                STA     _fcc_img0
                TAY
                JSR     _fcc_long_from_int
                LDA     _fcc_long_hi
                STA     _fcc_img1
                TYA
                LDA     _fcc_img1
                STA     _fcc_long_hi
                LDA     _fcc_img0
                LDX     #65335
                STX     _fcc_long_b_lo
                LDX     #65535
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _result_is_int_L17
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _result_is_int_L16
_result_is_int_L17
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
_result_is_int_L16
                LDA     u
                EOR     #$FFFF
                INC
                STA     _fcc_img0
                TAY
                STZ     _fcc_img1
                TYA
                LDA     _fcc_img1
                STA     _fcc_long_hi
                LDA     _fcc_img0
                LDX     #65535
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _result_is_int_L19
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _result_is_int_L18
_result_is_int_L19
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
_result_is_int_L18
                LDA     u
                EOR     #$FFFF
                STA     _fcc_img0
                TAY
                STZ     _fcc_img1
                TYA
                LDA     _fcc_img1
                STA     _fcc_long_hi
                LDA     _fcc_img0
                LDX     #65534
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _result_is_int_L21
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _result_is_int_L20
_result_is_int_L21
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
_result_is_int_L20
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
main_FRAMESIZE   EQU     4
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
