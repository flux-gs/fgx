                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from cmp_eq.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
main_stkok
                LDX     #7
                LDA     #7
                STA     _fcc_tmp_b
                TXA
                JSR     _fcc_eq16
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
