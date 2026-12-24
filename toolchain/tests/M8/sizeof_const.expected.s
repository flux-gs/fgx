                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from sizeof_const.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
                PHA
main_stkok
                LDA     #8
                STA     1,S   ; fccstk d=0 b=1
                LDA     nb
                CLC
                ADC     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #24
                PLX
                RTL
main_FRAMESIZE   EQU     2
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
