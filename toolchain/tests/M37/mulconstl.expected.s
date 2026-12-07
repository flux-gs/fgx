                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from mulconstl.c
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
                STA     _fcc_img0
                LDA     year
                PHA
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$016D
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                LDX     #18594
                STX     _fcc_long_b_lo
                LDX     #11
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _mulconstl_L0
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _mulconstl_L0
                LDA     _fcc_img0
                CLC
                ADC     #6
                STA     _fcc_img0
_mulconstl_L0
                LDA     year
                PHA
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$86A0
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                LDX     #28224
                STX     _fcc_long_b_lo
                LDX     #3091
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _mulconstl_L1
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _mulconstl_L1
                LDA     _fcc_img0
                CLC
                ADC     #6
                STA     _fcc_img0
_mulconstl_L1
                LDA     year
                PHA
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$9C40
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                LDX     #37504
                STX     _fcc_long_b_lo
                LDX     #1236
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _mulconstl_L2
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _mulconstl_L2
                LDA     _fcc_img0
                CLC
                ADC     #6
                STA     _fcc_img0
_mulconstl_L2
                LDA     big
                PHA
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$0001
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                JSR     _fcc_long_divs
                LDX     #0
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _mulconstl_L3
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _mulconstl_L3
                LDA     _fcc_img0
                CLC
                ADC     #6
                STA     _fcc_img0
_mulconstl_L3
                LDA     big
                PHA
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$0001
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                JSR     _fcc_long_mods
                LDX     #30000
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _mulconstl_L4
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _mulconstl_L4
                LDA     _fcc_img0
                CLC
                ADC     #6
                STA     _fcc_img0
_mulconstl_L4
                LDA     three+2
                STA     _fcc_long_hi
                LDA     three
                LDX     #2
                STX     _fcc_long_b_lo
                LDX     #1
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                LDX     #6
                STX     _fcc_long_b_lo
                LDX     #3
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _mulconstl_L5
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _mulconstl_L5
                LDA     three+2
                STA     _fcc_long_hi
                LDA     three
                LDX     #1
                STX     _fcc_long_b_lo
                LDX     #1
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                LDX     #3
                STX     _fcc_long_b_lo
                LDX     #3
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _mulconstl_L5
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _mulconstl_L5
                LDA     _fcc_img0
                CLC
                ADC     #6
                STA     _fcc_img0
_mulconstl_L5
                LDA     three+2
                STA     _fcc_long_hi
                LDA     three
                ASL
                ROL     _fcc_long_hi
                ASL
                ROL     _fcc_long_hi
                LDX     #12
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _mulconstl_L6
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _mulconstl_L6
                LDA     year
                ASL
                ASL
                TAX
                CMP     #8104
                BNE     _mulconstl_L6
                LDA     _fcc_img0
                TAX
                CLC
                ADC     #6
                STA     _fcc_img0
_mulconstl_L6
                LDA     _fcc_img0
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
