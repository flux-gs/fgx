                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from lc_fopen_fail.c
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
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_lc_fopen_fail_S1
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_lc_fopen_fail_S0
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL fopen
                PLY
                PLY
                PLY
                PLY
                STA     1,S   ; fccstk d=0 b=1
                PLX
                RTL
main_FRAMESIZE   EQU     2
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 3
