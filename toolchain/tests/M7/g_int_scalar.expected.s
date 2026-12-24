                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from g_int_scalar.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
main_stkok
                LDA     #42
                STA     g_n
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
