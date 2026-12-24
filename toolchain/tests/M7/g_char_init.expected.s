                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from g_char_init.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
main_stkok
                LDA     g_c
                AND     #$00FF
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
