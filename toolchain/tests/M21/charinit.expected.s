                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from charinit.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
main_stkok
                LDX     #9
                LDA:    buf,X
                AND     #$00FF
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
