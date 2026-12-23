                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from krvarptr.c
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
                LDA     #7
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_krvarptr_S0
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL msgish
                PLY
                PLY
                PLY
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_EXPORT msgish
msgish            ENT
                DO      msgish_STKGUARD
                BCC     msgish_stkovf
                CMP     _fcc_stkfloor
                BCS     msgish_stkok
msgish_stkovf       JMP     _fcc_stkoflow
                FIN
msgish_stkok
                DO      6+msgish_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+msgish_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+msgish_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_ptr+2
                DO      4+msgish_FRAMESIZE/256
                TSC
                CLC
                ADC     #4+msgish_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     4+msgish_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                FIN
                PHA
                LDA     #0
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                RTL
msgish_FRAMESIZE   EQU     0
msgish_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 4
