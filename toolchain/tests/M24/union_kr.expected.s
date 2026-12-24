                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from union_kr.c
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
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #pool
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0
                STA     rep
                LDA     _fcc_fpr0+2
                STA     rep+2
                STA     _fcc_fpr0+2
                LDA     rep
                STA     _fcc_fpr0
                LDA     #2
                STA     [_fcc_fpr0]
                LDA     rep+2
                STA     _fcc_fpr0+2
                LDA     rep
                STA     _fcc_fpr0
                LDA     #6
                LDY     #6
                STA     [_fcc_fpr0],Y
                LDA     rep+2
                STA     _fcc_fpr0+2
                LDA     rep
                STA     _fcc_fpr0
                STZ     _fcc_fpr1
                STZ     _fcc_fpr1+2
                LDA     _fcc_fpr1
                LDY     #2
                STA     [_fcc_fpr0],Y
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr1+2
                LDY     #4
                STA     [_fcc_fpr0],Y
                REP     #$20
                MX      %00
                LDA     rep+2
                STA     _fcc_fpr0+2
                LDA     rep
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                PHA
                LDA     rep+2
                STA     _fcc_fpr0+2
                LDA     rep
                STA     _fcc_fpr0
                LDY     #6
                LDA     [_fcc_fpr0],Y
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
