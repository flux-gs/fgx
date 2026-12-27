                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from chain_elem.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
main_stkok
                LDA     #5
                SEP     #$20
                MX      %10
                STA     b
                REP     #$20
                MX      %00
                AND     #$00FF
                SEP     #$20
                MX      %10
                STA     a+0
                REP     #$20
                MX      %00
                LDA     #3
                STA     q
                STA     p+0
                LDX     #0
                LDA:    a,X
                AND     #$00FF
                PHA
                LDX     #0
                LDA:    b,X
                AND     #$00FF
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                PHA
                LDX     #0
                LDA:    p,X
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                PHA
                LDX     #0
                LDA:    q,X
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
