                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from commast.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_img16
                PEI     _fcc_img17
                TSC
                SEC
                SBC     #main_FRAMESIZE-4
main_stkok        TCS
                LDA     #0
                STA     13,S   ; fccstk d=0 b=13
                LDA     #3
                STA     _tty_ch
                LDA     #8
                STA     _tty+0
                LDA     #0
                STA     5,S   ; fccstk d=0 b=5
                LDA     #0
                STA     7,S   ; fccstk d=0 b=7
                LDA     #5
                STA     5,S   ; fccstk d=0 b=5
                LDA     #7
                STA     7,S   ; fccstk d=0 b=7
                LDA     5,S   ; fccstk d=0 b=5
                CMP     #5
                BNE     _commast_L0
                LDA     7,S   ; fccstk d=0 b=7
                CMP     #7
                BNE     _commast_L0
                LDA     13,S   ; fccstk d=0 b=13
                CLC
                ADC     #10
                STA     13,S   ; fccstk d=0 b=13
_commast_L0
                LDA     _tty+0
                ORA     #2
                STA     _tty+0
                LDA     #1
                STA     _rawmode
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_tty
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     _tty_ch
                PHA
                FGX2_FARCALL xstty
                PLY
                PLY
                PLY
                LDA     _tty+0
                CMP     #10
                BNE     _commast_L1
                LDA     _rawmode
                CMP     #1
                BNE     _commast_L1
                LDA     nxstty
                CMP     #1
                BNE     _commast_L1
                LDA     seen_flags
                CMP     #10
                BNE     _commast_L1
                LDA     13,S   ; fccstk d=0 b=13
                CLC
                ADC     #12
                STA     13,S   ; fccstk d=0 b=13
_commast_L1
                LDA     _tty+0
                AND     #65533
                STA     _tty+0
                LDA     #0
                STA     _rawmode
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_tty
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     _tty_ch
                PHA
                FGX2_FARCALL xstty
                PLY
                PLY
                PLY
                LDA     _tty+0
                CMP     #8
                BNE     _commast_L2
                LDA     _rawmode
                BNE     _commast_L2
                LDA     nxstty
                CMP     #2
                BNE     _commast_L2
                LDA     seen_flags
                CMP     #8
                BNE     _commast_L2
                LDA     13,S   ; fccstk d=0 b=13
                CLC
                ADC     #10
                STA     13,S   ; fccstk d=0 b=13
_commast_L2
                LDA     #4
                STA     gwin+0
                LDA     #6
                STA     gwin+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #gwin
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0+2
                STA     _fcc_img17
                LDA     _fcc_fpr0
                STA     _fcc_img16
                LDA     #0
                STA     9,S   ; fccstk d=0 b=9
                LDA     #0
                STA     11,S   ; fccstk d=0 b=11
                LDA     [_fcc_img16]
                STA     9,S   ; fccstk d=0 b=9
                LDA     _fcc_img17
                STA     _fcc_fpr0+2
                LDA     _fcc_img16
                STA     _fcc_fpr0
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     11,S   ; fccstk d=0 b=11
                LDA     9,S   ; fccstk d=0 b=9
                CMP     #4
                BNE     _commast_L3
                LDA     11,S   ; fccstk d=0 b=11
                CMP     #6
                BNE     _commast_L3
                LDA     13,S   ; fccstk d=0 b=13
                CLC
                ADC     #10
                STA     13,S   ; fccstk d=0 b=13
_commast_L3
                LDA     13,S   ; fccstk d=0 b=13
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                PLA
                STA     _fcc_img17
                PLA
                STA     _fcc_img16
                TYA
                RTL
main_FRAMESIZE   EQU     18
main_STKGUARD    EQU     0
                FGX2_EXPORT xstty
xstty            ENT
                PEI     _fcc_fb
                TSC
xstty_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                INC     nxstty
                LDA     10+xstty_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                STA     _fcc_fpr0+2
                LDA     8+xstty_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                STA     seen_flags
                LDA     6+xstty_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
xstty_FRAMESIZE   EQU     0
xstty_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 5
