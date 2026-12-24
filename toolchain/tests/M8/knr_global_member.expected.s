                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from knr_global_member.c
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
                LDA     #storage
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0
                STA     t
                LDA     _fcc_fpr0+2
                STA     t+2
                STA     _fcc_fpr0+2
                LDA     t
                STA     _fcc_fpr0
                LDA     #20
                STA     [_fcc_fpr0]
                LDA     t+2
                STA     _fcc_fpr0+2
                LDA     t
                STA     _fcc_fpr0
                LDA     #0
                LDY     #2
                STA     [_fcc_fpr0],Y
                LDA     t+2
                STA     _fcc_fpr0+2
                LDA     t
                STA     _fcc_fpr0
                LDA     #22
                LDY     #4
                STA     [_fcc_fpr0],Y
                LDA     t+2
                STA     _fcc_fpr0+2
                LDA     t
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                PHA
                LDA     t+2
                STA     _fcc_fpr0+2
                LDA     t
                STA     _fcc_fpr0
                LDY     #4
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
