                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from lc_errno.c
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
                STZ     errno
                LDA     #0
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_lc_errno_S0
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL open
                PLY
                PLY
                PLY
                STA     1,S   ; fccstk d=0 b=1
                CMP     #$FFFF
                BEQ     _lc_errno_L0
                LDA     #1
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_lc_errno_L0
                LDA     errno
                TAX
                CMP     #2
                BEQ     _lc_errno_L1
                LDA     #2
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_lc_errno_L1
                LDA     #0
                STA     errno
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_lc_errno_S1
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_lc_errno_S0
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL fopen
                PLY
                PLY
                PLY
                PLY
                STA     3,S   ; fccstk d=0 b=3
                CMP     #0
                BEQ     _lc_errno_L2
                LDA     #3
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_lc_errno_L2
                LDA     errno
                TAX
                CMP     #2
                BEQ     _lc_errno_L3
                LDA     #4
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_lc_errno_L3
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_lc_errno_S2
                PEI     _fcc_fpr0+2
                PHA
                LDA     #2
                PHA
                FGX2_FARCALL strerror
                PLY
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL strcmp
                PLY
                PLY
                PLY
                PLY
                CMP     #0
                BEQ     _lc_errno_L4
                LDA     #5
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_lc_errno_L4
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_lc_errno_S3
                PEI     _fcc_fpr0+2
                PHA
                LDA     #22
                PHA
                FGX2_FARCALL strerror
                PLY
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL strcmp
                PLY
                PLY
                PLY
                PLY
                CMP     #0
                BEQ     _lc_errno_L5
                LDA     #6
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_lc_errno_L5
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_lc_errno_S4
                PEI     _fcc_fpr0+2
                PHA
                LDA     #9999
                PHA
                FGX2_FARCALL strerror
                PLY
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL strcmp
                PLY
                PLY
                PLY
                PLY
                CMP     #0
                BEQ     _lc_errno_L6
                LDA     #7
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_lc_errno_L6
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_lc_errno_S5
                PEI     _fcc_fpr0+2
                PHA
                LDA     #51
                PHA
                FGX2_FARCALL strerror
                PLY
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL strcmp
                PLY
                PLY
                PLY
                PLY
                CMP     #0
                BEQ     _lc_errno_L7
                LDA     #8
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_lc_errno_L7
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_lc_errno_S6
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL perror
                PLY
                PLY
                LDA     #42
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     4
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 13
