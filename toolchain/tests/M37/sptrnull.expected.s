                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from sptrnull.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #main_FRAMESIZE
                DO      main_STKGUARD
                BCC     main_stkovf
                CMP     _fcc_stkfloor
                BCS     main_stkok
main_stkovf       JMP     _fcc_stkoflow
                FIN
main_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     gp+2
                AND     #$00FF
                ORA     gp
                BEQ     _sptrnull_L0
                LDA     #1
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_sptrnull_L0
                LDA     gq+2
                AND     #$00FF
                ORA     gq
                BEQ     _sptrnull_L1
                LDA     #2
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_sptrnull_L1
                LDA     ip+2
                AND     #$00FF
                ORA     ip
                BEQ     _sptrnull_L2
                LDA     #3
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_sptrnull_L2
                LDA     cpp+2
                AND     #$00FF
                ORA     cpp
                BEQ     _sptrnull_L3
                LDA     #4
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_sptrnull_L3
                LDA     #0
                TAX
                LDA:    sentinel,X
                AND     #$00FF
                TAX
                CMP     #1
                BNE     _sptrnull_L5
                LDA     #3
                TAX
                LDA:    sentinel,X
                AND     #$00FF
                TAX
                CMP     #4
                BEQ     _sptrnull_L4
_sptrnull_L5
                LDA     #5
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_sptrnull_L4
                LDA     #42
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
