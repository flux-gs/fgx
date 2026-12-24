                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from static_ign.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
main_stkok
                LDA     _static_ign_g_n
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
