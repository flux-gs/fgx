                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from ppwarnlong.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
main_stkok
                LDA     #20
                STA     acc
                CLC
                ADC     #22
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
