                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from partial_sinit.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
                DO      main_STKGUARD
                BCC     main_stkovf
                CMP     _fcc_stkfloor
                BCS     main_stkok
main_stkovf       JMP     _fcc_stkoflow
                FIN
main_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #0
                ASL
                ASL
                ASL
                CLC
                ADC     #tbl
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     [_fcc_fpr0]
                PHA
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     #0
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                TAX
                CMP     #109
                BEQ     _partial_sinit_L0
                LDA     #1
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_partial_sinit_L0
                LDA     #0
                ASL
                ASL
                ASL
                CLC
                ADC     #tbl
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDY     #4
                LDA     [_fcc_fpr0],Y
                TAX
                CMP     #10
                BEQ     _partial_sinit_L1
                LDA     #2
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_partial_sinit_L1
                LDA     #1
                ASL
                ASL
                ASL
                CLC
                ADC     #tbl
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDY     #6
                LDA     [_fcc_fpr0],Y
                TAX
                CMP     #5
                BEQ     _partial_sinit_L2
                LDA     #3
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_partial_sinit_L2
                LDA     #2
                ASL
                ASL
                ASL
                CLC
                ADC     #tbl
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     [_fcc_fpr0]
                PHA
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BEQ     _partial_sinit_L3
                LDA     #4
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_partial_sinit_L3
                LDA     #2
                ASL
                ASL
                ASL
                CLC
                ADC     #tbl
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDY     #4
                LDA     [_fcc_fpr0],Y
                BEQ     _partial_sinit_L4
                LDA     #5
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_partial_sinit_L4
                LDY     #6
                LDA     [_fcc_fpr0],Y
                BEQ     _partial_sinit_L5
                LDA     #6
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_partial_sinit_L5
                LDA     #42
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
