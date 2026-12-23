                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from ptr_global_nested_cast_init.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
                DO      main_STKGUARD
                BCC     main_stkovf
                CMP     _fcc_stkfloor
                BCS     main_stkok
main_stkovf       JMP     _fcc_stkoflow
                FIN
main_stkok
                LDA     bloktop+2
                STA     _fcc_fpr0+2
                LDA     bloktop
                STA     _fcc_fpr0
                LDA     #42
                STA     [_fcc_fpr0]
                LDA     #0
                ASL
                ASL
                CLC
                ADC     #endarr
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     [_fcc_fpr0]
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
