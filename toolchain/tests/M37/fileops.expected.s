                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from fileops.c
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
                STA     3,S   ; fccstk d=0 b=3
                LDA     #0
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #_fileops_S0
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL creat
                PLY
                PLY
                PLY
                STA     1,S   ; fccstk d=0 b=1
                CMP     #0
                BMI     _fileops_L0
                LDA     3,S   ; fccstk d=0 b=3
                TAX
                CLC
                ADC     #5
                STA     3,S   ; fccstk d=0 b=3
_fileops_L0
                LDA     #6
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #_fileops_S1
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     7,S   ; fccstk d=6 b=1
                PHA
                FGX2_FARCALL write
                PLY
                PLY
                PLY
                PLY
                TAX
                CMP     #6
                BNE     _fileops_L1
                LDA     3,S   ; fccstk d=0 b=3
                TAX
                CLC
                ADC     #5
                STA     3,S   ; fccstk d=0 b=3
_fileops_L1
                LDA     1,S   ; fccstk d=0 b=1
                PHA
                FGX2_FARCALL close
                PLY
                CMP     #0
                BNE     _fileops_L2
                LDA     3,S   ; fccstk d=0 b=3
                TAX
                CLC
                ADC     #4
                STA     3,S   ; fccstk d=0 b=3
_fileops_L2
                LDA     #0
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #_fileops_S0
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL open
                PLY
                PLY
                PLY
                STA     1,S   ; fccstk d=0 b=1
                CMP     #0
                BMI     _fileops_L3
                LDA     3,S   ; fccstk d=0 b=3
                TAX
                CLC
                ADC     #5
                STA     3,S   ; fccstk d=0 b=3
_fileops_L3
                LDA     #0
                PHA
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$0002
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     7,S   ; fccstk d=6 b=1
                PHA
                FGX2_FARCALL lseek
                PLY
                PLY
                PLY
                PLY
                PHA
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$0002
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_long_b_lo
                LDX     _fcc_long_b_hi
                STX     _fcc_long_hi
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                CMP     _fcc_long_b_lo
                BNE     _fileops_L4
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _fileops_L4
                LDA     3,S   ; fccstk d=0 b=3
                TAX
                CLC
                ADC     #5
                STA     3,S   ; fccstk d=0 b=3
_fileops_L4
                LDA     #4
                PHA
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                CLC
                ADC     #4
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     7,S   ; fccstk d=6 b=1
                PHA
                FGX2_FARCALL read
                PLY
                PLY
                PLY
                PLY
                TAX
                CMP     #4
                BNE     _fileops_L5
                LDA     3,S   ; fccstk d=0 b=3
                TAX
                CLC
                ADC     #5
                STA     3,S   ; fccstk d=0 b=3
_fileops_L5
                LDA     #4
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #_fileops_S2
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
                ADC     #4
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL memcmp
                TAY
                TSC
                CLC
                ADC     #10
                TCS
                TYA
                BNE     _fileops_L6
                LDA     3,S   ; fccstk d=0 b=3
                TAX
                CLC
                ADC     #5
                STA     3,S   ; fccstk d=0 b=3
_fileops_L6
                LDA     1,S   ; fccstk d=0 b=1
                PHA
                FGX2_FARCALL close
                PLY
                LDA     #0
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #_fileops_S3
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL open
                PLY
                PLY
                PLY
                CMP     #$FFFF
                BNE     _fileops_L7
                LDA     3,S   ; fccstk d=0 b=3
                TAX
                CLC
                ADC     #3
                STA     3,S   ; fccstk d=0 b=3
_fileops_L7
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #_fileops_S0
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL unlink
                PLY
                PLY
                CMP     #0
                BNE     _fileops_L8
                LDA     3,S   ; fccstk d=0 b=3
                TAX
                CLC
                ADC     #3
                STA     3,S   ; fccstk d=0 b=3
_fileops_L8
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                CLC
                ADC     #20
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL getwd
                PLY
                PLY
                CMP     #0
                BEQ     _fileops_L9
                LDA     3,S   ; fccstk d=0 b=3
                TAX
                CLC
                ADC     #2
                STA     3,S   ; fccstk d=0 b=3
_fileops_L9
                LDA     3,S   ; fccstk d=0 b=3
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     148
main_STKGUARD    EQU     1
                FGX2_RELOC_COUNT 13
