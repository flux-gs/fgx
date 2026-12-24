                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from void_par.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT seven
seven            ENT
seven_stkok
                LDA     #7
                RTL
seven_FRAMESIZE   EQU     0
seven_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
main_stkok
                FGX2_FARCALL seven
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 4
