                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from pp_intmax.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
                DO      main_STKGUARD
                BCC     main_stkovf
                CMP     _fcc_stkfloor
                BCS     main_stkok
main_stkovf       JMP     _fcc_stkoflow
                FIN
main_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     c1
                CLC
                ADC     c2
                CLC
                ADC     c3
                CLC
                ADC     c4
                CLC
                ADC     c5
                CLC
                ADC     c6
                CLC
                ADC     c7
                CLC
                ADC     c8
                CLC
                ADC     c9
                CLC
                ADC     c11
                CLC
                ADC     c12
                STA     bad
                BNE     _pp_intmax_L0
                LDA     #42
                BRA     _pp_intmax_L1
_pp_intmax_L0
                LDA     bad
_pp_intmax_L1
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
