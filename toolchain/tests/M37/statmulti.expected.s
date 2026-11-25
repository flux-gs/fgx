                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from statmulti.c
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
                STA     main_sl_b
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #main_sl_buf
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0
                STA     main_sl_p
                LDA     _fcc_fpr0+2
                STA     main_sl_p+2
                SEP     #$20
                MX      %10
                LDA     main_sl_p+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     main_sl_p
                STA     _fcc_fpr0
                LDA     #7
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                LDA     main_sl_n+2
                STA     _fcc_long_hi
                LDA     main_sl_n
                LDX     #100
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _statmulti_L1
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _statmulti_L0
_statmulti_L1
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
_statmulti_L0
                SEP     #$20
                MX      %10
                LDA     main_sl_p+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     main_sl_p
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                TAX
                CMP     #7
                BEQ     _statmulti_L2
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
_statmulti_L2
                LDA     main_sl_a
                CLC
                ADC     main_sl_b
                CLC
                ADC     main_sl_c
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
