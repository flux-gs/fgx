                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from u_div.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
main_stkok
                STZ     _fcc_long_hi
                LDA     #$9C40
                STA     va
                LDX     #1000
                STX     _fcc_tmp_b
                JSR     _fcc_divu16
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
