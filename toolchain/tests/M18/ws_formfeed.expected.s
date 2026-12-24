                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from ws_formfeed.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT a
a            ENT
a_stkok
                LDA     #40
                RTL
a_FRAMESIZE   EQU     0
a_STKGUARD    EQU     0
                FGX2_EXPORT b
b            ENT
b_stkok
                LDA     #2
                RTL
b_FRAMESIZE   EQU     0
b_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
main_stkok
                FGX2_FARCALL a
                PHA
                FGX2_FARCALL b
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 6
