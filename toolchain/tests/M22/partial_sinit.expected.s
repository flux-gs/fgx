                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from partial_sinit.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
main_stkok
                LDA     tbl
                PHA
                LDA     tbl+2
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                CMP     #109
                BEQ     _partial_sinit_L0
                LDA     #1
                RTL
_partial_sinit_L0
                LDA     tbl+4
                CMP     #10
                BEQ     _partial_sinit_L1
                LDA     #2
                RTL
_partial_sinit_L1
                LDA     tbl+14
                CMP     #5
                BEQ     _partial_sinit_L2
                LDA     #3
                RTL
_partial_sinit_L2
                LDA     tbl+16
                PHA
                LDA     tbl+18
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BEQ     _partial_sinit_L3
                LDA     #4
                RTL
_partial_sinit_L3
                LDA     tbl+20
                BEQ     _partial_sinit_L4
                LDA     #5
                RTL
_partial_sinit_L4
                LDA     tbl+22
                BEQ     _partial_sinit_L5
                LDA     #6
                RTL
_partial_sinit_L5
                LDA     #42
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
