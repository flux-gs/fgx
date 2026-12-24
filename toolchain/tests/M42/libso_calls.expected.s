                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from libso_calls.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT _libso_calls_helper
_libso_calls_helper            ENT
                PEI     _fcc_fb
                TSC
_libso_calls_helper_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     6+_libso_calls_helper_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                INC
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_libso_calls_helper_FRAMESIZE   EQU     0
_libso_calls_helper_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                TSC
                SEC
                SBC     #main_FRAMESIZE
main_stkok        TCS
                LDA     #3
                JSR     _fcc_long_from_int
                LDX     #0
                BIT     _fcc_long_hi
                BPL     *+5
                LDX     #$FFFF
                STX     _fcc_q2
                STX     _fcc_q3
                STA     1,S   ; fccstk d=0 b=1
                TAY
                LDA     _fcc_long_hi
                STA     3,S   ; fccstk d=0 b=3
                LDA     _fcc_q2
                STA     5,S   ; fccstk d=0 b=5
                LDA     _fcc_q3
                STA     7,S   ; fccstk d=0 b=7
                TYA
                LDA     #5
                JSR     _fcc_long_from_int
                LDX     #0
                BIT     _fcc_long_hi
                BPL     *+5
                LDX     #$FFFF
                STX     _fcc_q2
                STX     _fcc_q3
                STA     9,S   ; fccstk d=0 b=9
                TAY
                LDA     _fcc_long_hi
                STA     11,S   ; fccstk d=0 b=11
                LDA     _fcc_q2
                STA     13,S   ; fccstk d=0 b=13
                LDA     _fcc_q3
                STA     15,S   ; fccstk d=0 b=15
                TYA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _libc_blk_libso_calls
                CLC
                ADC     #0
                STA     _fcc_fpr0
                TAX
                FGX2_FARCALL setjmp
                CMP     #0
                BEQ     _libso_calls_L0
                LDA     #1
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                TYA
                RTL
_libso_calls_L0
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_q3
                LDA     5,S   ; fccstk d=0 b=5
                STA     _fcc_q2
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_long_hi
                LDA     1,S   ; fccstk d=0 b=1
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     23,S   ; fccstk d=8 b=15
                STA     _fcc_q3
                LDA     21,S   ; fccstk d=8 b=13
                STA     _fcc_q2
                LDA     19,S   ; fccstk d=8 b=11
                STA     _fcc_long_hi
                LDA     17,S   ; fccstk d=8 b=9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                LDX     _fcc_q2
                STX     _fcc_qb2
                LDX     _fcc_q3
                STX     _fcc_qb3
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_mul
                STA     1,S   ; fccstk d=0 b=1
                TAY
                LDA     _fcc_long_hi
                STA     3,S   ; fccstk d=0 b=3
                LDA     _fcc_q2
                STA     5,S   ; fccstk d=0 b=5
                LDA     _fcc_q3
                STA     7,S   ; fccstk d=0 b=7
                TYA
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_q3
                LDA     5,S   ; fccstk d=0 b=5
                STA     _fcc_q2
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_long_hi
                LDA     1,S   ; fccstk d=0 b=1
                PHA
                FGX2_FARCALL _libso_calls_helper
                PLY
                CMP     #16
                BNE     _libso_calls_L1
                LDA     #42
                BRA     _libso_calls_L2
_libso_calls_L1
                FGX2_FARCALL ext
_libso_calls_L2
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                TYA
                RTL
main_FRAMESIZE   EQU     16
main_STKGUARD    EQU     0
                FGX2_EXPORT ext
ext            ENT
                PEI     _fcc_fb
                TSC
ext_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #0
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
ext_FRAMESIZE   EQU     0
ext_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 8
