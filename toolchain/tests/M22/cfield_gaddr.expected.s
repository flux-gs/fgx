                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from cfield_gaddr.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
main_stkok
                LDA     #42
                SEP     #$20
                MX      %10
                STA     gbuf+0
                REP     #$20
                MX      %00
                LDA     opts+6
                PHA
                LDA     opts+8
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #gbuf
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BNE     _cfield_gaddr_L1
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BEQ     _cfield_gaddr_L0
_cfield_gaddr_L1
                LDA     #1
                RTL
_cfield_gaddr_L0
                LDA     opts+16
                PHA
                LDA     opts+18
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BEQ     _cfield_gaddr_L2
                LDA     #2
                RTL
_cfield_gaddr_L2
                LDA     opts
                PHA
                LDA     opts+2
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                CMP     #97
                BEQ     _cfield_gaddr_L3
                LDA     #3
                RTL
_cfield_gaddr_L3
                LDA     opts+6
                PHA
                LDA     opts+8
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
