                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from strsub.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
                PHA
                PHA
                DO      main_STKGUARD
                BCC     main_stkovf
                CMP     _fcc_stkfloor
                BCS     main_stkok
main_stkovf       JMP     _fcc_stkoflow
                FIN
main_stkok
                LDA     #3
                STA     idx
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_strsub_S0
                STA     _fcc_fpr0
                LDA     idx
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                STA     1,S   ; fccstk d=0 b=1
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_strsub_S0
                STA     _fcc_fpr0
                LDA     #0
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                STA     3,S   ; fccstk d=0 b=3
                LDA     1,S   ; fccstk d=0 b=1
                CMP     #54
                BEQ     _strsub_L0
                LDA     #1
                PLX
                PLX
                RTL
_strsub_L0
                LDA     3,S   ; fccstk d=0 b=3
                CMP     #48
                BEQ     _strsub_L1
                LDA     #2
                PLX
                PLX
                RTL
_strsub_L1
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_strsub_S1
                STA     _fcc_fpr0
                LDA     #2
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                CMP     #67
                BEQ     _strsub_L2
                LDA     #3
                PLX
                PLX
                RTL
_strsub_L2
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_strsub_S2
                STA     _fcc_fpr0
                LDA     idx
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                CMP     #122
                BEQ     _strsub_L3
                LDA     #4
                PLX
                PLX
                RTL
_strsub_L3
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_strsub_S0
                STA     _fcc_fpr0
                LDA     idx
                INC
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                CMP     #49
                BEQ     _strsub_L4
                LDA     #5
                PLX
                PLX
                RTL
_strsub_L4
                LDA     #42
                PLX
                PLX
                RTL
main_FRAMESIZE   EQU     4
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
