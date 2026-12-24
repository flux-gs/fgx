                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from sys_inc.c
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
                LDA     #_iob+16
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_sys_inc_S0
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL fputs
                PLY
                PLY
                PLY
                PLY
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_sys_inc_S1
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL strlen
                PLY
                PLY
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_sys_inc_S2
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL strlen
                PLY
                PLY
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                TAX
                CLC
                ADC     #32
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 5
