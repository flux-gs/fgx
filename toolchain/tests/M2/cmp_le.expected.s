                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from cmp_le.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
main_stkok
                LDX     #5
                LDA     #5
                STA     _fcc_tmp_b
                TXA
                JSR     _fcc_les16
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
