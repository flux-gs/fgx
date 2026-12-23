                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from lc_printf_2.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
                DO      main_STKGUARD
                BCC     main_stkovf
                CMP     _fcc_stkfloor
                BCS     main_stkok
main_stkovf       JMP     _fcc_stkoflow
                FIN
main_stkok
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_lc_printf_2_S1
                PEI     _fcc_fpr0+2
                PHA
                LDA     #42
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_lc_printf_2_S0
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL printf
                TSC
                CLC
                ADC     #10
                TCS
                LDA     #0
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 3
