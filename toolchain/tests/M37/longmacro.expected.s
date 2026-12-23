                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from longmacro.c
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
                ASL
                TAX
                LDA:    lm_tab,X
                PHA
                LDA     #1
                ASL
                TAX
                LDA:    lm_tab,X
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                SEC
                SBC     #41
                STA     _fcc_img0
                LDA     #21
                ASL
                CMP     #42
                BEQ     _longmacro_L0
                LDA     #0
                STA     _fcc_img0
_longmacro_L0
                LDA     _fcc_img0
                PLX
                RTL
main_FRAMESIZE   EQU     2
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
