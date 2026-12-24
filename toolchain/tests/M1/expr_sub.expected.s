                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from expr_sub.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
main_stkok
                LDA     #10
                SEC
                SBC     #7
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
