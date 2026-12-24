                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from biginit.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
main_stkok
                LDX     #0
                LDA:    a,X
                CMP     #3
                BEQ     _biginit_L0
                LDA     #1
                RTL
_biginit_L0
                LDX     #2
                LDA:    a,X
                CMP     #10
                BEQ     _biginit_L1
                LDA     #2
                RTL
_biginit_L1
                LDX     #2198
                LDA:    a,X
                PHA
                LDA     #7693
                CLC
                ADC     #3
                AND     #127
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BEQ     _biginit_L2
                LDA     #3
                RTL
_biginit_L2
                LDX     #2046
                LDA:    a,X
                PHA
                LDA     #7161
                CLC
                ADC     #3
                AND     #127
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BEQ     _biginit_L3
                LDA     #4
                RTL
_biginit_L3
                LDX     #2048
                LDA:    a,X
                PHA
                LDA     #7168
                CLC
                ADC     #3
                AND     #127
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BEQ     _biginit_L4
                LDA     #5
                RTL
_biginit_L4
                LDA     #42
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
