                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from memccpyops.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #main_FRAMESIZE
                DO      main_STKGUARD
                BCC     main_stkovf
                CMP     _fcc_stkfloor
                BCS     main_stkok
main_stkovf       JMP     _fcc_stkoflow
                FIN
main_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #0
                STA     13,S   ; fccstk d=0 b=13
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #_memccpyops_S0
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                CLC
                ADC     #0
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL strcpy
                PLY
                PLY
                PLY
                PLY
                LDA     #8
                PHA
                LDA     #58
                PHA
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                CLC
                ADC     #0
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #mcc_dst
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL memccpy
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     _fcc_fpr0+2
                STA     11,S   ; fccstk d=0 b=11
                LDA     _fcc_fpr0
                STA     9,S   ; fccstk d=0 b=9
                LDA     #3
                CLC
                ADC     #mcc_dst
                STA     _fcc_fpr1
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr1+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BNE     _memccpyops_L0
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BNE     _memccpyops_L0
                LDA     13,S   ; fccstk d=0 b=13
                CLC
                ADC     #14
                STA     13,S   ; fccstk d=0 b=13
_memccpyops_L0
                LDA     #0
                TAX
                LDA:    mcc_dst,X
                AND     #$00FF
                TAX
                CMP     #97
                BNE     _memccpyops_L1
                LDA     #2
                TAX
                LDA:    mcc_dst,X
                AND     #$00FF
                TAX
                CMP     #58
                BNE     _memccpyops_L1
                LDA     #3
                TAX
                LDA:    mcc_dst,X
                AND     #$00FF
                BNE     _memccpyops_L1
                LDA     13,S   ; fccstk d=0 b=13
                TAX
                CLC
                ADC     #14
                STA     13,S   ; fccstk d=0 b=13
_memccpyops_L1
                LDA     #5
                PHA
                LDA     #122
                PHA
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                CLC
                ADC     #0
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     #8
                CLC
                ADC     #mcc_dst
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL memccpy
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BNE     _memccpyops_L2
                LDA     #12
                TAX
                LDA:    mcc_dst,X
                AND     #$00FF
                TAX
                CMP     #100
                BNE     _memccpyops_L2
                LDA     13,S   ; fccstk d=0 b=13
                TAX
                CLC
                ADC     #14
                STA     13,S   ; fccstk d=0 b=13
_memccpyops_L2
                LDA     13,S   ; fccstk d=0 b=13
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     14
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 5
