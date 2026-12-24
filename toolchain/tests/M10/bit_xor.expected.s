                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from bit_xor.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
                PHA
                PHA
main_stkok
                LDA     #63
                STA     1,S   ; fccstk d=0 b=1
                LDA     #21
                STA     3,S   ; fccstk d=0 b=3
                LDA     1,S   ; fccstk d=0 b=1
                EOR     3,S   ; fccstk d=0 b=3
                PLX
                PLX
                RTL
main_FRAMESIZE   EQU     4
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
