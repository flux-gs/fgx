                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from castinit.c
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
                LDA     cq+2
                AND     #$00FF
                ORA     cq
                BEQ     _castinit_L0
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
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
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
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_castinit_L3
                LDA     gi
                TAX
                CMP     #7
                BEQ     _castinit_L5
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
_castinit_L5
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
