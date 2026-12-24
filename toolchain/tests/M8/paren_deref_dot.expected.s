                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from paren_deref_dot.c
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
                LDA     #a
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0
                STA     p
                LDA     _fcc_fpr0+2
                STA     p+2
                STA     _fcc_fpr0+2
                LDA     p
                STA     _fcc_fpr0
                LDA     #3
                STA     [_fcc_fpr0]
                LDA     p+2
                STA     _fcc_fpr0+2
                LDA     p
                STA     _fcc_fpr0
                LDA     #1
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     #4
                STA     [_fcc_fpr0]
                LDA     p+2
                STA     _fcc_fpr0+2
                LDA     p
                INC
                INC
                STA     q
                LDA     _fcc_fpr0+2
                STA     q+2
                STA     _fcc_fpr0+2
                LDA     q
                STA     _fcc_fpr0
                LDA     #5
                STA     [_fcc_fpr0]
                LDA     p+2
                STA     _fcc_fpr0+2
                LDA     p
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                PHA
                LDA     p+2
                STA     _fcc_fpr0+2
                LDA     p
                STA     _fcc_fpr0
                LDA     #1
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                PHA
                LDA     p+2
                STA     _fcc_fpr0+2
                LDA     p
                STA     _fcc_fpr0
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                PHA
                LDA     p+2
                STA     _fcc_fpr0+2
                LDA     p
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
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
