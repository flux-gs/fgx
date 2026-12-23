                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from sizeof_deref_chain.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
                PHA
                PHA
                DO      main_STKGUARD
                BCC     main_stkovf
                CMP     _fcc_stkfloor
                BCS     main_stkok
main_stkovf       JMP     _fcc_stkoflow
                FIN
main_stkok
                LDA     #0
                STA     1,S   ; fccstk d=0 b=1
                LDA     #0
                STA     3,S   ; fccstk d=0 b=3
                LDA     1,S   ; fccstk d=0 b=1
                PEA     2
                PLA
                CLC
                ADC     #4
                CLC
                ADC     #6
                CLC
                ADC     #4
                INC
                CLC
                ADC     #6
                ASL
                SEC
                SBC     #4
                PLX
                PLX
                RTL
main_FRAMESIZE   EQU     4
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
