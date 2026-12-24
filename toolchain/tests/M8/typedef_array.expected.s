                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from typedef_array.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
main_stkok
                LDX     #0
                LDA:    greeting,X
                AND     #$00FF
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
