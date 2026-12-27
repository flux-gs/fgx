                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from castinit.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
main_stkok
                LDA     cq+2
                AND     #$00FF
                ORA     cq
                BEQ     _castinit_L0
                LDA     #1
                RTL
_castinit_L0
                LDA     #1
                STA     _fcc_fpr1
                STZ     _fcc_fpr1+2
                LDA     cx
                CMP     _fcc_fpr1
                BNE     _castinit_L2
                SEP     #$20
                MX      %10
                LDA     cx+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BEQ     _castinit_L1
_castinit_L2
                LDA     #2
                RTL
_castinit_L1
                LDA     #4
                STA     _fcc_fpr1
                STZ     _fcc_fpr1+2
                LDA     cv
                CMP     _fcc_fpr1
                BNE     _castinit_L4
                SEP     #$20
                MX      %10
                LDA     cv+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BEQ     _castinit_L3
_castinit_L4
                LDA     #3
                RTL
_castinit_L3
                LDA     gi
                CMP     #7
                BEQ     _castinit_L5
                LDA     #4
                RTL
_castinit_L5
                LDA     #42
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
