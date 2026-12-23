                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from castsubsto.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
                PHA
                DO      main_STKGUARD
                BCC     main_stkovf
                CMP     _fcc_stkfloor
                BCS     main_stkok
main_stkovf       JMP     _fcc_stkoflow
                FIN
main_stkok
                LDA     #0
                STA     _fcc_img0
_castsubsto_L0
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img0
                SEC
                SBC     #8
                BVC     _castsubsto_L3
                EOR     #$8000
_castsubsto_L3
                BPL     _castsubsto_L2
                LDA     _fcc_img0
                CLC
                ADC     #words
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_img0
                TAX
                CLC
                ADC     #1
                AND     #$00FF
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
_castsubsto_L1
                INC     _fcc_img0
                BRA     _castsubsto_L0
_castsubsto_L2
                LDA     #0
                CLC
                ADC     #words
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     [_fcc_fpr0]
                AND     #$00FF
                CMP     #1
                BEQ     _castsubsto_L4
                LDA     #1
                PLX
                RTL
_castsubsto_L4
                LDA     #7
                CLC
                ADC     #words
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     [_fcc_fpr0]
                AND     #$00FF
                CMP     #8
                BEQ     _castsubsto_L5
                LDA     #2
                PLX
                RTL
_castsubsto_L5
                LDA     #5
                CLC
                ADC     #words
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     [_fcc_fpr0]
                AND     #$00FF
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                PLX
                RTL
main_FRAMESIZE   EQU     2
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
