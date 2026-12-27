                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from return_65535.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
main_stkok
                STZ     _fcc_long_hi
                LDA     #$FFFF
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
