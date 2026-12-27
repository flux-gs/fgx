                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from lc_printf_1.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
main_stkok
                LDA     #7
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_lc_printf_1_S0
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL printf
                PLY
                PLY
                PLY
                LDA     #0
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 3
