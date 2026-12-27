                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from compound_add.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
                PHA
main_stkok
                LDA     #21
                CLC
                ADC     #21
                STA     _fcc_img0
                PLX
                RTL
main_FRAMESIZE   EQU     2
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
