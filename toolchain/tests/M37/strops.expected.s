                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from strops.c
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
                STA     1,S   ; fccstk d=0 b=1
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_strops_S0
                PEI     _fcc_fpr0+2
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #g1
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL strcpy
                PLY
                PLY
                PLY
                PLY
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_strops_S1
                PEI     _fcc_fpr0+2
                PHA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                INC
                INC
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL strcpy
                PLY
                PLY
                PLY
                PLY
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_strops_S2
                PEI     _fcc_fpr0+2
                PHA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                INC
                INC
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL strcat
                PLY
                PLY
                PLY
                PLY
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                INC
                INC
                PEI     _fcc_fpr0+2
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #g1
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL strcmp
                PLY
                PLY
                PLY
                PLY
                CMP     #0
                BNE     _strops_L0
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #5
                STA     1,S   ; fccstk d=0 b=1
_strops_L0
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #g1
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL strlen
                PLY
                PLY
                TAX
                CMP     #5
                BNE     _strops_L1
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #5
                STA     1,S   ; fccstk d=0 b=1
_strops_L1
                LDA     #3
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_strops_S3
                PEI     _fcc_fpr0+2
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #g1
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL strncmp
                TAY
                TSC
                CLC
                ADC     #10
                TCS
                TYA
                BNE     _strops_L2
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #5
                STA     1,S   ; fccstk d=0 b=1
_strops_L2
                LDA     #4
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_strops_S3
                PEI     _fcc_fpr0+2
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #g1
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL strncmp
                TAY
                TSC
                CLC
                ADC     #10
                TCS
                TYA
                BPL     _strops_L3
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #5
                STA     1,S   ; fccstk d=0 b=1
_strops_L3
                LDA     #8
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #g1
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #g2
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL strncpy
                TSC
                CLC
                ADC     #10
                TCS
                LDX     #5
                LDA:    g2,X
                AND     #$00FF
                BNE     _strops_L4
                LDX     #7
                LDA:    g2,X
                AND     #$00FF
                BNE     _strops_L4
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #5
                STA     1,S   ; fccstk d=0 b=1
_strops_L4
                LDA     #6
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #g2
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #g1
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL memcmp
                TAY
                TSC
                CLC
                ADC     #10
                TCS
                TYA
                BNE     _strops_L5
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #5
                STA     1,S   ; fccstk d=0 b=1
_strops_L5
                LDA     #108
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #g1
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL strchr
                PLY
                PLY
                PLY
                LDA     #2
                CLC
                ADC     #g1
                STA     _fcc_fpr1
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BNE     _strops_L6
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BNE     _strops_L6
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #5
                STA     1,S   ; fccstk d=0 b=1
_strops_L6
                LDA     #108
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #g1
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL strrchr
                PLY
                PLY
                PLY
                LDA     #3
                CLC
                ADC     #g1
                STA     _fcc_fpr1
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BNE     _strops_L7
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BNE     _strops_L7
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #4
                STA     1,S   ; fccstk d=0 b=1
_strops_L7
                LDA     #122
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #g1
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL strchr
                PLY
                PLY
                PLY
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BNE     _strops_L8
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                INC
                INC
                STA     1,S   ; fccstk d=0 b=1
_strops_L8
                LDA     #0
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #g1
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL strrchr
                PLY
                PLY
                PLY
                LDA     #5
                CLC
                ADC     #g1
                STA     _fcc_fpr1
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BNE     _strops_L9
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BNE     _strops_L9
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                INC
                STA     1,S   ; fccstk d=0 b=1
_strops_L9
                LDA     1,S   ; fccstk d=0 b=1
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
                FGX2_RELOC_COUNT 15
