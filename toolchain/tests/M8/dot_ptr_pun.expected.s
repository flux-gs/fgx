                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from dot_ptr_pun.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
main_stkok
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
                ORA     #42
                STA     p
                LDA     p
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
