                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from lsf_global.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
main_stkok
                LDA     #$000F
                STA     _fcc_long_hi
                LDA     #$4240
                STA     gg+0
                TAY
                LDA     _fcc_long_hi
                STA     gg+2
                TYA
                LDA     #5
                STA     gg+4
                LDA     gg+2
                STA     _fcc_long_hi
                LDA     gg+0
                LDX     #34464
                STX     _fcc_long_b_lo
                LDX     #1
                STX     _fcc_long_b_hi
                JSR     _fcc_long_divs
                PHA
                LDA     gg+4
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
