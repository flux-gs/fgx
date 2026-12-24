                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from miscops.c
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
                STA     7,S   ; fccstk d=0 b=7
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_miscops_S0
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL atoi
                PLY
                PLY
                CMP     #$FFD6
                BNE     _miscops_L0
                LDA     7,S   ; fccstk d=0 b=7
                TAX
                CLC
                ADC     #6
                STA     7,S   ; fccstk d=0 b=7
_miscops_L0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_miscops_S1
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL atol
                PLY
                PLY
                LDX     #34464
                STX     _fcc_long_b_lo
                LDX     #1
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _miscops_L1
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _miscops_L1
                LDA     7,S   ; fccstk d=0 b=7
                TAX
                CLC
                ADC     #6
                STA     7,S   ; fccstk d=0 b=7
_miscops_L1
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_miscops_S2
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL getenv
                PLY
                PLY
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BNE     _miscops_L2
                LDA     7,S   ; fccstk d=0 b=7
                TAX
                CLC
                ADC     #6
                STA     7,S   ; fccstk d=0 b=7
_miscops_L2
                PEA     9
                LDA     #30000
                PHA
                FGX2_FARCALL kill
                PLY
                PLY
                CMP     #$FFFF
                BNE     _miscops_L3
                LDA     7,S   ; fccstk d=0 b=7
                TAX
                CLC
                ADC     #6
                STA     7,S   ; fccstk d=0 b=7
_miscops_L3
                LDA     #1
                PHA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PEI     _fcc_fpr0+2
                PHA
                LDA     #$FFFF
                PHA
                FGX2_FARCALL waitpid
                PLY
                PLY
                PLY
                PLY
                CMP     #$FFFF
                BNE     _miscops_L4
                LDA     7,S   ; fccstk d=0 b=7
                TAX
                CLC
                ADC     #6
                STA     7,S   ; fccstk d=0 b=7
_miscops_L4
                FGX2_FARCALL ticks
                STA     3,S   ; fccstk d=0 b=3
                LDA     #0
                PHA
                LDA     #128
                PHA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #8
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL getfsstat
                PLY
                PLY
                PLY
                PLY
                TAX
                SEC
                SBC     #1
                BVC     _miscops_L6
                EOR     #$8000
_miscops_L6
                BMI     _miscops_L5
                LDA     7,S   ; fccstk d=0 b=7
                TAX
                CLC
                ADC     #6
                STA     7,S   ; fccstk d=0 b=7
_miscops_L5
                FGX2_FARCALL ticks
                STA     5,S   ; fccstk d=0 b=5
                SEC
                SBC     3,S   ; fccstk d=0 b=3
                BMI     _miscops_L7
                LDA     7,S   ; fccstk d=0 b=7
                TAX
                CLC
                ADC     #6
                STA     7,S   ; fccstk d=0 b=7
_miscops_L7
                LDA     7,S   ; fccstk d=0 b=7
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     136
main_STKGUARD    EQU     1
                FGX2_RELOC_COUNT 10
