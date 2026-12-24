                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from dot_ptr_pun.c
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
                LDA     #node
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0
                STA     p
                LDA     _fcc_fpr0+2
                STA     p+2
                LDA     p
                TAX
                STZ     _fcc_tmp_b
                TXA
                AND     _fcc_tmp_b
                STA     p
                TAX
                ORA     #42
                STA     p
                LDA     p+2
                STA     _fcc_fpr0+2
                LDA     p
                STA     _fcc_fpr0
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
