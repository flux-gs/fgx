                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from cmp_lt.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
main_stkok
                LDA     #$FFFF
                TAX
                STZ     _fcc_tmp_b
                TXA
                JSR     _fcc_lts16
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
