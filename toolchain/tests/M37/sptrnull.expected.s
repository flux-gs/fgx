                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from sptrnull.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
main_stkok
                LDA     gp+2
                AND     #$00FF
                ORA     gp
                BEQ     _sptrnull_L0
                LDA     #1
                RTL
_sptrnull_L0
                LDA     gq+2
                AND     #$00FF
                ORA     gq
                BEQ     _sptrnull_L1
                LDA     #2
                RTL
_sptrnull_L1
                LDA     ip+2
                AND     #$00FF
                ORA     ip
                BEQ     _sptrnull_L2
                LDA     #3
                RTL
_sptrnull_L2
                LDA     cpp+2
                AND     #$00FF
                ORA     cpp
                BEQ     _sptrnull_L3
                LDA     #4
                RTL
_sptrnull_L3
                LDX     #0
                LDA:    sentinel,X
                AND     #$00FF
                CMP     #1
                BNE     _sptrnull_L5
                LDX     #3
                LDA:    sentinel,X
                AND     #$00FF
                CMP     #4
                BEQ     _sptrnull_L4
_sptrnull_L5
                LDA     #5
                RTL
_sptrnull_L4
                LDA     #42
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
