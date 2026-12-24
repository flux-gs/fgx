                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from f_decl.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
main_stkok
                PEA     4
                PLA
                CLC
                ADC     #8
                CLC
                ADC     #12
                CLC
                ADC     #18
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
