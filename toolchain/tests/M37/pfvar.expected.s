                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from pfvar.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT streq
streq            ENT
                PHA
streq_stkok
                LDA     4+streq_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_img1
                LDA     6+streq_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_img2
                LDA     8+streq_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_img3
                LDA     10+streq_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                STA     _fcc_img4
                LDA     #0
                STA     _fcc_img0
_pfvar_L0
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img2
                STA     _fcc_ptr+2
                LDA     _fcc_img1
                PHA
                LDA     _fcc_img0
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                BEQ     _pfvar_L1
                LDA     _fcc_img2
                STA     _fcc_ptr+2
                LDA     _fcc_img1
                PHA
                LDA     _fcc_img0
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                PHA
                LDA     _fcc_img4
                STA     _fcc_ptr+2
                LDA     _fcc_img3
                PHA
                LDA     _fcc_img0
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BNE     _pfvar_L1
                INC     _fcc_img0
                BRA     _pfvar_L0
_pfvar_L1
                LDA     _fcc_img2
                STA     _fcc_ptr+2
                LDA     _fcc_img1
                PHA
                LDA     _fcc_img0
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                PHA
                LDA     _fcc_img4
                STA     _fcc_ptr+2
                LDA     _fcc_img3
                PHA
                LDA     _fcc_img0
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                STA     _fcc_tmp_b
                PLA
                JSR     _fcc_eq16
                PLX
                RTL
streq_FRAMESIZE   EQU     2
streq_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                TSC
                SEC
                SBC     #main_FRAMESIZE
main_stkok        TCS
                LDA     #0
                STA     1,S   ; fccstk d=0 b=1
                LDA     #81
                STA     5,S   ; fccstk d=0 b=5
                LDA     #16376
                STA     _fcc_q3
                STZ     _fcc_q2
                STZ     _fcc_long_hi
                LDA     #0
                FGX2_FARCALL _fcc_dtof
                STA     7,S   ; fccstk d=0 b=7
                TAY
                LDA     _fcc_long_hi
                STA     9,S   ; fccstk d=0 b=9
                TYA
                LDA     #16344
                STA     _fcc_q3
                STZ     _fcc_q2
                STZ     _fcc_long_hi
                LDA     #0
                FGX2_FARCALL _fcc_dtof
                STA     11,S   ; fccstk d=0 b=11
                TAY
                LDA     _fcc_long_hi
                STA     13,S   ; fccstk d=0 b=13
                TYA
                PEA     11
                PEA     10
                PEA     9
                PEA     8
                PEA     7
                PEA     6
                PEA     5
                PEA     4
                PEA     3
                PEA     2
                LDA     #1
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pfvar_S0
                PEI     _fcc_fpr0+2
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #buf
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL sprintf
                TSC
                CLC
                ADC     #30
                TCS
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pfvar_S1
                PEI     _fcc_fpr0+2
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #buf
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL streq
                PLY
                PLY
                PLY
                PLY
                CMP     #0
                BEQ     _pfvar_L2
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #6
                STA     1,S   ; fccstk d=0 b=1
_pfvar_L2
                LDA     #12345
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pfvar_S2
                PEI     _fcc_fpr0+2
                PHA
                LDA     #4
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #buf
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL snprintf
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                STA     3,S   ; fccstk d=0 b=3
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pfvar_S3
                PEI     _fcc_fpr0+2
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #buf
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL streq
                PLY
                PLY
                PLY
                PLY
                CMP     #0
                BEQ     _pfvar_L3
                LDA     3,S   ; fccstk d=0 b=3
                CMP     #5
                BNE     _pfvar_L3
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #8
                STA     1,S   ; fccstk d=0 b=1
_pfvar_L3
                PEA     7
                PEA     4
                PEA     42
                LDA     #5
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pfvar_S4
                PEI     _fcc_fpr0+2
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #buf
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL sprintf
                TSC
                CLC
                ADC     #16
                TCS
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pfvar_S5
                PEI     _fcc_fpr0+2
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #buf
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL streq
                PLY
                PLY
                PLY
                PLY
                CMP     #0
                BEQ     _pfvar_L4
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #7
                STA     1,S   ; fccstk d=0 b=1
_pfvar_L4
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pfvar_S7
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pfvar_S6
                PEI     _fcc_fpr0+2
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #buf
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL sprintf
                TSC
                CLC
                ADC     #12
                TCS
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pfvar_S8
                PEI     _fcc_fpr0+2
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #buf
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL streq
                PLY
                PLY
                PLY
                PLY
                CMP     #0
                BEQ     _pfvar_L5
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #6
                STA     1,S   ; fccstk d=0 b=1
_pfvar_L5
                PEA     122
                LDA     7,S   ; fccstk d=2 b=5
                AND     #$00FF
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pfvar_S9
                PEI     _fcc_fpr0+2
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #buf
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL sprintf
                TSC
                CLC
                ADC     #12
                TCS
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pfvar_S10
                PEI     _fcc_fpr0+2
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #buf
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL streq
                PLY
                PLY
                PLY
                PLY
                CMP     #0
                BEQ     _pfvar_L6
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #5
                STA     1,S   ; fccstk d=0 b=1
_pfvar_L6
                LDA     9,S   ; fccstk d=0 b=9
                STA     _fcc_long_hi
                LDA     7,S   ; fccstk d=0 b=7
                FGX2_FARCALL _fcc_dfromf
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pfvar_S11
                PEI     _fcc_fpr0+2
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #buf
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL sprintf
                TSC
                CLC
                ADC     #16
                TCS
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pfvar_S12
                PEI     _fcc_fpr0+2
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #buf
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL streq
                PLY
                PLY
                PLY
                PLY
                CMP     #0
                BEQ     _pfvar_L7
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #4
                STA     1,S   ; fccstk d=0 b=1
_pfvar_L7
                LDA     13,S   ; fccstk d=0 b=13
                STA     _fcc_long_hi
                LDA     11,S   ; fccstk d=0 b=11
                FGX2_FARCALL _fcc_dfromf
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pfvar_S13
                PEI     _fcc_fpr0+2
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #buf
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL sprintf
                TSC
                CLC
                ADC     #16
                TCS
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pfvar_S14
                PEI     _fcc_fpr0+2
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #buf
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL streq
                PLY
                PLY
                PLY
                PLY
                CMP     #0
                BEQ     _pfvar_L8
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #3
                STA     1,S   ; fccstk d=0 b=1
_pfvar_L8
                LDA     #7
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pfvar_S15
                PEI     _fcc_fpr0+2
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #buf
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL sprintf
                TAY
                TSC
                CLC
                ADC     #10
                TCS
                TYA
                STA     3,S   ; fccstk d=0 b=3
                CMP     #4
                BNE     _pfvar_L9
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #3
                STA     1,S   ; fccstk d=0 b=1
_pfvar_L9
                LDA     1,S   ; fccstk d=0 b=1
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                TYA
                RTL
main_FRAMESIZE   EQU     14
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 22
]__lc_fltused   =       1
