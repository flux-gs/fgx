                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from escapes.c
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
                LDA     #8
                CLC
                ADC     #12
                CLC
                ADC     #11
                CLC
                ADC     #7
                CLC
                ADC     #4
                STA     1,S   ; fccstk d=0 b=1
                PLX
                RTL
main_FRAMESIZE   EQU     2
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
