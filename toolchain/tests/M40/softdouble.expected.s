                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from softdouble.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT _softdouble_dpack
_softdouble_dpack            ENT
                PHA
_softdouble_dpack_stkok
                LDA     20+_softdouble_dpack_FRAMESIZE,S   ; fccstk d=0 b=20 fs
                STA     _fcc_q3
                LDA     18+_softdouble_dpack_FRAMESIZE,S   ; fccstk d=0 b=18 fs
                STA     _fcc_q2
                LDA     16+_softdouble_dpack_FRAMESIZE,S   ; fccstk d=0 b=16 fs
                STA     _fcc_long_hi
                LDA     14+_softdouble_dpack_FRAMESIZE,S   ; fccstk d=0 b=14 fs
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #0
                JSR     _fcc_long_from_int
                LDX     #0
                BIT     _fcc_long_hi
                BPL     *+5
                LDX     #$FFFF
                STX     _fcc_q2
                STX     _fcc_q3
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
                FGX2_FARCALL _fcc_ll_cmpu
                BEQ     *+7
                LDA     #0
                BRA     *+5
                LDA     #1
                BEQ     _softdouble_L0
                LDA     10+_softdouble_dpack_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                STA     _fcc_q3
                LDA     8+_softdouble_dpack_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_q2
                LDA     6+_softdouble_dpack_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_long_hi
                LDA     4+_softdouble_dpack_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                PLX
                RTL
_softdouble_L0
                LDA     12+_softdouble_dpack_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                CLC
                ADC     #1023
                STA     1,S   ; fccstk d=0 b=1
                CMP     #0
                BEQ     *+4
                BPL     _softdouble_L1
_softdouble_L2
                LDA     10+_softdouble_dpack_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                STA     _fcc_q3
                LDA     8+_softdouble_dpack_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_q2
                LDA     6+_softdouble_dpack_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_long_hi
                LDA     4+_softdouble_dpack_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                PLX
                RTL
_softdouble_L1
                LDA     1,S   ; fccstk d=0 b=1
                SEC
                SBC     #2047
                BVC     _softdouble_L4
                EOR     #$8000
_softdouble_L4
                BMI     _softdouble_L3
                LDA     10+_softdouble_dpack_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                STA     _fcc_q3
                LDA     8+_softdouble_dpack_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_q2
                LDA     6+_softdouble_dpack_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_long_hi
                LDA     4+_softdouble_dpack_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #32752
                STA     _fcc_q3
                STZ     _fcc_q2
                STZ     _fcc_long_hi
                STZ     _fcc_long_b_lo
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
                FGX2_FARCALL _fcc_ll_or
                PLX
                RTL
_softdouble_L3
                LDA     10+_softdouble_dpack_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                STA     _fcc_q3
                LDA     8+_softdouble_dpack_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_q2
                LDA     6+_softdouble_dpack_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_long_hi
                LDA     4+_softdouble_dpack_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     28+_softdouble_dpack_FRAMESIZE,S   ; fccstk d=8 b=20 fs
                STA     _fcc_q3
                LDA     26+_softdouble_dpack_FRAMESIZE,S   ; fccstk d=8 b=18 fs
                STA     _fcc_q2
                LDA     24+_softdouble_dpack_FRAMESIZE,S   ; fccstk d=8 b=16 fs
                STA     _fcc_long_hi
                LDA     22+_softdouble_dpack_FRAMESIZE,S   ; fccstk d=8 b=14 fs
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #15
                STA     _fcc_q3
                LDA     #65535
                STA     _fcc_q2
                LDA     #65535
                STA     _fcc_long_hi
                LDA     #65535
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
                FGX2_FARCALL _fcc_ll_and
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
                FGX2_FARCALL _fcc_ll_or
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     9,S   ; fccstk d=8 b=1
                LDX     #0
                STX     _fcc_long_hi
                STZ     _fcc_q2
                STZ     _fcc_q3
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #52
                STA     _fcc_long_b_lo
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_shl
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
                FGX2_FARCALL _fcc_ll_or
                PLX
                RTL
_softdouble_dpack_FRAMESIZE   EQU     2
_softdouble_dpack_STKGUARD    EQU     0
                FGX2_EXPORT _softdouble_dclass
_softdouble_dclass            ENT
                PEI     _fcc_img16
                PEI     _fcc_img17
                TSC
                SEC
                SBC     #_softdouble_dclass_FRAMESIZE-4
_softdouble_dclass_stkok        TCS
                LDA     20+_softdouble_dclass_FRAMESIZE,S   ; fccstk d=0 b=20 fs
                STA     _fcc_img16
                LDA     22+_softdouble_dclass_FRAMESIZE,S   ; fccstk d=0 b=22 fs
                STA     _fcc_img17
                LDA     14+_softdouble_dclass_FRAMESIZE,S   ; fccstk d=0 b=14 fs
                STA     _fcc_fpr0+2
                LDA     12+_softdouble_dclass_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                STA     _fcc_fpr0
                LDA     10+_softdouble_dclass_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                STA     _fcc_q3
                LDA     8+_softdouble_dclass_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_q2
                LDA     6+_softdouble_dclass_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_long_hi
                LDA     4+_softdouble_dclass_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #32768
                STA     _fcc_q3
                STZ     _fcc_q2
                STZ     _fcc_long_hi
                STZ     _fcc_long_b_lo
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
                FGX2_FARCALL _fcc_ll_and
                LDY     #0
                STA     [_fcc_fpr0],Y
                TAX
                LDA     _fcc_long_hi
                LDY     #2
                STA     [_fcc_fpr0],Y
                LDA     _fcc_q2
                LDY     #4
                STA     [_fcc_fpr0],Y
                LDA     _fcc_q3
                LDY     #6
                STA     [_fcc_fpr0],Y
                TXA
                LDA     10+_softdouble_dclass_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                STA     _fcc_q3
                LDA     8+_softdouble_dclass_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_q2
                LDA     6+_softdouble_dclass_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_long_hi
                LDA     4+_softdouble_dclass_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #52
                STA     _fcc_long_b_lo
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_shru
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #2047
                JSR     _fcc_long_from_int
                LDX     #0
                BIT     _fcc_long_hi
                BPL     *+5
                LDX     #$FFFF
                STX     _fcc_q2
                STX     _fcc_q3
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
                FGX2_FARCALL _fcc_ll_and
                STA     1,S   ; fccstk d=0 b=1
                LDA     10+_softdouble_dclass_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                STA     _fcc_q3
                LDA     8+_softdouble_dclass_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_q2
                LDA     6+_softdouble_dclass_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_long_hi
                LDA     4+_softdouble_dclass_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #15
                STA     _fcc_q3
                LDA     #65535
                STA     _fcc_q2
                LDA     #65535
                STA     _fcc_long_hi
                LDA     #65535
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
                FGX2_FARCALL _fcc_ll_and
                STA     3,S   ; fccstk d=0 b=3
                TAY
                LDA     _fcc_long_hi
                STA     5,S   ; fccstk d=0 b=5
                LDA     _fcc_q2
                STA     7,S   ; fccstk d=0 b=7
                LDA     _fcc_q3
                STA     9,S   ; fccstk d=0 b=9
                TYA
                LDA     1,S   ; fccstk d=0 b=1
                CMP     #0
                BNE     _softdouble_L5
                LDA     18+_softdouble_dclass_FRAMESIZE,S   ; fccstk d=0 b=18 fs
                STA     _fcc_fpr0+2
                LDA     16+_softdouble_dclass_FRAMESIZE,S   ; fccstk d=0 b=16 fs
                STA     _fcc_fpr0
                LDA     #0
                STA     [_fcc_fpr0]
                LDA     _fcc_img17
                STA     _fcc_fpr0+2
                LDA     _fcc_img16
                STA     _fcc_fpr0
                LDA     #0
                JSR     _fcc_long_from_int
                LDX     #0
                BIT     _fcc_long_hi
                BPL     *+5
                LDX     #$FFFF
                STX     _fcc_q2
                STX     _fcc_q3
                LDY     #0
                STA     [_fcc_fpr0],Y
                TAX
                LDA     _fcc_long_hi
                LDY     #2
                STA     [_fcc_fpr0],Y
                LDA     _fcc_q2
                LDY     #4
                STA     [_fcc_fpr0],Y
                LDA     _fcc_q3
                LDY     #6
                STA     [_fcc_fpr0],Y
                TXA
                LDA     #0
                TAY
                BRL     _softdouble_dclass_bandx
_softdouble_L5
                LDA     1,S   ; fccstk d=0 b=1
                CMP     #2047
                BEQ     *+5
                BRL     _softdouble_L6
                LDA     18+_softdouble_dclass_FRAMESIZE,S   ; fccstk d=0 b=18 fs
                STA     _fcc_fpr0+2
                LDA     16+_softdouble_dclass_FRAMESIZE,S   ; fccstk d=0 b=16 fs
                STA     _fcc_fpr0
                LDA     #2047
                STA     [_fcc_fpr0]
                LDA     _fcc_img17
                STA     _fcc_fpr0+2
                LDA     _fcc_img16
                STA     _fcc_fpr0
                LDA     9,S   ; fccstk d=0 b=9
                STA     _fcc_q3
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_q2
                LDA     5,S   ; fccstk d=0 b=5
                STA     _fcc_long_hi
                LDA     3,S   ; fccstk d=0 b=3
                LDY     #0
                STA     [_fcc_fpr0],Y
                TAX
                LDA     _fcc_long_hi
                LDY     #2
                STA     [_fcc_fpr0],Y
                LDA     _fcc_q2
                LDY     #4
                STA     [_fcc_fpr0],Y
                LDA     _fcc_q3
                LDY     #6
                STA     [_fcc_fpr0],Y
                TXA
                LDA     9,S   ; fccstk d=0 b=9
                STA     _fcc_q3
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_q2
                LDA     5,S   ; fccstk d=0 b=5
                STA     _fcc_long_hi
                LDA     3,S   ; fccstk d=0 b=3
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #0
                JSR     _fcc_long_from_int
                LDX     #0
                BIT     _fcc_long_hi
                BPL     *+5
                LDX     #$FFFF
                STX     _fcc_q2
                STX     _fcc_q3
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
                FGX2_FARCALL _fcc_ll_cmpu
                BEQ     *+7
                LDA     #0
                BRA     *+5
                LDA     #1
                BEQ     _softdouble_L7
                LDA     #2
                BRA     _softdouble_L8
_softdouble_L7
                LDA     #3
_softdouble_L8
                TAY
                BRL     _softdouble_dclass_bandx
_softdouble_L6
                LDA     18+_softdouble_dclass_FRAMESIZE,S   ; fccstk d=0 b=18 fs
                STA     _fcc_fpr0+2
                LDA     16+_softdouble_dclass_FRAMESIZE,S   ; fccstk d=0 b=16 fs
                STA     _fcc_fpr0
                LDA     1,S   ; fccstk d=0 b=1
                SEC
                SBC     #1023
                STA     [_fcc_fpr0]
                LDA     _fcc_img17
                STA     _fcc_fpr0+2
                LDA     _fcc_img16
                STA     _fcc_fpr0
                LDA     9,S   ; fccstk d=0 b=9
                STA     _fcc_q3
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_q2
                LDA     5,S   ; fccstk d=0 b=5
                STA     _fcc_long_hi
                LDA     3,S   ; fccstk d=0 b=3
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #16
                STA     _fcc_q3
                STZ     _fcc_q2
                STZ     _fcc_long_hi
                STZ     _fcc_long_b_lo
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
                FGX2_FARCALL _fcc_ll_or
                LDY     #0
                STA     [_fcc_fpr0],Y
                TAX
                LDA     _fcc_long_hi
                LDY     #2
                STA     [_fcc_fpr0],Y
                LDA     _fcc_q2
                LDY     #4
                STA     [_fcc_fpr0],Y
                LDA     _fcc_q3
                LDY     #6
                STA     [_fcc_fpr0],Y
                TXA
                LDA     #1
                TAY
_softdouble_dclass_bandx
                TSC
                CLC
                ADC     #_softdouble_dclass_FRAMESIZE-4
                TCS
                PLA
                STA     _fcc_img17
                PLA
                STA     _fcc_img16
                TYA
                RTL
_softdouble_dclass_FRAMESIZE   EQU     14
_softdouble_dclass_STKGUARD    EQU     0
                FGX2_EXPORT __adddf3
__adddf3            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #__adddf3_FRAMESIZE
__adddf3_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #16
                PEI     _fcc_fpr0+2
                PHA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #32
                PEI     _fcc_fpr0+2
                PHA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PEI     _fcc_fpr0+2
                PHA
                LDA     24+__adddf3_FRAMESIZE,S   ; fccstk d=12 b=12 fs
                STA     _fcc_q3
                LDA     22+__adddf3_FRAMESIZE,S   ; fccstk d=12 b=10 fs
                STA     _fcc_q2
                LDA     20+__adddf3_FRAMESIZE,S   ; fccstk d=12 b=8 fs
                STA     _fcc_long_hi
                LDA     18+__adddf3_FRAMESIZE,S   ; fccstk d=12 b=6 fs
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL _softdouble_dclass
                TAY
                TSC
                CLC
                ADC     #20
                TCS
                TYA
                STA     37,S   ; fccstk d=0 b=37
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #24
                PEI     _fcc_fpr0+2
                PHA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #34
                PEI     _fcc_fpr0+2
                PHA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #8
                PEI     _fcc_fpr0+2
                PHA
                LDA     32+__adddf3_FRAMESIZE,S   ; fccstk d=12 b=20 fs
                STA     _fcc_q3
                LDA     30+__adddf3_FRAMESIZE,S   ; fccstk d=12 b=18 fs
                STA     _fcc_q2
                LDA     28+__adddf3_FRAMESIZE,S   ; fccstk d=12 b=16 fs
                STA     _fcc_long_hi
                LDA     26+__adddf3_FRAMESIZE,S   ; fccstk d=12 b=14 fs
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL _softdouble_dclass
                TAY
                TSC
                CLC
                ADC     #20
                TCS
                TYA
                STA     39,S   ; fccstk d=0 b=39
                LDA     37,S   ; fccstk d=0 b=37
                BNE     _softdouble_L9
                LDA     20+__adddf3_FRAMESIZE,S   ; fccstk d=0 b=20 fs
                STA     _fcc_q3
                LDA     18+__adddf3_FRAMESIZE,S   ; fccstk d=0 b=18 fs
                STA     _fcc_q2
                LDA     16+__adddf3_FRAMESIZE,S   ; fccstk d=0 b=16 fs
                STA     _fcc_long_hi
                LDA     14+__adddf3_FRAMESIZE,S   ; fccstk d=0 b=14 fs
                TAY
                TSC
                CLC
                ADC     #__adddf3_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_softdouble_L9
                LDA     39,S   ; fccstk d=0 b=39
                BNE     _softdouble_L10
                LDA     12+__adddf3_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                STA     _fcc_q3
                LDA     10+__adddf3_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                STA     _fcc_q2
                LDA     8+__adddf3_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_long_hi
                LDA     6+__adddf3_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                TAY
                TSC
                CLC
                ADC     #__adddf3_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_softdouble_L10
                LDA     23,S   ; fccstk d=0 b=23
                STA     _fcc_q3
                LDA     21,S   ; fccstk d=0 b=21
                STA     _fcc_q2
                LDA     19,S   ; fccstk d=0 b=19
                STA     _fcc_long_hi
                LDA     17,S   ; fccstk d=0 b=17
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #3
                STA     _fcc_long_b_lo
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_shl
                STA     17,S   ; fccstk d=0 b=17
                TAY
                LDA     _fcc_long_hi
                STA     19,S   ; fccstk d=0 b=19
                LDA     _fcc_q2
                STA     21,S   ; fccstk d=0 b=21
                LDA     _fcc_q3
                STA     23,S   ; fccstk d=0 b=23
                TYA
                LDA     31,S   ; fccstk d=0 b=31
                STA     _fcc_q3
                LDA     29,S   ; fccstk d=0 b=29
                STA     _fcc_q2
                LDA     27,S   ; fccstk d=0 b=27
                STA     _fcc_long_hi
                LDA     25,S   ; fccstk d=0 b=25
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #3
                STA     _fcc_long_b_lo
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_shl
                STA     25,S   ; fccstk d=0 b=25
                TAY
                LDA     _fcc_long_hi
                STA     27,S   ; fccstk d=0 b=27
                LDA     _fcc_q2
                STA     29,S   ; fccstk d=0 b=29
                LDA     _fcc_q3
                STA     31,S   ; fccstk d=0 b=31
                TYA
                LDA     33,S   ; fccstk d=0 b=33
                STA     _fcc_tmp_b
                LDA     35,S   ; fccstk d=0 b=35
                SEC
                SBC     _fcc_tmp_b
                BVC     _softdouble_L12
                EOR     #$8000
_softdouble_L12
                BMI     *+5
                BRL     _softdouble_L11
                LDA     33,S   ; fccstk d=0 b=33
                SEC
                SBC     35,S   ; fccstk d=0 b=35
                STA     41,S   ; fccstk d=0 b=41
                LDX     #56
                STA     _fcc_tmp_b
                TXA
                SEC
                SBC     _fcc_tmp_b
                BVC     _softdouble_L14
                EOR     #$8000
_softdouble_L14
                BPL     _softdouble_L13
                LDA     12+__adddf3_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                STA     _fcc_q3
                LDA     10+__adddf3_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                STA     _fcc_q2
                LDA     8+__adddf3_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_long_hi
                LDA     6+__adddf3_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                TAY
                TSC
                CLC
                ADC     #__adddf3_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_softdouble_L13
                LDA     #0
                JSR     _fcc_long_from_int
                LDX     #0
                BIT     _fcc_long_hi
                BPL     *+5
                LDX     #$FFFF
                STX     _fcc_q2
                STX     _fcc_q3
                STA     43,S   ; fccstk d=0 b=43
                TAY
                LDA     _fcc_long_hi
                STA     45,S   ; fccstk d=0 b=45
                LDA     _fcc_q2
                STA     47,S   ; fccstk d=0 b=47
                LDA     _fcc_q3
                STA     49,S   ; fccstk d=0 b=49
                TYA
                LDA     41,S   ; fccstk d=0 b=41
                STA     _fcc_tmp_b
                LDA     #3
                SEC
                SBC     _fcc_tmp_b
                BVC     _softdouble_L16
                EOR     #$8000
_softdouble_L16
                BMI     *+5
                BRL     _softdouble_L15
                LDA     41,S   ; fccstk d=0 b=41
                SEC
                SBC     #64
                BVC     _softdouble_L19
                EOR     #$8000
_softdouble_L19
                BMI     _softdouble_L17
                STZ     _fcc_q3
                STZ     _fcc_q2
                STZ     _fcc_long_hi
                LDA     #0
                FGX2_FARCALL _fcc_ll_com
                BRL     _softdouble_L18
_softdouble_L17
                STZ     _fcc_q3
                STZ     _fcc_q2
                STZ     _fcc_long_hi
                LDA     #1
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     49,S   ; fccstk d=8 b=41
                STA     _fcc_long_b_lo
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_shl
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #1
                JSR     _fcc_long_from_int
                LDX     #0
                BIT     _fcc_long_hi
                BPL     *+5
                LDX     #$FFFF
                STX     _fcc_q2
                STX     _fcc_q3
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
                FGX2_FARCALL _fcc_ll_sub
_softdouble_L18
                STA     51,S   ; fccstk d=0 b=51
                TAY
                LDA     _fcc_long_hi
                STA     53,S   ; fccstk d=0 b=53
                LDA     _fcc_q2
                STA     55,S   ; fccstk d=0 b=55
                LDA     _fcc_q3
                STA     57,S   ; fccstk d=0 b=57
                TYA
                LDA     31,S   ; fccstk d=0 b=31
                STA     _fcc_q3
                LDA     29,S   ; fccstk d=0 b=29
                STA     _fcc_q2
                LDA     27,S   ; fccstk d=0 b=27
                STA     _fcc_long_hi
                LDA     25,S   ; fccstk d=0 b=25
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     65,S   ; fccstk d=8 b=57
                STA     _fcc_q3
                LDA     63,S   ; fccstk d=8 b=55
                STA     _fcc_q2
                LDA     61,S   ; fccstk d=8 b=53
                STA     _fcc_long_hi
                LDA     59,S   ; fccstk d=8 b=51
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
                FGX2_FARCALL _fcc_ll_and
                ORA     _fcc_long_hi
                ORA     _fcc_q2
                ORA     _fcc_q3
                BEQ     _softdouble_L20
                LDA     #1
                BRA     _softdouble_L21
_softdouble_L20
                LDA     #0
_softdouble_L21
                JSR     _fcc_long_from_int
                LDX     #0
                BIT     _fcc_long_hi
                BPL     *+5
                LDX     #$FFFF
                STX     _fcc_q2
                STX     _fcc_q3
                STA     43,S   ; fccstk d=0 b=43
                TAY
                LDA     _fcc_long_hi
                STA     45,S   ; fccstk d=0 b=45
                LDA     _fcc_q2
                STA     47,S   ; fccstk d=0 b=47
                LDA     _fcc_q3
                STA     49,S   ; fccstk d=0 b=49
                TYA
_softdouble_L15
                LDA     41,S   ; fccstk d=0 b=41
                TAX
                SEC
                SBC     #64
                BVC     _softdouble_L24
                EOR     #$8000
_softdouble_L24
                BMI     _softdouble_L22
                LDA     #0
                JSR     _fcc_long_from_int
                LDX     #0
                BIT     _fcc_long_hi
                BPL     *+5
                LDX     #$FFFF
                STX     _fcc_q2
                STX     _fcc_q3
                BRA     _softdouble_L23
_softdouble_L22
                LDA     31,S   ; fccstk d=0 b=31
                STA     _fcc_q3
                LDA     29,S   ; fccstk d=0 b=29
                STA     _fcc_q2
                LDA     27,S   ; fccstk d=0 b=27
                STA     _fcc_long_hi
                LDA     25,S   ; fccstk d=0 b=25
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     49,S   ; fccstk d=8 b=41
                STA     _fcc_long_b_lo
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_shru
_softdouble_L23
                STA     25,S   ; fccstk d=0 b=25
                TAY
                LDA     _fcc_long_hi
                STA     27,S   ; fccstk d=0 b=27
                LDA     _fcc_q2
                STA     29,S   ; fccstk d=0 b=29
                LDA     _fcc_q3
                STA     31,S   ; fccstk d=0 b=31
                TYA
                LDA     31,S   ; fccstk d=0 b=31
                STA     _fcc_q3
                LDA     29,S   ; fccstk d=0 b=29
                STA     _fcc_q2
                LDA     27,S   ; fccstk d=0 b=27
                STA     _fcc_long_hi
                LDA     25,S   ; fccstk d=0 b=25
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     57,S   ; fccstk d=8 b=49
                STA     _fcc_q3
                LDA     55,S   ; fccstk d=8 b=47
                STA     _fcc_q2
                LDA     53,S   ; fccstk d=8 b=45
                STA     _fcc_long_hi
                LDA     51,S   ; fccstk d=8 b=43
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
                FGX2_FARCALL _fcc_ll_or
                STA     25,S   ; fccstk d=0 b=25
                TAY
                LDA     _fcc_long_hi
                STA     27,S   ; fccstk d=0 b=27
                LDA     _fcc_q2
                STA     29,S   ; fccstk d=0 b=29
                LDA     _fcc_q3
                STA     31,S   ; fccstk d=0 b=31
                TYA
                LDA     33,S   ; fccstk d=0 b=33
                STA     35,S   ; fccstk d=0 b=35
                BRL     _softdouble_L25
_softdouble_L11
                LDA     35,S   ; fccstk d=0 b=35
                STA     _fcc_tmp_b
                LDA     33,S   ; fccstk d=0 b=33
                SEC
                SBC     _fcc_tmp_b
                BVC     _softdouble_L27
                EOR     #$8000
_softdouble_L27
                BMI     *+5
                BRL     _softdouble_L26
                LDA     35,S   ; fccstk d=0 b=35
                SEC
                SBC     33,S   ; fccstk d=0 b=33
                STA     59,S   ; fccstk d=0 b=59
                LDX     #56
                STA     _fcc_tmp_b
                TXA
                SEC
                SBC     _fcc_tmp_b
                BVC     _softdouble_L29
                EOR     #$8000
_softdouble_L29
                BPL     _softdouble_L28
                LDA     20+__adddf3_FRAMESIZE,S   ; fccstk d=0 b=20 fs
                STA     _fcc_q3
                LDA     18+__adddf3_FRAMESIZE,S   ; fccstk d=0 b=18 fs
                STA     _fcc_q2
                LDA     16+__adddf3_FRAMESIZE,S   ; fccstk d=0 b=16 fs
                STA     _fcc_long_hi
                LDA     14+__adddf3_FRAMESIZE,S   ; fccstk d=0 b=14 fs
                TAY
                TSC
                CLC
                ADC     #__adddf3_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_softdouble_L28
                LDA     #0
                JSR     _fcc_long_from_int
                LDX     #0
                BIT     _fcc_long_hi
                BPL     *+5
                LDX     #$FFFF
                STX     _fcc_q2
                STX     _fcc_q3
                STA     61,S   ; fccstk d=0 b=61
                TAY
                LDA     _fcc_long_hi
                STA     63,S   ; fccstk d=0 b=63
                LDA     _fcc_q2
                STA     65,S   ; fccstk d=0 b=65
                LDA     _fcc_q3
                STA     67,S   ; fccstk d=0 b=67
                TYA
                LDA     59,S   ; fccstk d=0 b=59
                STA     _fcc_tmp_b
                LDA     #3
                SEC
                SBC     _fcc_tmp_b
                BVC     _softdouble_L31
                EOR     #$8000
_softdouble_L31
                BMI     *+5
                BRL     _softdouble_L30
                LDA     59,S   ; fccstk d=0 b=59
                SEC
                SBC     #64
                BVC     _softdouble_L34
                EOR     #$8000
_softdouble_L34
                BMI     _softdouble_L32
                STZ     _fcc_q3
                STZ     _fcc_q2
                STZ     _fcc_long_hi
                LDA     #0
                FGX2_FARCALL _fcc_ll_com
                BRL     _softdouble_L33
_softdouble_L32
                STZ     _fcc_q3
                STZ     _fcc_q2
                STZ     _fcc_long_hi
                LDA     #1
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     67,S   ; fccstk d=8 b=59
                STA     _fcc_long_b_lo
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_shl
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #1
                JSR     _fcc_long_from_int
                LDX     #0
                BIT     _fcc_long_hi
                BPL     *+5
                LDX     #$FFFF
                STX     _fcc_q2
                STX     _fcc_q3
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
                FGX2_FARCALL _fcc_ll_sub
_softdouble_L33
                STA     69,S   ; fccstk d=0 b=69
                TAY
                LDA     _fcc_long_hi
                STA     71,S   ; fccstk d=0 b=71
                LDA     _fcc_q2
                STA     73,S   ; fccstk d=0 b=73
                LDA     _fcc_q3
                STA     75,S   ; fccstk d=0 b=75
                TYA
                LDA     23,S   ; fccstk d=0 b=23
                STA     _fcc_q3
                LDA     21,S   ; fccstk d=0 b=21
                STA     _fcc_q2
                LDA     19,S   ; fccstk d=0 b=19
                STA     _fcc_long_hi
                LDA     17,S   ; fccstk d=0 b=17
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     83,S   ; fccstk d=8 b=75
                STA     _fcc_q3
                LDA     81,S   ; fccstk d=8 b=73
                STA     _fcc_q2
                LDA     79,S   ; fccstk d=8 b=71
                STA     _fcc_long_hi
                LDA     77,S   ; fccstk d=8 b=69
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
                FGX2_FARCALL _fcc_ll_and
                ORA     _fcc_long_hi
                ORA     _fcc_q2
                ORA     _fcc_q3
                BEQ     _softdouble_L35
                LDA     #1
                BRA     _softdouble_L36
_softdouble_L35
                LDA     #0
_softdouble_L36
                JSR     _fcc_long_from_int
                LDX     #0
                BIT     _fcc_long_hi
                BPL     *+5
                LDX     #$FFFF
                STX     _fcc_q2
                STX     _fcc_q3
                STA     61,S   ; fccstk d=0 b=61
                TAY
                LDA     _fcc_long_hi
                STA     63,S   ; fccstk d=0 b=63
                LDA     _fcc_q2
                STA     65,S   ; fccstk d=0 b=65
                LDA     _fcc_q3
                STA     67,S   ; fccstk d=0 b=67
                TYA
_softdouble_L30
                LDA     59,S   ; fccstk d=0 b=59
                TAX
                SEC
                SBC     #64
                BVC     _softdouble_L39
                EOR     #$8000
_softdouble_L39
                BMI     _softdouble_L37
                LDA     #0
                JSR     _fcc_long_from_int
                LDX     #0
                BIT     _fcc_long_hi
                BPL     *+5
                LDX     #$FFFF
                STX     _fcc_q2
                STX     _fcc_q3
                BRA     _softdouble_L38
_softdouble_L37
                LDA     23,S   ; fccstk d=0 b=23
                STA     _fcc_q3
                LDA     21,S   ; fccstk d=0 b=21
                STA     _fcc_q2
                LDA     19,S   ; fccstk d=0 b=19
                STA     _fcc_long_hi
                LDA     17,S   ; fccstk d=0 b=17
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     67,S   ; fccstk d=8 b=59
                STA     _fcc_long_b_lo
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_shru
_softdouble_L38
                STA     17,S   ; fccstk d=0 b=17
                TAY
                LDA     _fcc_long_hi
                STA     19,S   ; fccstk d=0 b=19
                LDA     _fcc_q2
                STA     21,S   ; fccstk d=0 b=21
                LDA     _fcc_q3
                STA     23,S   ; fccstk d=0 b=23
                TYA
                LDA     23,S   ; fccstk d=0 b=23
                STA     _fcc_q3
                LDA     21,S   ; fccstk d=0 b=21
                STA     _fcc_q2
                LDA     19,S   ; fccstk d=0 b=19
                STA     _fcc_long_hi
                LDA     17,S   ; fccstk d=0 b=17
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     75,S   ; fccstk d=8 b=67
                STA     _fcc_q3
                LDA     73,S   ; fccstk d=8 b=65
                STA     _fcc_q2
                LDA     71,S   ; fccstk d=8 b=63
                STA     _fcc_long_hi
                LDA     69,S   ; fccstk d=8 b=61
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
                FGX2_FARCALL _fcc_ll_or
                STA     17,S   ; fccstk d=0 b=17
                TAY
                LDA     _fcc_long_hi
                STA     19,S   ; fccstk d=0 b=19
                LDA     _fcc_q2
                STA     21,S   ; fccstk d=0 b=21
                LDA     _fcc_q3
                STA     23,S   ; fccstk d=0 b=23
                TYA
                LDA     35,S   ; fccstk d=0 b=35
                STA     33,S   ; fccstk d=0 b=33
_softdouble_L26
_softdouble_L25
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
                FGX2_FARCALL _fcc_ll_cmpu
                BEQ     *+7
                LDA     #0
                BRA     *+5
                LDA     #1
                CMP     #0
                BNE     *+5
                BRL     _softdouble_L40
                LDA     23,S   ; fccstk d=0 b=23
                STA     _fcc_q3
                LDA     21,S   ; fccstk d=0 b=21
                STA     _fcc_q2
                LDA     19,S   ; fccstk d=0 b=19
                STA     _fcc_long_hi
                LDA     17,S   ; fccstk d=0 b=17
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     39,S   ; fccstk d=8 b=31
                STA     _fcc_q3
                LDA     37,S   ; fccstk d=8 b=29
                STA     _fcc_q2
                LDA     35,S   ; fccstk d=8 b=27
                STA     _fcc_long_hi
                LDA     33,S   ; fccstk d=8 b=25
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
                FGX2_FARCALL _fcc_ll_add
                STA     77,S   ; fccstk d=0 b=77
                TAY
                LDA     _fcc_long_hi
                STA     79,S   ; fccstk d=0 b=79
                LDA     _fcc_q2
                STA     81,S   ; fccstk d=0 b=81
                LDA     _fcc_q3
                STA     83,S   ; fccstk d=0 b=83
                TYA
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_q3
                LDA     5,S   ; fccstk d=0 b=5
                STA     _fcc_q2
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_long_hi
                LDA     1,S   ; fccstk d=0 b=1
                STA     85,S   ; fccstk d=0 b=85
                TAY
                LDA     _fcc_long_hi
                STA     87,S   ; fccstk d=0 b=87
                LDA     _fcc_q2
                STA     89,S   ; fccstk d=0 b=89
                LDA     _fcc_q3
                STA     91,S   ; fccstk d=0 b=91
                TYA
                BRL     _softdouble_L41
_softdouble_L40
                LDA     23,S   ; fccstk d=0 b=23
                STA     _fcc_q3
                LDA     21,S   ; fccstk d=0 b=21
                STA     _fcc_q2
                LDA     19,S   ; fccstk d=0 b=19
                STA     _fcc_long_hi
                LDA     17,S   ; fccstk d=0 b=17
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     39,S   ; fccstk d=8 b=31
                STA     _fcc_q3
                LDA     37,S   ; fccstk d=8 b=29
                STA     _fcc_q2
                LDA     35,S   ; fccstk d=8 b=27
                STA     _fcc_long_hi
                LDA     33,S   ; fccstk d=8 b=25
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
                FGX2_FARCALL _fcc_ll_cmpu
                BPL     *+7
                LDA     #0
                BRA     *+5
                LDA     #1
                CMP     #0
                BNE     *+5
                BRL     _softdouble_L42
                LDA     23,S   ; fccstk d=0 b=23
                STA     _fcc_q3
                LDA     21,S   ; fccstk d=0 b=21
                STA     _fcc_q2
                LDA     19,S   ; fccstk d=0 b=19
                STA     _fcc_long_hi
                LDA     17,S   ; fccstk d=0 b=17
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     39,S   ; fccstk d=8 b=31
                STA     _fcc_q3
                LDA     37,S   ; fccstk d=8 b=29
                STA     _fcc_q2
                LDA     35,S   ; fccstk d=8 b=27
                STA     _fcc_long_hi
                LDA     33,S   ; fccstk d=8 b=25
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
                FGX2_FARCALL _fcc_ll_sub
                STA     77,S   ; fccstk d=0 b=77
                TAY
                LDA     _fcc_long_hi
                STA     79,S   ; fccstk d=0 b=79
                LDA     _fcc_q2
                STA     81,S   ; fccstk d=0 b=81
                LDA     _fcc_q3
                STA     83,S   ; fccstk d=0 b=83
                TYA
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_q3
                LDA     5,S   ; fccstk d=0 b=5
                STA     _fcc_q2
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_long_hi
                LDA     1,S   ; fccstk d=0 b=1
                STA     85,S   ; fccstk d=0 b=85
                TAY
                LDA     _fcc_long_hi
                STA     87,S   ; fccstk d=0 b=87
                LDA     _fcc_q2
                STA     89,S   ; fccstk d=0 b=89
                LDA     _fcc_q3
                STA     91,S   ; fccstk d=0 b=91
                TYA
                BRL     _softdouble_L43
_softdouble_L42
                LDA     31,S   ; fccstk d=0 b=31
                STA     _fcc_q3
                LDA     29,S   ; fccstk d=0 b=29
                STA     _fcc_q2
                LDA     27,S   ; fccstk d=0 b=27
                STA     _fcc_long_hi
                LDA     25,S   ; fccstk d=0 b=25
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     31,S   ; fccstk d=8 b=23
                STA     _fcc_q3
                LDA     29,S   ; fccstk d=8 b=21
                STA     _fcc_q2
                LDA     27,S   ; fccstk d=8 b=19
                STA     _fcc_long_hi
                LDA     25,S   ; fccstk d=8 b=17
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
                FGX2_FARCALL _fcc_ll_sub
                STA     77,S   ; fccstk d=0 b=77
                TAY
                LDA     _fcc_long_hi
                STA     79,S   ; fccstk d=0 b=79
                LDA     _fcc_q2
                STA     81,S   ; fccstk d=0 b=81
                LDA     _fcc_q3
                STA     83,S   ; fccstk d=0 b=83
                TYA
                LDA     15,S   ; fccstk d=0 b=15
                STA     _fcc_q3
                LDA     13,S   ; fccstk d=0 b=13
                STA     _fcc_q2
                LDA     11,S   ; fccstk d=0 b=11
                STA     _fcc_long_hi
                LDA     9,S   ; fccstk d=0 b=9
                STA     85,S   ; fccstk d=0 b=85
                TAY
                LDA     _fcc_long_hi
                STA     87,S   ; fccstk d=0 b=87
                LDA     _fcc_q2
                STA     89,S   ; fccstk d=0 b=89
                LDA     _fcc_q3
                STA     91,S   ; fccstk d=0 b=91
                TYA
_softdouble_L43
_softdouble_L41
                LDA     83,S   ; fccstk d=0 b=83
                STA     _fcc_q3
                LDA     81,S   ; fccstk d=0 b=81
                STA     _fcc_q2
                LDA     79,S   ; fccstk d=0 b=79
                STA     _fcc_long_hi
                LDA     77,S   ; fccstk d=0 b=77
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #0
                JSR     _fcc_long_from_int
                LDX     #0
                BIT     _fcc_long_hi
                BPL     *+5
                LDX     #$FFFF
                STX     _fcc_q2
                STX     _fcc_q3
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
                FGX2_FARCALL _fcc_ll_cmpu
                BEQ     *+7
                LDA     #0
                BRA     *+5
                LDA     #1
                CMP     #0
                BEQ     _softdouble_L44
                LDA     #0
                JSR     _fcc_long_from_int
                LDX     #0
                BIT     _fcc_long_hi
                BPL     *+5
                LDX     #$FFFF
                STX     _fcc_q2
                STX     _fcc_q3
                TAY
                TSC
                CLC
                ADC     #__adddf3_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_softdouble_L44
                LDA     83,S   ; fccstk d=0 b=83
                STA     _fcc_q3
                LDA     81,S   ; fccstk d=0 b=81
                STA     _fcc_q2
                LDA     79,S   ; fccstk d=0 b=79
                STA     _fcc_long_hi
                LDA     77,S   ; fccstk d=0 b=77
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                STZ     _fcc_q3
                STZ     _fcc_q2
                STZ     _fcc_long_hi
                LDA     #1
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #56
                STA     _fcc_long_b_lo
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_shl
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #1
                JSR     _fcc_long_from_int
                LDX     #0
                BIT     _fcc_long_hi
                BPL     *+5
                LDX     #$FFFF
                STX     _fcc_q2
                STX     _fcc_q3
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
                FGX2_FARCALL _fcc_ll_sub
                FGX2_FARCALL _fcc_ll_com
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
                FGX2_FARCALL _fcc_ll_and
                ORA     _fcc_long_hi
                ORA     _fcc_q2
                ORA     _fcc_q3
                BNE     *+5
                BRL     _softdouble_L45
_softdouble_L46
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     83,S   ; fccstk d=0 b=83
                STA     _fcc_q3
                LDA     81,S   ; fccstk d=0 b=81
                STA     _fcc_q2
                LDA     79,S   ; fccstk d=0 b=79
                STA     _fcc_long_hi
                LDA     77,S   ; fccstk d=0 b=77
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #1
                JSR     _fcc_long_from_int
                LDX     #0
                BIT     _fcc_long_hi
                BPL     *+5
                LDX     #$FFFF
                STX     _fcc_q2
                STX     _fcc_q3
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
                FGX2_FARCALL _fcc_ll_and
                STA     93,S   ; fccstk d=0 b=93
                TAY
                LDA     _fcc_long_hi
                STA     95,S   ; fccstk d=0 b=95
                LDA     _fcc_q2
                STA     97,S   ; fccstk d=0 b=97
                LDA     _fcc_q3
                STA     99,S   ; fccstk d=0 b=99
                TYA
                LDA     83,S   ; fccstk d=0 b=83
                STA     _fcc_q3
                LDA     81,S   ; fccstk d=0 b=81
                STA     _fcc_q2
                LDA     79,S   ; fccstk d=0 b=79
                STA     _fcc_long_hi
                LDA     77,S   ; fccstk d=0 b=77
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #1
                STA     _fcc_long_b_lo
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_shru
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     107,S   ; fccstk d=8 b=99
                STA     _fcc_q3
                LDA     105,S   ; fccstk d=8 b=97
                STA     _fcc_q2
                LDA     103,S   ; fccstk d=8 b=95
                STA     _fcc_long_hi
                LDA     101,S   ; fccstk d=8 b=93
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
                FGX2_FARCALL _fcc_ll_or
                STA     77,S   ; fccstk d=0 b=77
                TAY
                LDA     _fcc_long_hi
                STA     79,S   ; fccstk d=0 b=79
                LDA     _fcc_q2
                STA     81,S   ; fccstk d=0 b=81
                LDA     _fcc_q3
                STA     83,S   ; fccstk d=0 b=83
                TYA
                LDA     33,S   ; fccstk d=0 b=33
                CLC
                ADC     #1
                STA     33,S   ; fccstk d=0 b=33
_softdouble_L47
                LDA     83,S   ; fccstk d=0 b=83
                STA     _fcc_q3
                LDA     81,S   ; fccstk d=0 b=81
                STA     _fcc_q2
                LDA     79,S   ; fccstk d=0 b=79
                STA     _fcc_long_hi
                LDA     77,S   ; fccstk d=0 b=77
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                STZ     _fcc_q3
                STZ     _fcc_q2
                STZ     _fcc_long_hi
                LDA     #1
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #56
                STA     _fcc_long_b_lo
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_shl
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #1
                JSR     _fcc_long_from_int
                LDX     #0
                BIT     _fcc_long_hi
                BPL     *+5
                LDX     #$FFFF
                STX     _fcc_q2
                STX     _fcc_q3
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
                FGX2_FARCALL _fcc_ll_sub
                FGX2_FARCALL _fcc_ll_com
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
                FGX2_FARCALL _fcc_ll_and
                ORA     _fcc_long_hi
                ORA     _fcc_q2
                ORA     _fcc_q3
                BEQ     _softdouble_L48
                BRL     _softdouble_L46
_softdouble_L48
_softdouble_L45
                LDA     83,S   ; fccstk d=0 b=83
                STA     _fcc_q3
                LDA     81,S   ; fccstk d=0 b=81
                STA     _fcc_q2
                LDA     79,S   ; fccstk d=0 b=79
                STA     _fcc_long_hi
                LDA     77,S   ; fccstk d=0 b=77
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                STZ     _fcc_q3
                STZ     _fcc_q2
                STZ     _fcc_long_hi
                LDA     #1
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #55
                STA     _fcc_long_b_lo
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_shl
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
                FGX2_FARCALL _fcc_ll_and
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #0
                JSR     _fcc_long_from_int
                LDX     #0
                BIT     _fcc_long_hi
                BPL     *+5
                LDX     #$FFFF
                STX     _fcc_q2
                STX     _fcc_q3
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
                FGX2_FARCALL _fcc_ll_cmpu
                BEQ     *+7
                LDA     #0
                BRA     *+5
                LDA     #1
                CMP     #0
                BNE     *+5
                BRL     _softdouble_L49
                LDA     83,S   ; fccstk d=0 b=83
                STA     _fcc_q3
                LDA     81,S   ; fccstk d=0 b=81
                STA     _fcc_q2
                LDA     79,S   ; fccstk d=0 b=79
                STA     _fcc_long_hi
                LDA     77,S   ; fccstk d=0 b=77
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #0
                JSR     _fcc_long_from_int
                LDX     #0
                BIT     _fcc_long_hi
                BPL     *+5
                LDX     #$FFFF
                STX     _fcc_q2
                STX     _fcc_q3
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
                FGX2_FARCALL _fcc_ll_cmpu
                BNE     *+7
                LDA     #0
                BRA     *+5
                LDA     #1
                CMP     #0
                BNE     *+5
                BRL     _softdouble_L49
_softdouble_L50
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     83,S   ; fccstk d=0 b=83
                STA     _fcc_q3
                LDA     81,S   ; fccstk d=0 b=81
                STA     _fcc_q2
                LDA     79,S   ; fccstk d=0 b=79
                STA     _fcc_long_hi
                LDA     77,S   ; fccstk d=0 b=77
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #1
                STA     _fcc_long_b_lo
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_shl
                STA     77,S   ; fccstk d=0 b=77
                TAY
                LDA     _fcc_long_hi
                STA     79,S   ; fccstk d=0 b=79
                LDA     _fcc_q2
                STA     81,S   ; fccstk d=0 b=81
                LDA     _fcc_q3
                STA     83,S   ; fccstk d=0 b=83
                TYA
                LDA     33,S   ; fccstk d=0 b=33
                SEC
                SBC     #1
                STA     33,S   ; fccstk d=0 b=33
_softdouble_L51
                LDA     83,S   ; fccstk d=0 b=83
                STA     _fcc_q3
                LDA     81,S   ; fccstk d=0 b=81
                STA     _fcc_q2
                LDA     79,S   ; fccstk d=0 b=79
                STA     _fcc_long_hi
                LDA     77,S   ; fccstk d=0 b=77
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                STZ     _fcc_q3
                STZ     _fcc_q2
                STZ     _fcc_long_hi
                LDA     #1
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #55
                STA     _fcc_long_b_lo
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_shl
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
                FGX2_FARCALL _fcc_ll_and
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #0
                JSR     _fcc_long_from_int
                LDX     #0
                BIT     _fcc_long_hi
                BPL     *+5
                LDX     #$FFFF
                STX     _fcc_q2
                STX     _fcc_q3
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
                FGX2_FARCALL _fcc_ll_cmpu
                BEQ     *+7
                LDA     #0
                BRA     *+5
                LDA     #1
                CMP     #0
                BEQ     _softdouble_L52
                LDA     83,S   ; fccstk d=0 b=83
                STA     _fcc_q3
                LDA     81,S   ; fccstk d=0 b=81
                STA     _fcc_q2
                LDA     79,S   ; fccstk d=0 b=79
                STA     _fcc_long_hi
                LDA     77,S   ; fccstk d=0 b=77
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #0
                JSR     _fcc_long_from_int
                LDX     #0
                BIT     _fcc_long_hi
                BPL     *+5
                LDX     #$FFFF
                STX     _fcc_q2
                STX     _fcc_q3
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
                FGX2_FARCALL _fcc_ll_cmpu
                BNE     *+7
                LDA     #0
                BRA     *+5
                LDA     #1
                CMP     #0
                BEQ     _softdouble_L52
                BRL     _softdouble_L50
_softdouble_L52
_softdouble_L49
                LDA     83,S   ; fccstk d=0 b=83
                STA     _fcc_q3
                LDA     81,S   ; fccstk d=0 b=81
                STA     _fcc_q2
                LDA     79,S   ; fccstk d=0 b=79
                STA     _fcc_long_hi
                LDA     77,S   ; fccstk d=0 b=77
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #2
                STA     _fcc_long_b_lo
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_shru
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #1
                JSR     _fcc_long_from_int
                LDX     #0
                BIT     _fcc_long_hi
                BPL     *+5
                LDX     #$FFFF
                STX     _fcc_q2
                STX     _fcc_q3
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
                FGX2_FARCALL _fcc_ll_and
                STA     101,S   ; fccstk d=0 b=101
                LDA     83,S   ; fccstk d=0 b=83
                STA     _fcc_q3
                LDA     81,S   ; fccstk d=0 b=81
                STA     _fcc_q2
                LDA     79,S   ; fccstk d=0 b=79
                STA     _fcc_long_hi
                LDA     77,S   ; fccstk d=0 b=77
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #3
                JSR     _fcc_long_from_int
                LDX     #0
                BIT     _fcc_long_hi
                BPL     *+5
                LDX     #$FFFF
                STX     _fcc_q2
                STX     _fcc_q3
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
                FGX2_FARCALL _fcc_ll_and
                STA     103,S   ; fccstk d=0 b=103
                LDA     83,S   ; fccstk d=0 b=83
                STA     _fcc_q3
                LDA     81,S   ; fccstk d=0 b=81
                STA     _fcc_q2
                LDA     79,S   ; fccstk d=0 b=79
                STA     _fcc_long_hi
                LDA     77,S   ; fccstk d=0 b=77
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #3
                STA     _fcc_long_b_lo
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_shru
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #1
                JSR     _fcc_long_from_int
                LDX     #0
                BIT     _fcc_long_hi
                BPL     *+5
                LDX     #$FFFF
                STX     _fcc_q2
                STX     _fcc_q3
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
                FGX2_FARCALL _fcc_ll_and
                STA     105,S   ; fccstk d=0 b=105
                LDA     83,S   ; fccstk d=0 b=83
                STA     _fcc_q3
                LDA     81,S   ; fccstk d=0 b=81
                STA     _fcc_q2
                LDA     79,S   ; fccstk d=0 b=79
                STA     _fcc_long_hi
                LDA     77,S   ; fccstk d=0 b=77
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #3
                STA     _fcc_long_b_lo
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_shru
                STA     77,S   ; fccstk d=0 b=77
                TAY
                LDA     _fcc_long_hi
                STA     79,S   ; fccstk d=0 b=79
                LDA     _fcc_q2
                STA     81,S   ; fccstk d=0 b=81
                LDA     _fcc_q3
                STA     83,S   ; fccstk d=0 b=83
                TYA
                LDA     101,S   ; fccstk d=0 b=101
                BNE     *+5
                BRL     _softdouble_L53
                LDA     103,S   ; fccstk d=0 b=103
                BNE     _softdouble_L54
                LDA     105,S   ; fccstk d=0 b=105
                BNE     *+5
                BRL     _softdouble_L53
_softdouble_L54
                LDA     83,S   ; fccstk d=0 b=83
                STA     _fcc_q3
                LDA     81,S   ; fccstk d=0 b=81
                STA     _fcc_q2
                LDA     79,S   ; fccstk d=0 b=79
                STA     _fcc_long_hi
                LDA     77,S   ; fccstk d=0 b=77
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                CLC
                ADC     #1
                TAY
                LDA     _fcc_long_hi
                ADC     #0
                STA     _fcc_long_hi
                LDA     _fcc_q2
                ADC     #0
                STA     _fcc_q2
                LDA     _fcc_q3
                ADC     #0
                STA     _fcc_q3
                TYA
                STA     85,S   ; fccstk d=8 b=77
                TAY
                LDA     _fcc_long_hi
                STA     87,S   ; fccstk d=8 b=79
                LDA     _fcc_q2
                STA     89,S   ; fccstk d=8 b=81
                LDA     _fcc_q3
                STA     91,S   ; fccstk d=8 b=83
                TYA
                PLA
                TAY
                PLA
                PLA
                PLA
                TYA
                LDA     83,S   ; fccstk d=0 b=83
                STA     _fcc_q3
                LDA     81,S   ; fccstk d=0 b=81
                STA     _fcc_q2
                LDA     79,S   ; fccstk d=0 b=79
                STA     _fcc_long_hi
                LDA     77,S   ; fccstk d=0 b=77
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                STZ     _fcc_q3
                STZ     _fcc_q2
                STZ     _fcc_long_hi
                LDA     #1
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #53
                STA     _fcc_long_b_lo
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_shl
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
                FGX2_FARCALL _fcc_ll_and
                ORA     _fcc_long_hi
                ORA     _fcc_q2
                ORA     _fcc_q3
                BEQ     _softdouble_L55
                LDA     83,S   ; fccstk d=0 b=83
                STA     _fcc_q3
                LDA     81,S   ; fccstk d=0 b=81
                STA     _fcc_q2
                LDA     79,S   ; fccstk d=0 b=79
                STA     _fcc_long_hi
                LDA     77,S   ; fccstk d=0 b=77
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #1
                STA     _fcc_long_b_lo
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_shru
                STA     77,S   ; fccstk d=0 b=77
                TAY
                LDA     _fcc_long_hi
                STA     79,S   ; fccstk d=0 b=79
                LDA     _fcc_q2
                STA     81,S   ; fccstk d=0 b=81
                LDA     _fcc_q3
                STA     83,S   ; fccstk d=0 b=83
                TYA
                LDA     33,S   ; fccstk d=0 b=33
                INC
                STA     33,S   ; fccstk d=0 b=33
_softdouble_L55
_softdouble_L53
                LDA     83,S   ; fccstk d=0 b=83
                STA     _fcc_q3
                LDA     81,S   ; fccstk d=0 b=81
                STA     _fcc_q2
                LDA     79,S   ; fccstk d=0 b=79
                STA     _fcc_long_hi
                LDA     77,S   ; fccstk d=0 b=77
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     41,S   ; fccstk d=8 b=33
                PHA
                LDA     101,S   ; fccstk d=10 b=91
                STA     _fcc_q3
                LDA     99,S   ; fccstk d=10 b=89
                STA     _fcc_q2
                LDA     97,S   ; fccstk d=10 b=87
                STA     _fcc_long_hi
                LDA     95,S   ; fccstk d=10 b=85
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL _softdouble_dpack
                TAY
                TSC
                CLC
                ADC     #18
                TCS
                TYA
                TAY
                TSC
                CLC
                ADC     #__adddf3_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
__adddf3_FRAMESIZE   EQU     106
__adddf3_STKGUARD    EQU     0
                FGX2_EXPORT __subdf3
__subdf3            ENT
                PEI     _fcc_fb
                TSC
__subdf3_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     20+__subdf3_FRAMESIZE,S   ; fccstk d=0 b=20 fs
                STA     _fcc_q3
                LDA     18+__subdf3_FRAMESIZE,S   ; fccstk d=0 b=18 fs
                STA     _fcc_q2
                LDA     16+__subdf3_FRAMESIZE,S   ; fccstk d=0 b=16 fs
                STA     _fcc_long_hi
                LDA     14+__subdf3_FRAMESIZE,S   ; fccstk d=0 b=14 fs
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #32768
                STA     _fcc_q3
                STZ     _fcc_q2
                STZ     _fcc_long_hi
                STZ     _fcc_long_b_lo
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
                FGX2_FARCALL _fcc_ll_xor
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     20+__subdf3_FRAMESIZE,S   ; fccstk d=8 b=12 fs
                STA     _fcc_q3
                LDA     18+__subdf3_FRAMESIZE,S   ; fccstk d=8 b=10 fs
                STA     _fcc_q2
                LDA     16+__subdf3_FRAMESIZE,S   ; fccstk d=8 b=8 fs
                STA     _fcc_long_hi
                LDA     14+__subdf3_FRAMESIZE,S   ; fccstk d=8 b=6 fs
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL __adddf3
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
__subdf3_FRAMESIZE   EQU     0
__subdf3_STKGUARD    EQU     0
                FGX2_EXPORT __negdf2
__negdf2            ENT
                PEI     _fcc_fb
                TSC
__negdf2_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     12+__negdf2_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                STA     _fcc_q3
                LDA     10+__negdf2_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                STA     _fcc_q2
                LDA     8+__negdf2_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_long_hi
                LDA     6+__negdf2_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #32768
                STA     _fcc_q3
                STZ     _fcc_q2
                STZ     _fcc_long_hi
                STZ     _fcc_long_b_lo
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
                FGX2_FARCALL _fcc_ll_xor
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
__negdf2_FRAMESIZE   EQU     0
__negdf2_STKGUARD    EQU     0
                FGX2_EXPORT _softdouble_mulhi64Aligned
_softdouble_mulhi64Aligned            ENT
                TSC
                SEC
                SBC     #_softdouble_mulhi64Aligned_FRAMESIZE
_softdouble_mulhi64Aligned_stkok        TCS
                LDA     6+_softdouble_mulhi64Aligned_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_long_hi
                LDA     4+_softdouble_mulhi64Aligned_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     1,S   ; fccstk d=0 b=1
                TAY
                LDA     _fcc_long_hi
                STA     3,S   ; fccstk d=0 b=3
                TYA
                LDA     10+_softdouble_mulhi64Aligned_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                STA     _fcc_q3
                LDA     8+_softdouble_mulhi64Aligned_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_q2
                LDA     6+_softdouble_mulhi64Aligned_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_long_hi
                LDA     4+_softdouble_mulhi64Aligned_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #32
                STA     _fcc_long_b_lo
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_shru
                STA     5,S   ; fccstk d=0 b=5
                TAY
                LDA     _fcc_long_hi
                STA     7,S   ; fccstk d=0 b=7
                TYA
                LDA     14+_softdouble_mulhi64Aligned_FRAMESIZE,S   ; fccstk d=0 b=14 fs
                STA     _fcc_long_hi
                LDA     12+_softdouble_mulhi64Aligned_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                STA     9,S   ; fccstk d=0 b=9
                TAY
                LDA     _fcc_long_hi
                STA     11,S   ; fccstk d=0 b=11
                TYA
                LDA     18+_softdouble_mulhi64Aligned_FRAMESIZE,S   ; fccstk d=0 b=18 fs
                STA     _fcc_q3
                LDA     16+_softdouble_mulhi64Aligned_FRAMESIZE,S   ; fccstk d=0 b=16 fs
                STA     _fcc_q2
                LDA     14+_softdouble_mulhi64Aligned_FRAMESIZE,S   ; fccstk d=0 b=14 fs
                STA     _fcc_long_hi
                LDA     12+_softdouble_mulhi64Aligned_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #32
                STA     _fcc_long_b_lo
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_shru
                STA     13,S   ; fccstk d=0 b=13
                TAY
                LDA     _fcc_long_hi
                STA     15,S   ; fccstk d=0 b=15
                TYA
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_long_hi
                LDA     1,S   ; fccstk d=0 b=1
                STZ     _fcc_q2
                STZ     _fcc_q3
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     19,S   ; fccstk d=8 b=11
                STA     _fcc_long_hi
                LDA     17,S   ; fccstk d=8 b=9
                STZ     _fcc_q2
                STZ     _fcc_q3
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
                STA     17,S   ; fccstk d=0 b=17
                TAY
                LDA     _fcc_long_hi
                STA     19,S   ; fccstk d=0 b=19
                LDA     _fcc_q2
                STA     21,S   ; fccstk d=0 b=21
                LDA     _fcc_q3
                STA     23,S   ; fccstk d=0 b=23
                TYA
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_long_hi
                LDA     1,S   ; fccstk d=0 b=1
                STZ     _fcc_q2
                STZ     _fcc_q3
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
                STA     _fcc_long_hi
                LDA     21,S   ; fccstk d=8 b=13
                STZ     _fcc_q2
                STZ     _fcc_q3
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
                STA     25,S   ; fccstk d=0 b=25
                TAY
                LDA     _fcc_long_hi
                STA     27,S   ; fccstk d=0 b=27
                LDA     _fcc_q2
                STA     29,S   ; fccstk d=0 b=29
                LDA     _fcc_q3
                STA     31,S   ; fccstk d=0 b=31
                TYA
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_long_hi
                LDA     5,S   ; fccstk d=0 b=5
                STZ     _fcc_q2
                STZ     _fcc_q3
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     19,S   ; fccstk d=8 b=11
                STA     _fcc_long_hi
                LDA     17,S   ; fccstk d=8 b=9
                STZ     _fcc_q2
                STZ     _fcc_q3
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
                STA     33,S   ; fccstk d=0 b=33
                TAY
                LDA     _fcc_long_hi
                STA     35,S   ; fccstk d=0 b=35
                LDA     _fcc_q2
                STA     37,S   ; fccstk d=0 b=37
                LDA     _fcc_q3
                STA     39,S   ; fccstk d=0 b=39
                TYA
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_long_hi
                LDA     5,S   ; fccstk d=0 b=5
                STZ     _fcc_q2
                STZ     _fcc_q3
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
                STA     _fcc_long_hi
                LDA     21,S   ; fccstk d=8 b=13
                STZ     _fcc_q2
                STZ     _fcc_q3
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
                STA     41,S   ; fccstk d=0 b=41
                TAY
                LDA     _fcc_long_hi
                STA     43,S   ; fccstk d=0 b=43
                LDA     _fcc_q2
                STA     45,S   ; fccstk d=0 b=45
                LDA     _fcc_q3
                STA     47,S   ; fccstk d=0 b=47
                TYA
                LDA     31,S   ; fccstk d=0 b=31
                STA     _fcc_q3
                LDA     29,S   ; fccstk d=0 b=29
                STA     _fcc_q2
                LDA     27,S   ; fccstk d=0 b=27
                STA     _fcc_long_hi
                LDA     25,S   ; fccstk d=0 b=25
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     47,S   ; fccstk d=8 b=39
                STA     _fcc_q3
                LDA     45,S   ; fccstk d=8 b=37
                STA     _fcc_q2
                LDA     43,S   ; fccstk d=8 b=35
                STA     _fcc_long_hi
                LDA     41,S   ; fccstk d=8 b=33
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
                FGX2_FARCALL _fcc_ll_add
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     31,S   ; fccstk d=8 b=23
                STA     _fcc_q3
                LDA     29,S   ; fccstk d=8 b=21
                STA     _fcc_q2
                LDA     27,S   ; fccstk d=8 b=19
                STA     _fcc_long_hi
                LDA     25,S   ; fccstk d=8 b=17
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #32
                STA     _fcc_long_b_lo
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_shru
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
                FGX2_FARCALL _fcc_ll_add
                STA     49,S   ; fccstk d=0 b=49
                TAY
                LDA     _fcc_long_hi
                STA     51,S   ; fccstk d=0 b=51
                LDA     _fcc_q2
                STA     53,S   ; fccstk d=0 b=53
                LDA     _fcc_q3
                STA     55,S   ; fccstk d=0 b=55
                TYA
                LDA     47,S   ; fccstk d=0 b=47
                STA     _fcc_q3
                LDA     45,S   ; fccstk d=0 b=45
                STA     _fcc_q2
                LDA     43,S   ; fccstk d=0 b=43
                STA     _fcc_long_hi
                LDA     41,S   ; fccstk d=0 b=41
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     63,S   ; fccstk d=8 b=55
                STA     _fcc_q3
                LDA     61,S   ; fccstk d=8 b=53
                STA     _fcc_q2
                LDA     59,S   ; fccstk d=8 b=51
                STA     _fcc_long_hi
                LDA     57,S   ; fccstk d=8 b=49
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #32
                STA     _fcc_long_b_lo
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_shru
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
                FGX2_FARCALL _fcc_ll_add
                STA     57,S   ; fccstk d=0 b=57
                TAY
                LDA     _fcc_long_hi
                STA     59,S   ; fccstk d=0 b=59
                LDA     _fcc_q2
                STA     61,S   ; fccstk d=0 b=61
                LDA     _fcc_q3
                STA     63,S   ; fccstk d=0 b=63
                TYA
                LDA     23,S   ; fccstk d=0 b=23
                STA     _fcc_q3
                LDA     21,S   ; fccstk d=0 b=21
                STA     _fcc_q2
                LDA     19,S   ; fccstk d=0 b=19
                STA     _fcc_long_hi
                LDA     17,S   ; fccstk d=0 b=17
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                STZ     _fcc_q3
                STZ     _fcc_q2
                LDA     #65535
                STA     _fcc_long_hi
                LDA     #65535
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
                FGX2_FARCALL _fcc_ll_and
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     63,S   ; fccstk d=8 b=55
                STA     _fcc_q3
                LDA     61,S   ; fccstk d=8 b=53
                STA     _fcc_q2
                LDA     59,S   ; fccstk d=8 b=51
                STA     _fcc_long_hi
                LDA     57,S   ; fccstk d=8 b=49
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                STZ     _fcc_q3
                STZ     _fcc_q2
                LDA     #65535
                STA     _fcc_long_hi
                LDA     #65535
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
                FGX2_FARCALL _fcc_ll_and
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #32
                STA     _fcc_long_b_lo
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_shl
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
                FGX2_FARCALL _fcc_ll_or
                STA     65,S   ; fccstk d=0 b=65
                TAY
                LDA     _fcc_long_hi
                STA     67,S   ; fccstk d=0 b=67
                LDA     _fcc_q2
                STA     69,S   ; fccstk d=0 b=69
                LDA     _fcc_q3
                STA     71,S   ; fccstk d=0 b=71
                TYA
                LDA     63,S   ; fccstk d=0 b=63
                STA     _fcc_q3
                LDA     61,S   ; fccstk d=0 b=61
                STA     _fcc_q2
                LDA     59,S   ; fccstk d=0 b=59
                STA     _fcc_long_hi
                LDA     57,S   ; fccstk d=0 b=57
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                STZ     _fcc_q3
                STZ     _fcc_q2
                STZ     _fcc_long_hi
                LDA     #1
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #41
                STA     _fcc_long_b_lo
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_shl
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
                FGX2_FARCALL _fcc_ll_and
                ORA     _fcc_long_hi
                ORA     _fcc_q2
                ORA     _fcc_q3
                BNE     *+5
                BRL     _softdouble_L56
                LDA     22+_softdouble_mulhi64Aligned_FRAMESIZE,S   ; fccstk d=0 b=22 fs
                STA     _fcc_fpr0+2
                LDA     20+_softdouble_mulhi64Aligned_FRAMESIZE,S   ; fccstk d=0 b=20 fs
                STA     _fcc_fpr0
                LDA     #1
                STA     [_fcc_fpr0]
                LDA     71,S   ; fccstk d=0 b=71
                STA     _fcc_q3
                LDA     69,S   ; fccstk d=0 b=69
                STA     _fcc_q2
                LDA     67,S   ; fccstk d=0 b=67
                STA     _fcc_long_hi
                LDA     65,S   ; fccstk d=0 b=65
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #52
                STA     _fcc_long_b_lo
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_shru
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #1
                JSR     _fcc_long_from_int
                LDX     #0
                BIT     _fcc_long_hi
                BPL     *+5
                LDX     #$FFFF
                STX     _fcc_q2
                STX     _fcc_q3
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
                FGX2_FARCALL _fcc_ll_and
                STA     73,S   ; fccstk d=0 b=73
                LDA     71,S   ; fccstk d=0 b=71
                STA     _fcc_q3
                LDA     69,S   ; fccstk d=0 b=69
                STA     _fcc_q2
                LDA     67,S   ; fccstk d=0 b=67
                STA     _fcc_long_hi
                LDA     65,S   ; fccstk d=0 b=65
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                STZ     _fcc_q3
                STZ     _fcc_q2
                STZ     _fcc_long_hi
                LDA     #1
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #52
                STA     _fcc_long_b_lo
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_shl
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #1
                JSR     _fcc_long_from_int
                LDX     #0
                BIT     _fcc_long_hi
                BPL     *+5
                LDX     #$FFFF
                STX     _fcc_q2
                STX     _fcc_q3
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
                FGX2_FARCALL _fcc_ll_sub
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
                FGX2_FARCALL _fcc_ll_and
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #0
                JSR     _fcc_long_from_int
                LDX     #0
                BIT     _fcc_long_hi
                BPL     *+5
                LDX     #$FFFF
                STX     _fcc_q2
                STX     _fcc_q3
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
                FGX2_FARCALL _fcc_ll_cmpu
                BNE     *+7
                LDA     #0
                BRA     *+5
                LDA     #1
                STA     75,S   ; fccstk d=0 b=75
                LDA     26+_softdouble_mulhi64Aligned_FRAMESIZE,S   ; fccstk d=0 b=26 fs
                STA     _fcc_fpr0+2
                LDA     24+_softdouble_mulhi64Aligned_FRAMESIZE,S   ; fccstk d=0 b=24 fs
                STA     _fcc_fpr0
                LDA     73,S   ; fccstk d=0 b=73
                ASL
                ORA     75,S   ; fccstk d=0 b=75
                STA     [_fcc_fpr0]
                LDA     63,S   ; fccstk d=0 b=63
                STA     _fcc_q3
                LDA     61,S   ; fccstk d=0 b=61
                STA     _fcc_q2
                LDA     59,S   ; fccstk d=0 b=59
                STA     _fcc_long_hi
                LDA     57,S   ; fccstk d=0 b=57
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #11
                STA     _fcc_long_b_lo
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_shl
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     79,S   ; fccstk d=8 b=71
                STA     _fcc_q3
                LDA     77,S   ; fccstk d=8 b=69
                STA     _fcc_q2
                LDA     75,S   ; fccstk d=8 b=67
                STA     _fcc_long_hi
                LDA     73,S   ; fccstk d=8 b=65
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #53
                STA     _fcc_long_b_lo
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_shru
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
                FGX2_FARCALL _fcc_ll_or
                TAY
                TSC
                CLC
                ADC     #_softdouble_mulhi64Aligned_FRAMESIZE
                TCS
                TYA
                RTL
_softdouble_L56
                LDA     22+_softdouble_mulhi64Aligned_FRAMESIZE,S   ; fccstk d=0 b=22 fs
                STA     _fcc_fpr0+2
                LDA     20+_softdouble_mulhi64Aligned_FRAMESIZE,S   ; fccstk d=0 b=20 fs
                STA     _fcc_fpr0
                LDA     #0
                STA     [_fcc_fpr0]
                LDA     71,S   ; fccstk d=0 b=71
                STA     _fcc_q3
                LDA     69,S   ; fccstk d=0 b=69
                STA     _fcc_q2
                LDA     67,S   ; fccstk d=0 b=67
                STA     _fcc_long_hi
                LDA     65,S   ; fccstk d=0 b=65
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #51
                STA     _fcc_long_b_lo
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_shru
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #1
                JSR     _fcc_long_from_int
                LDX     #0
                BIT     _fcc_long_hi
                BPL     *+5
                LDX     #$FFFF
                STX     _fcc_q2
                STX     _fcc_q3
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
                FGX2_FARCALL _fcc_ll_and
                STA     77,S   ; fccstk d=0 b=77
                LDA     71,S   ; fccstk d=0 b=71
                STA     _fcc_q3
                LDA     69,S   ; fccstk d=0 b=69
                STA     _fcc_q2
                LDA     67,S   ; fccstk d=0 b=67
                STA     _fcc_long_hi
                LDA     65,S   ; fccstk d=0 b=65
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                STZ     _fcc_q3
                STZ     _fcc_q2
                STZ     _fcc_long_hi
                LDA     #1
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #51
                STA     _fcc_long_b_lo
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_shl
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #1
                JSR     _fcc_long_from_int
                LDX     #0
                BIT     _fcc_long_hi
                BPL     *+5
                LDX     #$FFFF
                STX     _fcc_q2
                STX     _fcc_q3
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
                FGX2_FARCALL _fcc_ll_sub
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
                FGX2_FARCALL _fcc_ll_and
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #0
                JSR     _fcc_long_from_int
                LDX     #0
                BIT     _fcc_long_hi
                BPL     *+5
                LDX     #$FFFF
                STX     _fcc_q2
                STX     _fcc_q3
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
                FGX2_FARCALL _fcc_ll_cmpu
                BNE     *+7
                LDA     #0
                BRA     *+5
                LDA     #1
                STA     79,S   ; fccstk d=0 b=79
                LDA     26+_softdouble_mulhi64Aligned_FRAMESIZE,S   ; fccstk d=0 b=26 fs
                STA     _fcc_fpr0+2
                LDA     24+_softdouble_mulhi64Aligned_FRAMESIZE,S   ; fccstk d=0 b=24 fs
                STA     _fcc_fpr0
                LDA     77,S   ; fccstk d=0 b=77
                ASL
                ORA     79,S   ; fccstk d=0 b=79
                STA     [_fcc_fpr0]
                LDA     63,S   ; fccstk d=0 b=63
                STA     _fcc_q3
                LDA     61,S   ; fccstk d=0 b=61
                STA     _fcc_q2
                LDA     59,S   ; fccstk d=0 b=59
                STA     _fcc_long_hi
                LDA     57,S   ; fccstk d=0 b=57
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #12
                STA     _fcc_long_b_lo
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_shl
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     79,S   ; fccstk d=8 b=71
                STA     _fcc_q3
                LDA     77,S   ; fccstk d=8 b=69
                STA     _fcc_q2
                LDA     75,S   ; fccstk d=8 b=67
                STA     _fcc_long_hi
                LDA     73,S   ; fccstk d=8 b=65
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #52
                STA     _fcc_long_b_lo
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_shru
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
                FGX2_FARCALL _fcc_ll_or
                TAY
                TSC
                CLC
                ADC     #_softdouble_mulhi64Aligned_FRAMESIZE
                TCS
                TYA
                RTL
_softdouble_mulhi64Aligned_FRAMESIZE   EQU     80
_softdouble_mulhi64Aligned_STKGUARD    EQU     0
                FGX2_EXPORT __muldf3
__muldf3            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #__muldf3_FRAMESIZE
__muldf3_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #16
                PEI     _fcc_fpr0+2
                PHA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #32
                PEI     _fcc_fpr0+2
                PHA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PEI     _fcc_fpr0+2
                PHA
                LDA     24+__muldf3_FRAMESIZE,S   ; fccstk d=12 b=12 fs
                STA     _fcc_q3
                LDA     22+__muldf3_FRAMESIZE,S   ; fccstk d=12 b=10 fs
                STA     _fcc_q2
                LDA     20+__muldf3_FRAMESIZE,S   ; fccstk d=12 b=8 fs
                STA     _fcc_long_hi
                LDA     18+__muldf3_FRAMESIZE,S   ; fccstk d=12 b=6 fs
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL _softdouble_dclass
                TAY
                TSC
                CLC
                ADC     #20
                TCS
                TYA
                STA     37,S   ; fccstk d=0 b=37
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #24
                PEI     _fcc_fpr0+2
                PHA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #34
                PEI     _fcc_fpr0+2
                PHA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #8
                PEI     _fcc_fpr0+2
                PHA
                LDA     32+__muldf3_FRAMESIZE,S   ; fccstk d=12 b=20 fs
                STA     _fcc_q3
                LDA     30+__muldf3_FRAMESIZE,S   ; fccstk d=12 b=18 fs
                STA     _fcc_q2
                LDA     28+__muldf3_FRAMESIZE,S   ; fccstk d=12 b=16 fs
                STA     _fcc_long_hi
                LDA     26+__muldf3_FRAMESIZE,S   ; fccstk d=12 b=14 fs
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL _softdouble_dclass
                TAY
                TSC
                CLC
                ADC     #20
                TCS
                TYA
                STA     39,S   ; fccstk d=0 b=39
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
                FGX2_FARCALL _fcc_ll_xor
                STA     41,S   ; fccstk d=0 b=41
                TAY
                LDA     _fcc_long_hi
                STA     43,S   ; fccstk d=0 b=43
                LDA     _fcc_q2
                STA     45,S   ; fccstk d=0 b=45
                LDA     _fcc_q3
                STA     47,S   ; fccstk d=0 b=47
                TYA
                LDA     37,S   ; fccstk d=0 b=37
                BEQ     _softdouble_L58
                LDA     39,S   ; fccstk d=0 b=39
                BNE     _softdouble_L57
_softdouble_L58
                LDA     47,S   ; fccstk d=0 b=47
                STA     _fcc_q3
                LDA     45,S   ; fccstk d=0 b=45
                STA     _fcc_q2
                LDA     43,S   ; fccstk d=0 b=43
                STA     _fcc_long_hi
                LDA     41,S   ; fccstk d=0 b=41
                TAY
                TSC
                CLC
                ADC     #__muldf3_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_softdouble_L57
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #50
                PEI     _fcc_fpr0+2
                PHA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #48
                PEI     _fcc_fpr0+2
                PHA
                LDA     39,S   ; fccstk d=8 b=31
                STA     _fcc_q3
                LDA     37,S   ; fccstk d=8 b=29
                STA     _fcc_q2
                LDA     35,S   ; fccstk d=8 b=27
                STA     _fcc_long_hi
                LDA     33,S   ; fccstk d=8 b=25
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     39,S   ; fccstk d=16 b=23
                STA     _fcc_q3
                LDA     37,S   ; fccstk d=16 b=21
                STA     _fcc_q2
                LDA     35,S   ; fccstk d=16 b=19
                STA     _fcc_long_hi
                LDA     33,S   ; fccstk d=16 b=17
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL _softdouble_mulhi64Aligned
                TAY
                TSC
                CLC
                ADC     #24
                TCS
                TYA
                STA     53,S   ; fccstk d=0 b=53
                TAY
                LDA     _fcc_long_hi
                STA     55,S   ; fccstk d=0 b=55
                LDA     _fcc_q2
                STA     57,S   ; fccstk d=0 b=57
                LDA     _fcc_q3
                STA     59,S   ; fccstk d=0 b=59
                TYA
                LDA     33,S   ; fccstk d=0 b=33
                CLC
                ADC     35,S   ; fccstk d=0 b=35
                CLC
                ADC     49,S   ; fccstk d=0 b=49
                STA     61,S   ; fccstk d=0 b=61
                LDA     51,S   ; fccstk d=0 b=51
                LSR
                AND     #1
                STA     63,S   ; fccstk d=0 b=63
                LDA     51,S   ; fccstk d=0 b=51
                TAX
                AND     #1
                STA     65,S   ; fccstk d=0 b=65
                LDA     63,S   ; fccstk d=0 b=63
                BNE     *+5
                BRL     _softdouble_L59
                LDA     65,S   ; fccstk d=0 b=65
                CMP     #0
                BNE     _softdouble_L60
                LDA     59,S   ; fccstk d=0 b=59
                STA     _fcc_q3
                LDA     57,S   ; fccstk d=0 b=57
                STA     _fcc_q2
                LDA     55,S   ; fccstk d=0 b=55
                STA     _fcc_long_hi
                LDA     53,S   ; fccstk d=0 b=53
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #1
                JSR     _fcc_long_from_int
                LDX     #0
                BIT     _fcc_long_hi
                BPL     *+5
                LDX     #$FFFF
                STX     _fcc_q2
                STX     _fcc_q3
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
                FGX2_FARCALL _fcc_ll_and
                ORA     _fcc_long_hi
                ORA     _fcc_q2
                ORA     _fcc_q3
                BNE     *+5
                BRL     _softdouble_L59
_softdouble_L60
                LDA     59,S   ; fccstk d=0 b=59
                STA     _fcc_q3
                LDA     57,S   ; fccstk d=0 b=57
                STA     _fcc_q2
                LDA     55,S   ; fccstk d=0 b=55
                STA     _fcc_long_hi
                LDA     53,S   ; fccstk d=0 b=53
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                CLC
                ADC     #1
                TAY
                LDA     _fcc_long_hi
                ADC     #0
                STA     _fcc_long_hi
                LDA     _fcc_q2
                ADC     #0
                STA     _fcc_q2
                LDA     _fcc_q3
                ADC     #0
                STA     _fcc_q3
                TYA
                STA     61,S   ; fccstk d=8 b=53
                TAY
                LDA     _fcc_long_hi
                STA     63,S   ; fccstk d=8 b=55
                LDA     _fcc_q2
                STA     65,S   ; fccstk d=8 b=57
                LDA     _fcc_q3
                STA     67,S   ; fccstk d=8 b=59
                TYA
                PLA
                TAY
                PLA
                PLA
                PLA
                TYA
                LDA     59,S   ; fccstk d=0 b=59
                STA     _fcc_q3
                LDA     57,S   ; fccstk d=0 b=57
                STA     _fcc_q2
                LDA     55,S   ; fccstk d=0 b=55
                STA     _fcc_long_hi
                LDA     53,S   ; fccstk d=0 b=53
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                STZ     _fcc_q3
                STZ     _fcc_q2
                STZ     _fcc_long_hi
                LDA     #1
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #53
                STA     _fcc_long_b_lo
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_shl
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
                FGX2_FARCALL _fcc_ll_and
                ORA     _fcc_long_hi
                ORA     _fcc_q2
                ORA     _fcc_q3
                BEQ     _softdouble_L61
                LDA     59,S   ; fccstk d=0 b=59
                STA     _fcc_q3
                LDA     57,S   ; fccstk d=0 b=57
                STA     _fcc_q2
                LDA     55,S   ; fccstk d=0 b=55
                STA     _fcc_long_hi
                LDA     53,S   ; fccstk d=0 b=53
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #1
                STA     _fcc_long_b_lo
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_shru
                STA     53,S   ; fccstk d=0 b=53
                TAY
                LDA     _fcc_long_hi
                STA     55,S   ; fccstk d=0 b=55
                LDA     _fcc_q2
                STA     57,S   ; fccstk d=0 b=57
                LDA     _fcc_q3
                STA     59,S   ; fccstk d=0 b=59
                TYA
                LDA     61,S   ; fccstk d=0 b=61
                INC
                STA     61,S   ; fccstk d=0 b=61
_softdouble_L61
_softdouble_L59
                LDA     59,S   ; fccstk d=0 b=59
                STA     _fcc_q3
                LDA     57,S   ; fccstk d=0 b=57
                STA     _fcc_q2
                LDA     55,S   ; fccstk d=0 b=55
                STA     _fcc_long_hi
                LDA     53,S   ; fccstk d=0 b=53
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     69,S   ; fccstk d=8 b=61
                PHA
                LDA     57,S   ; fccstk d=10 b=47
                STA     _fcc_q3
                LDA     55,S   ; fccstk d=10 b=45
                STA     _fcc_q2
                LDA     53,S   ; fccstk d=10 b=43
                STA     _fcc_long_hi
                LDA     51,S   ; fccstk d=10 b=41
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL _softdouble_dpack
                TAY
                TSC
                CLC
                ADC     #18
                TCS
                TYA
                TAY
                TSC
                CLC
                ADC     #__muldf3_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
__muldf3_FRAMESIZE   EQU     66
__muldf3_STKGUARD    EQU     0
                FGX2_EXPORT __divdf3
__divdf3            ENT
                PEI     _fcc_fb
                PEI     _fcc_img16
                TSC
                SEC
                SBC     #__divdf3_FRAMESIZE-2
__divdf3_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #16
                PEI     _fcc_fpr0+2
                PHA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #32
                PEI     _fcc_fpr0+2
                PHA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PEI     _fcc_fpr0+2
                PHA
                LDA     24+__divdf3_FRAMESIZE,S   ; fccstk d=12 b=12 fs
                STA     _fcc_q3
                LDA     22+__divdf3_FRAMESIZE,S   ; fccstk d=12 b=10 fs
                STA     _fcc_q2
                LDA     20+__divdf3_FRAMESIZE,S   ; fccstk d=12 b=8 fs
                STA     _fcc_long_hi
                LDA     18+__divdf3_FRAMESIZE,S   ; fccstk d=12 b=6 fs
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL _softdouble_dclass
                TAY
                TSC
                CLC
                ADC     #20
                TCS
                TYA
                STA     37,S   ; fccstk d=0 b=37
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #24
                PEI     _fcc_fpr0+2
                PHA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #34
                PEI     _fcc_fpr0+2
                PHA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #8
                PEI     _fcc_fpr0+2
                PHA
                LDA     32+__divdf3_FRAMESIZE,S   ; fccstk d=12 b=20 fs
                STA     _fcc_q3
                LDA     30+__divdf3_FRAMESIZE,S   ; fccstk d=12 b=18 fs
                STA     _fcc_q2
                LDA     28+__divdf3_FRAMESIZE,S   ; fccstk d=12 b=16 fs
                STA     _fcc_long_hi
                LDA     26+__divdf3_FRAMESIZE,S   ; fccstk d=12 b=14 fs
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL _softdouble_dclass
                TAY
                TSC
                CLC
                ADC     #20
                TCS
                TYA
                STA     39,S   ; fccstk d=0 b=39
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
                FGX2_FARCALL _fcc_ll_xor
                STA     41,S   ; fccstk d=0 b=41
                TAY
                LDA     _fcc_long_hi
                STA     43,S   ; fccstk d=0 b=43
                LDA     _fcc_q2
                STA     45,S   ; fccstk d=0 b=45
                LDA     _fcc_q3
                STA     47,S   ; fccstk d=0 b=47
                TYA
                LDA     37,S   ; fccstk d=0 b=37
                BNE     _softdouble_L62
                LDA     47,S   ; fccstk d=0 b=47
                STA     _fcc_q3
                LDA     45,S   ; fccstk d=0 b=45
                STA     _fcc_q2
                LDA     43,S   ; fccstk d=0 b=43
                STA     _fcc_long_hi
                LDA     41,S   ; fccstk d=0 b=41
                TAY
                BRL     __divdf3_bandx
_softdouble_L62
                LDA     39,S   ; fccstk d=0 b=39
                BNE     _softdouble_L63
                LDA     47,S   ; fccstk d=0 b=47
                STA     _fcc_q3
                LDA     45,S   ; fccstk d=0 b=45
                STA     _fcc_q2
                LDA     43,S   ; fccstk d=0 b=43
                STA     _fcc_long_hi
                LDA     41,S   ; fccstk d=0 b=41
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #32752
                STA     _fcc_q3
                STZ     _fcc_q2
                STZ     _fcc_long_hi
                STZ     _fcc_long_b_lo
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
                FGX2_FARCALL _fcc_ll_or
                TAY
                BRL     __divdf3_bandx
_softdouble_L63
                LDA     33,S   ; fccstk d=0 b=33
                SEC
                SBC     35,S   ; fccstk d=0 b=35
                STA     49,S   ; fccstk d=0 b=49
                LDA     23,S   ; fccstk d=0 b=23
                STA     _fcc_q3
                LDA     21,S   ; fccstk d=0 b=21
                STA     _fcc_q2
                LDA     19,S   ; fccstk d=0 b=19
                STA     _fcc_long_hi
                LDA     17,S   ; fccstk d=0 b=17
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     39,S   ; fccstk d=8 b=31
                STA     _fcc_q3
                LDA     37,S   ; fccstk d=8 b=29
                STA     _fcc_q2
                LDA     35,S   ; fccstk d=8 b=27
                STA     _fcc_long_hi
                LDA     33,S   ; fccstk d=8 b=25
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
                FGX2_FARCALL _fcc_ll_cmpu
                BMI     *+7
                LDA     #0
                BRA     *+5
                LDA     #1
                CMP     #0
                BEQ     _softdouble_L64
                LDA     23,S   ; fccstk d=0 b=23
                STA     _fcc_q3
                LDA     21,S   ; fccstk d=0 b=21
                STA     _fcc_q2
                LDA     19,S   ; fccstk d=0 b=19
                STA     _fcc_long_hi
                LDA     17,S   ; fccstk d=0 b=17
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #1
                STA     _fcc_long_b_lo
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_shl
                STA     17,S   ; fccstk d=0 b=17
                TAY
                LDA     _fcc_long_hi
                STA     19,S   ; fccstk d=0 b=19
                LDA     _fcc_q2
                STA     21,S   ; fccstk d=0 b=21
                LDA     _fcc_q3
                STA     23,S   ; fccstk d=0 b=23
                TYA
                LDA     49,S   ; fccstk d=0 b=49
                SEC
                SBC     #1
                STA     49,S   ; fccstk d=0 b=49
_softdouble_L64
                LDA     #16
                STA     _fcc_q3
                STZ     _fcc_q2
                STZ     _fcc_long_hi
                LDA     #0
                STA     51,S   ; fccstk d=0 b=51
                TAY
                LDA     _fcc_long_hi
                STA     53,S   ; fccstk d=0 b=53
                LDA     _fcc_q2
                STA     55,S   ; fccstk d=0 b=55
                LDA     _fcc_q3
                STA     57,S   ; fccstk d=0 b=57
                TYA
                LDA     23,S   ; fccstk d=0 b=23
                STA     _fcc_q3
                LDA     21,S   ; fccstk d=0 b=21
                STA     _fcc_q2
                LDA     19,S   ; fccstk d=0 b=19
                STA     _fcc_long_hi
                LDA     17,S   ; fccstk d=0 b=17
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     39,S   ; fccstk d=8 b=31
                STA     _fcc_q3
                LDA     37,S   ; fccstk d=8 b=29
                STA     _fcc_q2
                LDA     35,S   ; fccstk d=8 b=27
                STA     _fcc_long_hi
                LDA     33,S   ; fccstk d=8 b=25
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
                FGX2_FARCALL _fcc_ll_sub
                STA     59,S   ; fccstk d=0 b=59
                TAY
                LDA     _fcc_long_hi
                STA     61,S   ; fccstk d=0 b=61
                LDA     _fcc_q2
                STA     63,S   ; fccstk d=0 b=63
                LDA     _fcc_q3
                STA     65,S   ; fccstk d=0 b=65
                TYA
                LDA     #51
                STA     _fcc_img16
_softdouble_L65
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                CMP     #0
                BPL     *+5
                BRL     _softdouble_L67
                LDA     65,S   ; fccstk d=0 b=65
                STA     _fcc_q3
                LDA     63,S   ; fccstk d=0 b=63
                STA     _fcc_q2
                LDA     61,S   ; fccstk d=0 b=61
                STA     _fcc_long_hi
                LDA     59,S   ; fccstk d=0 b=59
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #1
                STA     _fcc_long_b_lo
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_shl
                STA     59,S   ; fccstk d=0 b=59
                TAY
                LDA     _fcc_long_hi
                STA     61,S   ; fccstk d=0 b=61
                LDA     _fcc_q2
                STA     63,S   ; fccstk d=0 b=63
                LDA     _fcc_q3
                STA     65,S   ; fccstk d=0 b=65
                TYA
                LDA     65,S   ; fccstk d=0 b=65
                STA     _fcc_q3
                LDA     63,S   ; fccstk d=0 b=63
                STA     _fcc_q2
                LDA     61,S   ; fccstk d=0 b=61
                STA     _fcc_long_hi
                LDA     59,S   ; fccstk d=0 b=59
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     39,S   ; fccstk d=8 b=31
                STA     _fcc_q3
                LDA     37,S   ; fccstk d=8 b=29
                STA     _fcc_q2
                LDA     35,S   ; fccstk d=8 b=27
                STA     _fcc_long_hi
                LDA     33,S   ; fccstk d=8 b=25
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
                FGX2_FARCALL _fcc_ll_cmpu
                BPL     *+7
                LDA     #0
                BRA     *+5
                LDA     #1
                CMP     #0
                BNE     *+5
                BRL     _softdouble_L68
                LDA     65,S   ; fccstk d=0 b=65
                STA     _fcc_q3
                LDA     63,S   ; fccstk d=0 b=63
                STA     _fcc_q2
                LDA     61,S   ; fccstk d=0 b=61
                STA     _fcc_long_hi
                LDA     59,S   ; fccstk d=0 b=59
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     39,S   ; fccstk d=8 b=31
                STA     _fcc_q3
                LDA     37,S   ; fccstk d=8 b=29
                STA     _fcc_q2
                LDA     35,S   ; fccstk d=8 b=27
                STA     _fcc_long_hi
                LDA     33,S   ; fccstk d=8 b=25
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
                FGX2_FARCALL _fcc_ll_sub
                STA     59,S   ; fccstk d=0 b=59
                TAY
                LDA     _fcc_long_hi
                STA     61,S   ; fccstk d=0 b=61
                LDA     _fcc_q2
                STA     63,S   ; fccstk d=0 b=63
                LDA     _fcc_q3
                STA     65,S   ; fccstk d=0 b=65
                TYA
                LDA     57,S   ; fccstk d=0 b=57
                STA     _fcc_q3
                LDA     55,S   ; fccstk d=0 b=55
                STA     _fcc_q2
                LDA     53,S   ; fccstk d=0 b=53
                STA     _fcc_long_hi
                LDA     51,S   ; fccstk d=0 b=51
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                STZ     _fcc_q3
                STZ     _fcc_q2
                STZ     _fcc_long_hi
                LDA     #1
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img16
                STA     _fcc_long_b_lo
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_shl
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
                FGX2_FARCALL _fcc_ll_or
                STA     51,S   ; fccstk d=0 b=51
                TAY
                LDA     _fcc_long_hi
                STA     53,S   ; fccstk d=0 b=53
                LDA     _fcc_q2
                STA     55,S   ; fccstk d=0 b=55
                LDA     _fcc_q3
                STA     57,S   ; fccstk d=0 b=57
                TYA
_softdouble_L68
_softdouble_L66
                DEC     _fcc_img16
                BRL     _softdouble_L65
_softdouble_L67
                LDA     65,S   ; fccstk d=0 b=65
                STA     _fcc_q3
                LDA     63,S   ; fccstk d=0 b=63
                STA     _fcc_q2
                LDA     61,S   ; fccstk d=0 b=61
                STA     _fcc_long_hi
                LDA     59,S   ; fccstk d=0 b=59
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #1
                STA     _fcc_long_b_lo
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_shl
                STA     59,S   ; fccstk d=0 b=59
                TAY
                LDA     _fcc_long_hi
                STA     61,S   ; fccstk d=0 b=61
                LDA     _fcc_q2
                STA     63,S   ; fccstk d=0 b=63
                LDA     _fcc_q3
                STA     65,S   ; fccstk d=0 b=65
                TYA
                LDA     65,S   ; fccstk d=0 b=65
                STA     _fcc_q3
                LDA     63,S   ; fccstk d=0 b=63
                STA     _fcc_q2
                LDA     61,S   ; fccstk d=0 b=61
                STA     _fcc_long_hi
                LDA     59,S   ; fccstk d=0 b=59
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     39,S   ; fccstk d=8 b=31
                STA     _fcc_q3
                LDA     37,S   ; fccstk d=8 b=29
                STA     _fcc_q2
                LDA     35,S   ; fccstk d=8 b=27
                STA     _fcc_long_hi
                LDA     33,S   ; fccstk d=8 b=25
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
                FGX2_FARCALL _fcc_ll_cmpu
                BPL     *+7
                LDA     #0
                BRA     *+5
                LDA     #1
                BEQ     _softdouble_L69
                LDA     #1
                BRA     _softdouble_L70
_softdouble_L69
                LDA     #0
_softdouble_L70
                STA     69,S   ; fccstk d=0 b=69
                CMP     #0
                BEQ     _softdouble_L71
                LDA     65,S   ; fccstk d=0 b=65
                STA     _fcc_q3
                LDA     63,S   ; fccstk d=0 b=63
                STA     _fcc_q2
                LDA     61,S   ; fccstk d=0 b=61
                STA     _fcc_long_hi
                LDA     59,S   ; fccstk d=0 b=59
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     39,S   ; fccstk d=8 b=31
                STA     _fcc_q3
                LDA     37,S   ; fccstk d=8 b=29
                STA     _fcc_q2
                LDA     35,S   ; fccstk d=8 b=27
                STA     _fcc_long_hi
                LDA     33,S   ; fccstk d=8 b=25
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
                FGX2_FARCALL _fcc_ll_sub
                STA     59,S   ; fccstk d=0 b=59
                TAY
                LDA     _fcc_long_hi
                STA     61,S   ; fccstk d=0 b=61
                LDA     _fcc_q2
                STA     63,S   ; fccstk d=0 b=63
                LDA     _fcc_q3
                STA     65,S   ; fccstk d=0 b=65
                TYA
_softdouble_L71
                LDA     65,S   ; fccstk d=0 b=65
                STA     _fcc_q3
                LDA     63,S   ; fccstk d=0 b=63
                STA     _fcc_q2
                LDA     61,S   ; fccstk d=0 b=61
                STA     _fcc_long_hi
                LDA     59,S   ; fccstk d=0 b=59
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #0
                JSR     _fcc_long_from_int
                LDX     #0
                BIT     _fcc_long_hi
                BPL     *+5
                LDX     #$FFFF
                STX     _fcc_q2
                STX     _fcc_q3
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
                FGX2_FARCALL _fcc_ll_cmpu
                BNE     *+7
                LDA     #0
                BRA     *+5
                LDA     #1
                BEQ     _softdouble_L72
                LDA     #1
                BRA     _softdouble_L73
_softdouble_L72
                LDA     #0
_softdouble_L73
                STA     71,S   ; fccstk d=0 b=71
                LDA     69,S   ; fccstk d=0 b=69
                BNE     *+5
                BRL     _softdouble_L74
                LDA     71,S   ; fccstk d=0 b=71
                CMP     #0
                BNE     _softdouble_L75
                LDA     57,S   ; fccstk d=0 b=57
                STA     _fcc_q3
                LDA     55,S   ; fccstk d=0 b=55
                STA     _fcc_q2
                LDA     53,S   ; fccstk d=0 b=53
                STA     _fcc_long_hi
                LDA     51,S   ; fccstk d=0 b=51
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #1
                JSR     _fcc_long_from_int
                LDX     #0
                BIT     _fcc_long_hi
                BPL     *+5
                LDX     #$FFFF
                STX     _fcc_q2
                STX     _fcc_q3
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
                FGX2_FARCALL _fcc_ll_and
                ORA     _fcc_long_hi
                ORA     _fcc_q2
                ORA     _fcc_q3
                BNE     *+5
                BRL     _softdouble_L74
_softdouble_L75
                LDA     57,S   ; fccstk d=0 b=57
                STA     _fcc_q3
                LDA     55,S   ; fccstk d=0 b=55
                STA     _fcc_q2
                LDA     53,S   ; fccstk d=0 b=53
                STA     _fcc_long_hi
                LDA     51,S   ; fccstk d=0 b=51
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                CLC
                ADC     #1
                TAY
                LDA     _fcc_long_hi
                ADC     #0
                STA     _fcc_long_hi
                LDA     _fcc_q2
                ADC     #0
                STA     _fcc_q2
                LDA     _fcc_q3
                ADC     #0
                STA     _fcc_q3
                TYA
                STA     59,S   ; fccstk d=8 b=51
                TAY
                LDA     _fcc_long_hi
                STA     61,S   ; fccstk d=8 b=53
                LDA     _fcc_q2
                STA     63,S   ; fccstk d=8 b=55
                LDA     _fcc_q3
                STA     65,S   ; fccstk d=8 b=57
                TYA
                PLA
                TAY
                PLA
                PLA
                PLA
                TYA
                LDA     57,S   ; fccstk d=0 b=57
                STA     _fcc_q3
                LDA     55,S   ; fccstk d=0 b=55
                STA     _fcc_q2
                LDA     53,S   ; fccstk d=0 b=53
                STA     _fcc_long_hi
                LDA     51,S   ; fccstk d=0 b=51
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                STZ     _fcc_q3
                STZ     _fcc_q2
                STZ     _fcc_long_hi
                LDA     #1
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #53
                STA     _fcc_long_b_lo
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_shl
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
                FGX2_FARCALL _fcc_ll_and
                ORA     _fcc_long_hi
                ORA     _fcc_q2
                ORA     _fcc_q3
                BEQ     _softdouble_L76
                LDA     57,S   ; fccstk d=0 b=57
                STA     _fcc_q3
                LDA     55,S   ; fccstk d=0 b=55
                STA     _fcc_q2
                LDA     53,S   ; fccstk d=0 b=53
                STA     _fcc_long_hi
                LDA     51,S   ; fccstk d=0 b=51
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #1
                STA     _fcc_long_b_lo
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_shru
                STA     51,S   ; fccstk d=0 b=51
                TAY
                LDA     _fcc_long_hi
                STA     53,S   ; fccstk d=0 b=53
                LDA     _fcc_q2
                STA     55,S   ; fccstk d=0 b=55
                LDA     _fcc_q3
                STA     57,S   ; fccstk d=0 b=57
                TYA
                LDA     49,S   ; fccstk d=0 b=49
                INC
                STA     49,S   ; fccstk d=0 b=49
_softdouble_L76
_softdouble_L74
                LDA     57,S   ; fccstk d=0 b=57
                STA     _fcc_q3
                LDA     55,S   ; fccstk d=0 b=55
                STA     _fcc_q2
                LDA     53,S   ; fccstk d=0 b=53
                STA     _fcc_long_hi
                LDA     51,S   ; fccstk d=0 b=51
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     57,S   ; fccstk d=8 b=49
                PHA
                LDA     57,S   ; fccstk d=10 b=47
                STA     _fcc_q3
                LDA     55,S   ; fccstk d=10 b=45
                STA     _fcc_q2
                LDA     53,S   ; fccstk d=10 b=43
                STA     _fcc_long_hi
                LDA     51,S   ; fccstk d=10 b=41
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL _softdouble_dpack
                TAY
                TSC
                CLC
                ADC     #18
                TCS
                TYA
                TAY
__divdf3_bandx
                TSC
                CLC
                ADC     #__divdf3_FRAMESIZE-2
                TCS
                PLA
                STA     _fcc_img16
                PLA
                STA     _fcc_fb
                TYA
                RTL
__divdf3_FRAMESIZE   EQU     74
__divdf3_STKGUARD    EQU     0
                FGX2_EXPORT __cmpdf2
__cmpdf2            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #__cmpdf2_FRAMESIZE
__cmpdf2_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     12+__cmpdf2_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                STA     _fcc_q3
                LDA     10+__cmpdf2_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                STA     _fcc_q2
                LDA     8+__cmpdf2_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_long_hi
                LDA     6+__cmpdf2_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #32768
                STA     _fcc_q3
                STZ     _fcc_q2
                STZ     _fcc_long_hi
                STZ     _fcc_long_b_lo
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
                FGX2_FARCALL _fcc_ll_and
                STA     1,S   ; fccstk d=0 b=1
                TAY
                LDA     _fcc_long_hi
                STA     3,S   ; fccstk d=0 b=3
                LDA     _fcc_q2
                STA     5,S   ; fccstk d=0 b=5
                LDA     _fcc_q3
                STA     7,S   ; fccstk d=0 b=7
                TYA
                LDA     20+__cmpdf2_FRAMESIZE,S   ; fccstk d=0 b=20 fs
                STA     _fcc_q3
                LDA     18+__cmpdf2_FRAMESIZE,S   ; fccstk d=0 b=18 fs
                STA     _fcc_q2
                LDA     16+__cmpdf2_FRAMESIZE,S   ; fccstk d=0 b=16 fs
                STA     _fcc_long_hi
                LDA     14+__cmpdf2_FRAMESIZE,S   ; fccstk d=0 b=14 fs
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #32768
                STA     _fcc_q3
                STZ     _fcc_q2
                STZ     _fcc_long_hi
                STZ     _fcc_long_b_lo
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
                FGX2_FARCALL _fcc_ll_and
                STA     9,S   ; fccstk d=0 b=9
                TAY
                LDA     _fcc_long_hi
                STA     11,S   ; fccstk d=0 b=11
                LDA     _fcc_q2
                STA     13,S   ; fccstk d=0 b=13
                LDA     _fcc_q3
                STA     15,S   ; fccstk d=0 b=15
                TYA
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
                FGX2_FARCALL _fcc_ll_cmpu
                BNE     *+7
                LDA     #0
                BRA     *+5
                LDA     #1
                CMP     #0
                BNE     *+5
                BRL     _softdouble_L77
                LDA     12+__cmpdf2_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                STA     _fcc_q3
                LDA     10+__cmpdf2_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                STA     _fcc_q2
                LDA     8+__cmpdf2_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_long_hi
                LDA     6+__cmpdf2_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     28+__cmpdf2_FRAMESIZE,S   ; fccstk d=8 b=20 fs
                STA     _fcc_q3
                LDA     26+__cmpdf2_FRAMESIZE,S   ; fccstk d=8 b=18 fs
                STA     _fcc_q2
                LDA     24+__cmpdf2_FRAMESIZE,S   ; fccstk d=8 b=16 fs
                STA     _fcc_long_hi
                LDA     22+__cmpdf2_FRAMESIZE,S   ; fccstk d=8 b=14 fs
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
                FGX2_FARCALL _fcc_ll_or
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #1
                STA     _fcc_long_b_lo
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_shl
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #0
                JSR     _fcc_long_from_int
                LDX     #0
                BIT     _fcc_long_hi
                BPL     *+5
                LDX     #$FFFF
                STX     _fcc_q2
                STX     _fcc_q3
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
                FGX2_FARCALL _fcc_ll_cmpu
                BEQ     *+7
                LDA     #0
                BRA     *+5
                LDA     #1
                BEQ     _softdouble_L78
                LDA     #0
                TAY
                TSC
                CLC
                ADC     #__cmpdf2_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_softdouble_L78
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_q3
                LDA     5,S   ; fccstk d=0 b=5
                STA     _fcc_q2
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_long_hi
                LDA     1,S   ; fccstk d=0 b=1
                ORA     _fcc_long_hi
                ORA     _fcc_q2
                ORA     _fcc_q3
                BEQ     _softdouble_L79
                LDA     #$FFFF
                BRA     _softdouble_L80
_softdouble_L79
                LDA     #1
_softdouble_L80
                TAY
                TSC
                CLC
                ADC     #__cmpdf2_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_softdouble_L77
                LDA     12+__cmpdf2_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                STA     _fcc_q3
                LDA     10+__cmpdf2_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                STA     _fcc_q2
                LDA     8+__cmpdf2_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_long_hi
                LDA     6+__cmpdf2_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     28+__cmpdf2_FRAMESIZE,S   ; fccstk d=8 b=20 fs
                STA     _fcc_q3
                LDA     26+__cmpdf2_FRAMESIZE,S   ; fccstk d=8 b=18 fs
                STA     _fcc_q2
                LDA     24+__cmpdf2_FRAMESIZE,S   ; fccstk d=8 b=16 fs
                STA     _fcc_long_hi
                LDA     22+__cmpdf2_FRAMESIZE,S   ; fccstk d=8 b=14 fs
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
                FGX2_FARCALL _fcc_ll_cmpu
                BEQ     *+7
                LDA     #0
                BRA     *+5
                LDA     #1
                CMP     #0
                BEQ     _softdouble_L81
                LDA     #0
                TAY
                TSC
                CLC
                ADC     #__cmpdf2_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_softdouble_L81
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_q3
                LDA     5,S   ; fccstk d=0 b=5
                STA     _fcc_q2
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_long_hi
                LDA     1,S   ; fccstk d=0 b=1
                ORA     _fcc_long_hi
                ORA     _fcc_q2
                ORA     _fcc_q3
                BEQ     _softdouble_L82
                LDA     12+__cmpdf2_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                STA     _fcc_q3
                LDA     10+__cmpdf2_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                STA     _fcc_q2
                LDA     8+__cmpdf2_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_long_hi
                LDA     6+__cmpdf2_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     28+__cmpdf2_FRAMESIZE,S   ; fccstk d=8 b=20 fs
                STA     _fcc_q3
                LDA     26+__cmpdf2_FRAMESIZE,S   ; fccstk d=8 b=18 fs
                STA     _fcc_q2
                LDA     24+__cmpdf2_FRAMESIZE,S   ; fccstk d=8 b=16 fs
                STA     _fcc_long_hi
                LDA     22+__cmpdf2_FRAMESIZE,S   ; fccstk d=8 b=14 fs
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
                FGX2_FARCALL _fcc_ll_cmpu
                BMI     *+7
                LDA     #0
                BRA     *+5
                LDA     #1
                BEQ     _softdouble_L83
                LDA     #1
                BRA     _softdouble_L84
_softdouble_L83
                LDA     #$FFFF
_softdouble_L84
                TAY
                TSC
                CLC
                ADC     #__cmpdf2_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_softdouble_L82
                LDA     12+__cmpdf2_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                STA     _fcc_q3
                LDA     10+__cmpdf2_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                STA     _fcc_q2
                LDA     8+__cmpdf2_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_long_hi
                LDA     6+__cmpdf2_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     28+__cmpdf2_FRAMESIZE,S   ; fccstk d=8 b=20 fs
                STA     _fcc_q3
                LDA     26+__cmpdf2_FRAMESIZE,S   ; fccstk d=8 b=18 fs
                STA     _fcc_q2
                LDA     24+__cmpdf2_FRAMESIZE,S   ; fccstk d=8 b=16 fs
                STA     _fcc_long_hi
                LDA     22+__cmpdf2_FRAMESIZE,S   ; fccstk d=8 b=14 fs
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
                FGX2_FARCALL _fcc_ll_cmpu
                BMI     *+7
                LDA     #0
                BRA     *+5
                LDA     #1
                BEQ     _softdouble_L85
                LDA     #$FFFF
                BRA     _softdouble_L86
_softdouble_L85
                LDA     #1
_softdouble_L86
                TAY
                TSC
                CLC
                ADC     #__cmpdf2_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
__cmpdf2_FRAMESIZE   EQU     16
__cmpdf2_STKGUARD    EQU     0
                FGX2_EXPORT __unorddf2
__unorddf2            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #__unorddf2_FRAMESIZE
__unorddf2_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     12+__unorddf2_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                STA     _fcc_q3
                LDA     10+__unorddf2_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                STA     _fcc_q2
                LDA     8+__unorddf2_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_long_hi
                LDA     6+__unorddf2_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #52
                STA     _fcc_long_b_lo
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_shru
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #2047
                JSR     _fcc_long_from_int
                LDX     #0
                BIT     _fcc_long_hi
                BPL     *+5
                LDX     #$FFFF
                STX     _fcc_q2
                STX     _fcc_q3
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
                FGX2_FARCALL _fcc_ll_and
                STA     1,S   ; fccstk d=0 b=1
                TAY
                LDA     _fcc_long_hi
                STA     3,S   ; fccstk d=0 b=3
                LDA     _fcc_q2
                STA     5,S   ; fccstk d=0 b=5
                LDA     _fcc_q3
                STA     7,S   ; fccstk d=0 b=7
                TYA
                LDA     20+__unorddf2_FRAMESIZE,S   ; fccstk d=0 b=20 fs
                STA     _fcc_q3
                LDA     18+__unorddf2_FRAMESIZE,S   ; fccstk d=0 b=18 fs
                STA     _fcc_q2
                LDA     16+__unorddf2_FRAMESIZE,S   ; fccstk d=0 b=16 fs
                STA     _fcc_long_hi
                LDA     14+__unorddf2_FRAMESIZE,S   ; fccstk d=0 b=14 fs
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #52
                STA     _fcc_long_b_lo
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_shru
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #2047
                JSR     _fcc_long_from_int
                LDX     #0
                BIT     _fcc_long_hi
                BPL     *+5
                LDX     #$FFFF
                STX     _fcc_q2
                STX     _fcc_q3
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
                FGX2_FARCALL _fcc_ll_and
                STA     9,S   ; fccstk d=0 b=9
                TAY
                LDA     _fcc_long_hi
                STA     11,S   ; fccstk d=0 b=11
                LDA     _fcc_q2
                STA     13,S   ; fccstk d=0 b=13
                LDA     _fcc_q3
                STA     15,S   ; fccstk d=0 b=15
                TYA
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
                LDA     #2047
                JSR     _fcc_long_from_int
                LDX     #0
                BIT     _fcc_long_hi
                BPL     *+5
                LDX     #$FFFF
                STX     _fcc_q2
                STX     _fcc_q3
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
                FGX2_FARCALL _fcc_ll_cmpu
                BEQ     *+7
                LDA     #0
                BRA     *+5
                LDA     #1
                CMP     #0
                BNE     *+5
                BRL     _softdouble_L87
                LDA     12+__unorddf2_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                STA     _fcc_q3
                LDA     10+__unorddf2_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                STA     _fcc_q2
                LDA     8+__unorddf2_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_long_hi
                LDA     6+__unorddf2_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #15
                STA     _fcc_q3
                LDA     #65535
                STA     _fcc_q2
                LDA     #65535
                STA     _fcc_long_hi
                LDA     #65535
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
                FGX2_FARCALL _fcc_ll_and
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #0
                JSR     _fcc_long_from_int
                LDX     #0
                BIT     _fcc_long_hi
                BPL     *+5
                LDX     #$FFFF
                STX     _fcc_q2
                STX     _fcc_q3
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
                FGX2_FARCALL _fcc_ll_cmpu
                BNE     *+7
                LDA     #0
                BRA     *+5
                LDA     #1
                CMP     #0
                BEQ     _softdouble_L87
                LDA     #1
                TAY
                TSC
                CLC
                ADC     #__unorddf2_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_softdouble_L87
                LDA     15,S   ; fccstk d=0 b=15
                STA     _fcc_q3
                LDA     13,S   ; fccstk d=0 b=13
                STA     _fcc_q2
                LDA     11,S   ; fccstk d=0 b=11
                STA     _fcc_long_hi
                LDA     9,S   ; fccstk d=0 b=9
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #2047
                JSR     _fcc_long_from_int
                LDX     #0
                BIT     _fcc_long_hi
                BPL     *+5
                LDX     #$FFFF
                STX     _fcc_q2
                STX     _fcc_q3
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
                FGX2_FARCALL _fcc_ll_cmpu
                BEQ     *+7
                LDA     #0
                BRA     *+5
                LDA     #1
                CMP     #0
                BNE     *+5
                BRL     _softdouble_L88
                LDA     20+__unorddf2_FRAMESIZE,S   ; fccstk d=0 b=20 fs
                STA     _fcc_q3
                LDA     18+__unorddf2_FRAMESIZE,S   ; fccstk d=0 b=18 fs
                STA     _fcc_q2
                LDA     16+__unorddf2_FRAMESIZE,S   ; fccstk d=0 b=16 fs
                STA     _fcc_long_hi
                LDA     14+__unorddf2_FRAMESIZE,S   ; fccstk d=0 b=14 fs
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #15
                STA     _fcc_q3
                LDA     #65535
                STA     _fcc_q2
                LDA     #65535
                STA     _fcc_long_hi
                LDA     #65535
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
                FGX2_FARCALL _fcc_ll_and
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #0
                JSR     _fcc_long_from_int
                LDX     #0
                BIT     _fcc_long_hi
                BPL     *+5
                LDX     #$FFFF
                STX     _fcc_q2
                STX     _fcc_q3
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
                FGX2_FARCALL _fcc_ll_cmpu
                BNE     *+7
                LDA     #0
                BRA     *+5
                LDA     #1
                BEQ     _softdouble_L88
                LDA     #1
                TAY
                TSC
                CLC
                ADC     #__unorddf2_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_softdouble_L88
                LDA     #0
                TAY
                TSC
                CLC
                ADC     #__unorddf2_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
__unorddf2_FRAMESIZE   EQU     16
__unorddf2_STKGUARD    EQU     0
                FGX2_EXPORT __eqdf2
__eqdf2            ENT
                PEI     _fcc_fb
                TSC
__eqdf2_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     20+__eqdf2_FRAMESIZE,S   ; fccstk d=0 b=20 fs
                STA     _fcc_q3
                LDA     18+__eqdf2_FRAMESIZE,S   ; fccstk d=0 b=18 fs
                STA     _fcc_q2
                LDA     16+__eqdf2_FRAMESIZE,S   ; fccstk d=0 b=16 fs
                STA     _fcc_long_hi
                LDA     14+__eqdf2_FRAMESIZE,S   ; fccstk d=0 b=14 fs
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     20+__eqdf2_FRAMESIZE,S   ; fccstk d=8 b=12 fs
                STA     _fcc_q3
                LDA     18+__eqdf2_FRAMESIZE,S   ; fccstk d=8 b=10 fs
                STA     _fcc_q2
                LDA     16+__eqdf2_FRAMESIZE,S   ; fccstk d=8 b=8 fs
                STA     _fcc_long_hi
                LDA     14+__eqdf2_FRAMESIZE,S   ; fccstk d=8 b=6 fs
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL __cmpdf2
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                TAX
                STZ     _fcc_tmp_b
                TXA
                JSR     _fcc_ne16
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
__eqdf2_FRAMESIZE   EQU     0
__eqdf2_STKGUARD    EQU     0
                FGX2_EXPORT __nedf2
__nedf2            ENT
                PEI     _fcc_fb
                TSC
__nedf2_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     20+__nedf2_FRAMESIZE,S   ; fccstk d=0 b=20 fs
                STA     _fcc_q3
                LDA     18+__nedf2_FRAMESIZE,S   ; fccstk d=0 b=18 fs
                STA     _fcc_q2
                LDA     16+__nedf2_FRAMESIZE,S   ; fccstk d=0 b=16 fs
                STA     _fcc_long_hi
                LDA     14+__nedf2_FRAMESIZE,S   ; fccstk d=0 b=14 fs
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     20+__nedf2_FRAMESIZE,S   ; fccstk d=8 b=12 fs
                STA     _fcc_q3
                LDA     18+__nedf2_FRAMESIZE,S   ; fccstk d=8 b=10 fs
                STA     _fcc_q2
                LDA     16+__nedf2_FRAMESIZE,S   ; fccstk d=8 b=8 fs
                STA     _fcc_long_hi
                LDA     14+__nedf2_FRAMESIZE,S   ; fccstk d=8 b=6 fs
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL __cmpdf2
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                TAX
                STZ     _fcc_tmp_b
                TXA
                JSR     _fcc_ne16
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
__nedf2_FRAMESIZE   EQU     0
__nedf2_STKGUARD    EQU     0
                FGX2_EXPORT __ltdf2
__ltdf2            ENT
                PEI     _fcc_fb
                TSC
__ltdf2_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     20+__ltdf2_FRAMESIZE,S   ; fccstk d=0 b=20 fs
                STA     _fcc_q3
                LDA     18+__ltdf2_FRAMESIZE,S   ; fccstk d=0 b=18 fs
                STA     _fcc_q2
                LDA     16+__ltdf2_FRAMESIZE,S   ; fccstk d=0 b=16 fs
                STA     _fcc_long_hi
                LDA     14+__ltdf2_FRAMESIZE,S   ; fccstk d=0 b=14 fs
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     20+__ltdf2_FRAMESIZE,S   ; fccstk d=8 b=12 fs
                STA     _fcc_q3
                LDA     18+__ltdf2_FRAMESIZE,S   ; fccstk d=8 b=10 fs
                STA     _fcc_q2
                LDA     16+__ltdf2_FRAMESIZE,S   ; fccstk d=8 b=8 fs
                STA     _fcc_long_hi
                LDA     14+__ltdf2_FRAMESIZE,S   ; fccstk d=8 b=6 fs
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL __cmpdf2
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                TAX
                STZ     _fcc_tmp_b
                TXA
                JSR     _fcc_lts16
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
__ltdf2_FRAMESIZE   EQU     0
__ltdf2_STKGUARD    EQU     0
                FGX2_EXPORT __ledf2
__ledf2            ENT
                PEI     _fcc_fb
                TSC
__ledf2_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     20+__ledf2_FRAMESIZE,S   ; fccstk d=0 b=20 fs
                STA     _fcc_q3
                LDA     18+__ledf2_FRAMESIZE,S   ; fccstk d=0 b=18 fs
                STA     _fcc_q2
                LDA     16+__ledf2_FRAMESIZE,S   ; fccstk d=0 b=16 fs
                STA     _fcc_long_hi
                LDA     14+__ledf2_FRAMESIZE,S   ; fccstk d=0 b=14 fs
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     20+__ledf2_FRAMESIZE,S   ; fccstk d=8 b=12 fs
                STA     _fcc_q3
                LDA     18+__ledf2_FRAMESIZE,S   ; fccstk d=8 b=10 fs
                STA     _fcc_q2
                LDA     16+__ledf2_FRAMESIZE,S   ; fccstk d=8 b=8 fs
                STA     _fcc_long_hi
                LDA     14+__ledf2_FRAMESIZE,S   ; fccstk d=8 b=6 fs
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL __cmpdf2
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                TAX
                STZ     _fcc_tmp_b
                TXA
                JSR     _fcc_les16
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
__ledf2_FRAMESIZE   EQU     0
__ledf2_STKGUARD    EQU     0
                FGX2_EXPORT __gtdf2
__gtdf2            ENT
                PEI     _fcc_fb
                TSC
__gtdf2_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     20+__gtdf2_FRAMESIZE,S   ; fccstk d=0 b=20 fs
                STA     _fcc_q3
                LDA     18+__gtdf2_FRAMESIZE,S   ; fccstk d=0 b=18 fs
                STA     _fcc_q2
                LDA     16+__gtdf2_FRAMESIZE,S   ; fccstk d=0 b=16 fs
                STA     _fcc_long_hi
                LDA     14+__gtdf2_FRAMESIZE,S   ; fccstk d=0 b=14 fs
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     20+__gtdf2_FRAMESIZE,S   ; fccstk d=8 b=12 fs
                STA     _fcc_q3
                LDA     18+__gtdf2_FRAMESIZE,S   ; fccstk d=8 b=10 fs
                STA     _fcc_q2
                LDA     16+__gtdf2_FRAMESIZE,S   ; fccstk d=8 b=8 fs
                STA     _fcc_long_hi
                LDA     14+__gtdf2_FRAMESIZE,S   ; fccstk d=8 b=6 fs
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL __cmpdf2
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                TAX
                STZ     _fcc_tmp_b
                TXA
                JSR     _fcc_gts16
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
__gtdf2_FRAMESIZE   EQU     0
__gtdf2_STKGUARD    EQU     0
                FGX2_EXPORT __gedf2
__gedf2            ENT
                PEI     _fcc_fb
                TSC
__gedf2_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     20+__gedf2_FRAMESIZE,S   ; fccstk d=0 b=20 fs
                STA     _fcc_q3
                LDA     18+__gedf2_FRAMESIZE,S   ; fccstk d=0 b=18 fs
                STA     _fcc_q2
                LDA     16+__gedf2_FRAMESIZE,S   ; fccstk d=0 b=16 fs
                STA     _fcc_long_hi
                LDA     14+__gedf2_FRAMESIZE,S   ; fccstk d=0 b=14 fs
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     20+__gedf2_FRAMESIZE,S   ; fccstk d=8 b=12 fs
                STA     _fcc_q3
                LDA     18+__gedf2_FRAMESIZE,S   ; fccstk d=8 b=10 fs
                STA     _fcc_q2
                LDA     16+__gedf2_FRAMESIZE,S   ; fccstk d=8 b=8 fs
                STA     _fcc_long_hi
                LDA     14+__gedf2_FRAMESIZE,S   ; fccstk d=8 b=6 fs
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL __cmpdf2
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                TAX
                STZ     _fcc_tmp_b
                TXA
                JSR     _fcc_ges16
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
__gedf2_FRAMESIZE   EQU     0
__gedf2_STKGUARD    EQU     0
                FGX2_EXPORT __extendsfdf2
__extendsfdf2            ENT
                TSC
                SEC
                SBC     #__extendsfdf2_FRAMESIZE
__extendsfdf2_stkok        TCS
                LDA     6+__extendsfdf2_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_long_hi
                LDA     4+__extendsfdf2_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STZ     _fcc_q2
                STZ     _fcc_q3
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #$8000
                STA     _fcc_long_hi
                LDA     #$0000
                STZ     _fcc_q2
                STZ     _fcc_q3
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
                FGX2_FARCALL _fcc_ll_and
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #32
                STA     _fcc_long_b_lo
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_shl
                STA     1,S   ; fccstk d=0 b=1
                TAY
                LDA     _fcc_long_hi
                STA     3,S   ; fccstk d=0 b=3
                LDA     _fcc_q2
                STA     5,S   ; fccstk d=0 b=5
                LDA     _fcc_q3
                STA     7,S   ; fccstk d=0 b=7
                TYA
                LDA     6+__extendsfdf2_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_long_hi
                LDA     _fcc_long_hi
                LSR
                LSR
                LSR
                LSR
                LSR
                LSR
                LSR
                STZ     _fcc_long_hi
                AND     #255
                STZ     _fcc_long_hi
                STA     9,S   ; fccstk d=0 b=9
                LDA     6+__extendsfdf2_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_long_hi
                LDA     4+__extendsfdf2_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                TAX
                LDA     _fcc_long_hi
                AND     #127
                STA     _fcc_long_hi
                TXA
                STA     11,S   ; fccstk d=0 b=11
                TAY
                LDA     _fcc_long_hi
                STA     13,S   ; fccstk d=0 b=13
                TYA
                LDA     9,S   ; fccstk d=0 b=9
                BNE     _softdouble_L89
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_q3
                LDA     5,S   ; fccstk d=0 b=5
                STA     _fcc_q2
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_long_hi
                LDA     1,S   ; fccstk d=0 b=1
                TAY
                TSC
                CLC
                ADC     #__extendsfdf2_FRAMESIZE
                TCS
                TYA
                RTL
_softdouble_L89
                LDA     9,S   ; fccstk d=0 b=9
                CMP     #255
                BEQ     *+5
                BRL     _softdouble_L90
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
                LDA     #32752
                STA     _fcc_q3
                STZ     _fcc_q2
                STZ     _fcc_long_hi
                STZ     _fcc_long_b_lo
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
                FGX2_FARCALL _fcc_ll_or
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     21,S   ; fccstk d=8 b=13
                STA     _fcc_long_hi
                LDA     19,S   ; fccstk d=8 b=11
                STZ     _fcc_q2
                STZ     _fcc_q3
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #29
                STA     _fcc_long_b_lo
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_shl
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
                FGX2_FARCALL _fcc_ll_or
                TAY
                TSC
                CLC
                ADC     #__extendsfdf2_FRAMESIZE
                TCS
                TYA
                RTL
_softdouble_L90
                LDA     9,S   ; fccstk d=0 b=9
                SEC
                SBC     #127
                STA     15,S   ; fccstk d=0 b=15
                LDA     13,S   ; fccstk d=0 b=13
                STA     _fcc_long_hi
                LDA     11,S   ; fccstk d=0 b=11
                STZ     _fcc_q2
                STZ     _fcc_q3
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #29
                STA     _fcc_long_b_lo
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_shl
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #16
                STA     _fcc_q3
                STZ     _fcc_q2
                STZ     _fcc_long_hi
                STZ     _fcc_long_b_lo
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
                FGX2_FARCALL _fcc_ll_or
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
                PHA
                LDA     17,S   ; fccstk d=10 b=7
                STA     _fcc_q3
                LDA     15,S   ; fccstk d=10 b=5
                STA     _fcc_q2
                LDA     13,S   ; fccstk d=10 b=3
                STA     _fcc_long_hi
                LDA     11,S   ; fccstk d=10 b=1
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL _softdouble_dpack
                TAY
                TSC
                CLC
                ADC     #18
                TCS
                TYA
                TAY
                TSC
                CLC
                ADC     #__extendsfdf2_FRAMESIZE
                TCS
                TYA
                RTL
__extendsfdf2_FRAMESIZE   EQU     16
__extendsfdf2_STKGUARD    EQU     0
                FGX2_EXPORT __truncdfsf2
__truncdfsf2            ENT
                TSC
                SEC
                SBC     #__truncdfsf2_FRAMESIZE
__truncdfsf2_stkok        TCS
                LDA     10+__truncdfsf2_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                STA     _fcc_q3
                LDA     8+__truncdfsf2_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_q2
                LDA     6+__truncdfsf2_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_long_hi
                LDA     4+__truncdfsf2_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #32768
                STA     _fcc_q3
                STZ     _fcc_q2
                STZ     _fcc_long_hi
                STZ     _fcc_long_b_lo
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
                FGX2_FARCALL _fcc_ll_and
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #32
                STA     _fcc_long_b_lo
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_shru
                STA     1,S   ; fccstk d=0 b=1
                TAY
                LDA     _fcc_long_hi
                STA     3,S   ; fccstk d=0 b=3
                LDA     _fcc_q2
                STA     5,S   ; fccstk d=0 b=5
                LDA     _fcc_q3
                STA     7,S   ; fccstk d=0 b=7
                TYA
                LDA     10+__truncdfsf2_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                STA     _fcc_q3
                LDA     8+__truncdfsf2_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_q2
                LDA     6+__truncdfsf2_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_long_hi
                LDA     4+__truncdfsf2_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #52
                STA     _fcc_long_b_lo
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_shru
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #2047
                JSR     _fcc_long_from_int
                LDX     #0
                BIT     _fcc_long_hi
                BPL     *+5
                LDX     #$FFFF
                STX     _fcc_q2
                STX     _fcc_q3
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
                FGX2_FARCALL _fcc_ll_and
                STA     9,S   ; fccstk d=0 b=9
                LDA     10+__truncdfsf2_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                STA     _fcc_q3
                LDA     8+__truncdfsf2_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_q2
                LDA     6+__truncdfsf2_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_long_hi
                LDA     4+__truncdfsf2_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #15
                STA     _fcc_q3
                LDA     #65535
                STA     _fcc_q2
                LDA     #65535
                STA     _fcc_long_hi
                LDA     #65535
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
                FGX2_FARCALL _fcc_ll_and
                STA     11,S   ; fccstk d=0 b=11
                TAY
                LDA     _fcc_long_hi
                STA     13,S   ; fccstk d=0 b=13
                LDA     _fcc_q2
                STA     15,S   ; fccstk d=0 b=15
                LDA     _fcc_q3
                STA     17,S   ; fccstk d=0 b=17
                TYA
                LDA     9,S   ; fccstk d=0 b=9
                BNE     _softdouble_L91
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_q3
                LDA     5,S   ; fccstk d=0 b=5
                STA     _fcc_q2
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_long_hi
                LDA     1,S   ; fccstk d=0 b=1
                TAY
                TSC
                CLC
                ADC     #__truncdfsf2_FRAMESIZE
                TCS
                TYA
                RTL
_softdouble_L91
                LDA     9,S   ; fccstk d=0 b=9
                CMP     #2047
                BEQ     *+5
                BRL     _softdouble_L92
                LDA     17,S   ; fccstk d=0 b=17
                STA     _fcc_q3
                LDA     15,S   ; fccstk d=0 b=15
                STA     _fcc_q2
                LDA     13,S   ; fccstk d=0 b=13
                STA     _fcc_long_hi
                LDA     11,S   ; fccstk d=0 b=11
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #29
                STA     _fcc_long_b_lo
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_shru
                STA     19,S   ; fccstk d=0 b=19
                TAY
                LDA     _fcc_long_hi
                STA     21,S   ; fccstk d=0 b=21
                TYA
                LDA     17,S   ; fccstk d=0 b=17
                STA     _fcc_q3
                LDA     15,S   ; fccstk d=0 b=15
                STA     _fcc_q2
                LDA     13,S   ; fccstk d=0 b=13
                STA     _fcc_long_hi
                LDA     11,S   ; fccstk d=0 b=11
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #0
                JSR     _fcc_long_from_int
                LDX     #0
                BIT     _fcc_long_hi
                BPL     *+5
                LDX     #$FFFF
                STX     _fcc_q2
                STX     _fcc_q3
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
                FGX2_FARCALL _fcc_ll_cmpu
                BNE     *+7
                LDA     #0
                BRA     *+5
                LDA     #1
                CMP     #0
                BEQ     _softdouble_L93
                LDA     21,S   ; fccstk d=0 b=21
                STA     _fcc_long_hi
                LDA     19,S   ; fccstk d=0 b=19
                LDX     #0
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _softdouble_L93
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _softdouble_L93
                LDA     #$0040
                STA     _fcc_long_hi
                LDA     #$0000
                STA     19,S   ; fccstk d=0 b=19
                TAY
                LDA     _fcc_long_hi
                STA     21,S   ; fccstk d=0 b=21
                TYA
_softdouble_L93
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_q3
                LDA     5,S   ; fccstk d=0 b=5
                STA     _fcc_q2
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_long_hi
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                LDA     _fcc_long_hi
                ORA     #32640
                STA     _fcc_long_hi
                TXA
                PEI     _fcc_long_hi
                PHA
                LDA     25,S   ; fccstk d=4 b=21
                STA     _fcc_long_hi
                LDA     23,S   ; fccstk d=4 b=19
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_or
                TAY
                TSC
                CLC
                ADC     #__truncdfsf2_FRAMESIZE
                TCS
                TYA
                RTL
_softdouble_L92
                LDA     9,S   ; fccstk d=0 b=9
                SEC
                SBC     #1023
                STA     23,S   ; fccstk d=0 b=23
                CLC
                ADC     #127
                STA     25,S   ; fccstk d=0 b=25
                CMP     #0
                BEQ     *+4
                BPL     _softdouble_L94
_softdouble_L95
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_q3
                LDA     5,S   ; fccstk d=0 b=5
                STA     _fcc_q2
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_long_hi
                LDA     1,S   ; fccstk d=0 b=1
                TAY
                TSC
                CLC
                ADC     #__truncdfsf2_FRAMESIZE
                TCS
                TYA
                RTL
_softdouble_L94
                LDA     17,S   ; fccstk d=0 b=17
                STA     _fcc_q3
                LDA     15,S   ; fccstk d=0 b=15
                STA     _fcc_q2
                LDA     13,S   ; fccstk d=0 b=13
                STA     _fcc_long_hi
                LDA     11,S   ; fccstk d=0 b=11
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #29
                STA     _fcc_long_b_lo
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_shru
                STA     27,S   ; fccstk d=0 b=27
                TAY
                LDA     _fcc_long_hi
                STA     29,S   ; fccstk d=0 b=29
                TYA
                LDA     17,S   ; fccstk d=0 b=17
                STA     _fcc_q3
                LDA     15,S   ; fccstk d=0 b=15
                STA     _fcc_q2
                LDA     13,S   ; fccstk d=0 b=13
                STA     _fcc_long_hi
                LDA     11,S   ; fccstk d=0 b=11
                TAX
                LDA     _fcc_long_hi
                AND     #8191
                STA     _fcc_long_hi
                TXA
                STA     31,S   ; fccstk d=0 b=31
                TAY
                LDA     _fcc_long_hi
                STA     33,S   ; fccstk d=0 b=33
                TYA
                LDA     33,S   ; fccstk d=0 b=33
                STA     _fcc_long_hi
                LDA     31,S   ; fccstk d=0 b=31
                LDX     #0
                STX     _fcc_long_b_lo
                LDX     #4096
                STX     _fcc_long_b_hi
                STA     _fcc_long_gts_tmp_lo
                LDA     _fcc_long_b_lo
                CMP     _fcc_long_gts_tmp_lo
                LDA     _fcc_long_b_hi
                SBC     _fcc_long_hi
                BCC     _softdouble_L97
                LDA     33,S   ; fccstk d=0 b=33
                STA     _fcc_long_hi
                LDA     31,S   ; fccstk d=0 b=31
                LDX     #0
                STX     _fcc_long_b_lo
                LDX     #4096
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _softdouble_L96
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _softdouble_L96
                LDA     29,S   ; fccstk d=0 b=29
                STA     _fcc_long_hi
                LDA     27,S   ; fccstk d=0 b=27
                AND     #1
                STZ     _fcc_long_hi
                ORA     _fcc_long_hi
                BEQ     _softdouble_L96
_softdouble_L97
                LDA     #1
                JSR     _fcc_long_from_int
                STA     _fcc_long_b_lo
                LDA     _fcc_long_hi
                STA     _fcc_long_b_hi
                LDA     29,S   ; fccstk d=0 b=29
                STA     _fcc_long_hi
                LDA     27,S   ; fccstk d=0 b=27
                JSR     _fcc_long_add
                STA     27,S   ; fccstk d=0 b=27
                TAY
                LDA     _fcc_long_hi
                STA     29,S   ; fccstk d=0 b=29
                TYA
                LDA     29,S   ; fccstk d=0 b=29
                STA     _fcc_long_hi
                LDA     27,S   ; fccstk d=0 b=27
                LDX     #0
                STX     _fcc_long_b_lo
                LDX     #128
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _softdouble_L98
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _softdouble_L98
                LDA     #0
                STA     27,S   ; fccstk d=0 b=27
                TAY
                JSR     _fcc_long_from_int
                LDA     _fcc_long_hi
                STA     29,S   ; fccstk d=0 b=29
                TYA
                LDA     25,S   ; fccstk d=0 b=25
                INC
                STA     25,S   ; fccstk d=0 b=25
_softdouble_L98
_softdouble_L96
                LDA     25,S   ; fccstk d=0 b=25
                TAX
                SEC
                SBC     #255
                BVC     _softdouble_L100
                EOR     #$8000
_softdouble_L100
                BMI     _softdouble_L99
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_q3
                LDA     5,S   ; fccstk d=0 b=5
                STA     _fcc_q2
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_long_hi
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                LDA     _fcc_long_hi
                ORA     #32640
                STA     _fcc_long_hi
                TXA
                TAY
                TSC
                CLC
                ADC     #__truncdfsf2_FRAMESIZE
                TCS
                TYA
                RTL
_softdouble_L99
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_q3
                LDA     5,S   ; fccstk d=0 b=5
                STA     _fcc_q2
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_long_hi
                LDA     1,S   ; fccstk d=0 b=1
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     29,S   ; fccstk d=4 b=25
                JSR     _fcc_long_from_int
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                STA     _fcc_long_hi
                STZ     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_or
                PEI     _fcc_long_hi
                PHA
                LDA     33,S   ; fccstk d=4 b=29
                STA     _fcc_long_hi
                LDA     31,S   ; fccstk d=4 b=27
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_or
                TAY
                TSC
                CLC
                ADC     #__truncdfsf2_FRAMESIZE
                TCS
                TYA
                RTL
__truncdfsf2_FRAMESIZE   EQU     34
__truncdfsf2_STKGUARD    EQU     0
                FGX2_EXPORT __floatsidf
__floatsidf            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #__floatsidf_FRAMESIZE
__floatsidf_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     8+__floatsidf_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_long_hi
                LDA     6+__floatsidf_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                LDX     #0
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _softdouble_L101
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _softdouble_L101
                LDA     #0
                JSR     _fcc_long_from_int
                LDX     #0
                BIT     _fcc_long_hi
                BPL     *+5
                LDX     #$FFFF
                STX     _fcc_q2
                STX     _fcc_q3
                TAY
                TSC
                CLC
                ADC     #__floatsidf_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_softdouble_L101
                LDA     8+__floatsidf_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_long_hi
                LDA     6+__floatsidf_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                LDX     #0
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                LDA     _fcc_long_hi
                SBC     _fcc_long_b_hi
                BVC     _softdouble_L104
                EOR     #$8000
_softdouble_L104
                BPL     _softdouble_L102
                LDA     #32768
                STA     _fcc_q3
                STZ     _fcc_q2
                STZ     _fcc_long_hi
                LDA     #0
                BRA     _softdouble_L103
_softdouble_L102
                LDA     #0
                JSR     _fcc_long_from_int
                LDX     #0
                BIT     _fcc_long_hi
                BPL     *+5
                LDX     #$FFFF
                STX     _fcc_q2
                STX     _fcc_q3
_softdouble_L103
                STA     1,S   ; fccstk d=0 b=1
                TAY
                LDA     _fcc_long_hi
                STA     3,S   ; fccstk d=0 b=3
                LDA     _fcc_q2
                STA     5,S   ; fccstk d=0 b=5
                LDA     _fcc_q3
                STA     7,S   ; fccstk d=0 b=7
                TYA
                LDA     8+__floatsidf_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_long_hi
                LDA     6+__floatsidf_FRAMESIZE,S   ; fccstk d=0 b=6 fs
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
                LDA     8+__floatsidf_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_long_hi
                LDA     6+__floatsidf_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                LDX     #0
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                LDA     _fcc_long_hi
                SBC     _fcc_long_b_hi
                BVC     _softdouble_L106
                EOR     #$8000
_softdouble_L106
                BPL     _softdouble_L105
                LDA     15,S   ; fccstk d=0 b=15
                STA     _fcc_q3
                LDA     13,S   ; fccstk d=0 b=13
                STA     _fcc_q2
                LDA     11,S   ; fccstk d=0 b=11
                STA     _fcc_long_hi
                LDA     9,S   ; fccstk d=0 b=9
                FGX2_FARCALL _fcc_ll_neg
                STA     9,S   ; fccstk d=0 b=9
                TAY
                LDA     _fcc_long_hi
                STA     11,S   ; fccstk d=0 b=11
                LDA     _fcc_q2
                STA     13,S   ; fccstk d=0 b=13
                LDA     _fcc_q3
                STA     15,S   ; fccstk d=0 b=15
                TYA
_softdouble_L105
                LDA     #0
                STA     17,S   ; fccstk d=0 b=17
_softdouble_L107
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     15,S   ; fccstk d=0 b=15
                STA     _fcc_q3
                LDA     13,S   ; fccstk d=0 b=13
                STA     _fcc_q2
                LDA     11,S   ; fccstk d=0 b=11
                STA     _fcc_long_hi
                LDA     9,S   ; fccstk d=0 b=9
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #16
                STA     _fcc_q3
                STZ     _fcc_q2
                STZ     _fcc_long_hi
                STZ     _fcc_long_b_lo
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
                FGX2_FARCALL _fcc_ll_and
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #0
                JSR     _fcc_long_from_int
                LDX     #0
                BIT     _fcc_long_hi
                BPL     *+5
                LDX     #$FFFF
                STX     _fcc_q2
                STX     _fcc_q3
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
                FGX2_FARCALL _fcc_ll_cmpu
                BEQ     *+7
                LDA     #0
                BRA     *+5
                LDA     #1
                BEQ     _softdouble_L108
                LDA     15,S   ; fccstk d=0 b=15
                STA     _fcc_q3
                LDA     13,S   ; fccstk d=0 b=13
                STA     _fcc_q2
                LDA     11,S   ; fccstk d=0 b=11
                STA     _fcc_long_hi
                LDA     9,S   ; fccstk d=0 b=9
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #1
                STA     _fcc_long_b_lo
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_shl
                STA     9,S   ; fccstk d=0 b=9
                TAY
                LDA     _fcc_long_hi
                STA     11,S   ; fccstk d=0 b=11
                LDA     _fcc_q2
                STA     13,S   ; fccstk d=0 b=13
                LDA     _fcc_q3
                STA     15,S   ; fccstk d=0 b=15
                TYA
                LDA     17,S   ; fccstk d=0 b=17
                SEC
                SBC     #1
                STA     17,S   ; fccstk d=0 b=17
                BRL     _softdouble_L107
_softdouble_L108
                LDA     17,S   ; fccstk d=0 b=17
                TAX
                LDA     #31
                TAY
                TYA
                CLC
                ADC     #21
                STA     _fcc_tmp_b
                TXA
                CLC
                ADC     _fcc_tmp_b
                STA     17,S   ; fccstk d=0 b=17
                LDA     15,S   ; fccstk d=0 b=15
                STA     _fcc_q3
                LDA     13,S   ; fccstk d=0 b=13
                STA     _fcc_q2
                LDA     11,S   ; fccstk d=0 b=11
                STA     _fcc_long_hi
                LDA     9,S   ; fccstk d=0 b=9
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     25,S   ; fccstk d=8 b=17
                PHA
                LDA     17,S   ; fccstk d=10 b=7
                STA     _fcc_q3
                LDA     15,S   ; fccstk d=10 b=5
                STA     _fcc_q2
                LDA     13,S   ; fccstk d=10 b=3
                STA     _fcc_long_hi
                LDA     11,S   ; fccstk d=10 b=1
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL _softdouble_dpack
                TAY
                TSC
                CLC
                ADC     #18
                TCS
                TYA
                TAY
                TSC
                CLC
                ADC     #__floatsidf_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
__floatsidf_FRAMESIZE   EQU     18
__floatsidf_STKGUARD    EQU     0
                FGX2_EXPORT __floatunsidf
__floatunsidf            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #__floatunsidf_FRAMESIZE
__floatunsidf_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     8+__floatunsidf_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_long_hi
                LDA     6+__floatunsidf_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                LDX     #0
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _softdouble_L109
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _softdouble_L109
                LDA     #0
                JSR     _fcc_long_from_int
                LDX     #0
                BIT     _fcc_long_hi
                BPL     *+5
                LDX     #$FFFF
                STX     _fcc_q2
                STX     _fcc_q3
                TAY
                TSC
                CLC
                ADC     #__floatunsidf_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_softdouble_L109
                LDA     8+__floatunsidf_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_long_hi
                LDA     6+__floatunsidf_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STZ     _fcc_q2
                STZ     _fcc_q3
                STA     1,S   ; fccstk d=0 b=1
                TAY
                LDA     _fcc_long_hi
                STA     3,S   ; fccstk d=0 b=3
                LDA     _fcc_q2
                STA     5,S   ; fccstk d=0 b=5
                LDA     _fcc_q3
                STA     7,S   ; fccstk d=0 b=7
                TYA
                LDA     #0
                STA     9,S   ; fccstk d=0 b=9
_softdouble_L110
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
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
                LDA     #16
                STA     _fcc_q3
                STZ     _fcc_q2
                STZ     _fcc_long_hi
                STZ     _fcc_long_b_lo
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
                FGX2_FARCALL _fcc_ll_and
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #0
                JSR     _fcc_long_from_int
                LDX     #0
                BIT     _fcc_long_hi
                BPL     *+5
                LDX     #$FFFF
                STX     _fcc_q2
                STX     _fcc_q3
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
                FGX2_FARCALL _fcc_ll_cmpu
                BEQ     *+7
                LDA     #0
                BRA     *+5
                LDA     #1
                BEQ     _softdouble_L111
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
                LDA     #1
                STA     _fcc_long_b_lo
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_shl
                STA     1,S   ; fccstk d=0 b=1
                TAY
                LDA     _fcc_long_hi
                STA     3,S   ; fccstk d=0 b=3
                LDA     _fcc_q2
                STA     5,S   ; fccstk d=0 b=5
                LDA     _fcc_q3
                STA     7,S   ; fccstk d=0 b=7
                TYA
                LDA     9,S   ; fccstk d=0 b=9
                SEC
                SBC     #1
                STA     9,S   ; fccstk d=0 b=9
                BRL     _softdouble_L110
_softdouble_L111
                LDA     9,S   ; fccstk d=0 b=9
                TAX
                LDA     #31
                TAY
                TYA
                CLC
                ADC     #21
                STA     _fcc_tmp_b
                TXA
                CLC
                ADC     _fcc_tmp_b
                STA     9,S   ; fccstk d=0 b=9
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
                LDA     17,S   ; fccstk d=8 b=9
                PHA
                LDA     #0
                JSR     _fcc_long_from_int
                LDX     #0
                BIT     _fcc_long_hi
                BPL     *+5
                LDX     #$FFFF
                STX     _fcc_q2
                STX     _fcc_q3
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL _softdouble_dpack
                TAY
                TSC
                CLC
                ADC     #18
                TCS
                TYA
                TAY
                TSC
                CLC
                ADC     #__floatunsidf_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
__floatunsidf_FRAMESIZE   EQU     10
__floatunsidf_STKGUARD    EQU     0
                FGX2_EXPORT __fixdfsi
__fixdfsi            ENT
                TSC
                SEC
                SBC     #__fixdfsi_FRAMESIZE
__fixdfsi_stkok        TCS
                LDA     10+__fixdfsi_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                STA     _fcc_q3
                LDA     8+__fixdfsi_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_q2
                LDA     6+__fixdfsi_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_long_hi
                LDA     4+__fixdfsi_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #32768
                STA     _fcc_q3
                STZ     _fcc_q2
                STZ     _fcc_long_hi
                STZ     _fcc_long_b_lo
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
                FGX2_FARCALL _fcc_ll_and
                STA     1,S   ; fccstk d=0 b=1
                TAY
                LDA     _fcc_long_hi
                STA     3,S   ; fccstk d=0 b=3
                LDA     _fcc_q2
                STA     5,S   ; fccstk d=0 b=5
                LDA     _fcc_q3
                STA     7,S   ; fccstk d=0 b=7
                TYA
                LDA     10+__fixdfsi_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                STA     _fcc_q3
                LDA     8+__fixdfsi_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_q2
                LDA     6+__fixdfsi_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_long_hi
                LDA     4+__fixdfsi_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #52
                STA     _fcc_long_b_lo
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_shru
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #2047
                JSR     _fcc_long_from_int
                LDX     #0
                BIT     _fcc_long_hi
                BPL     *+5
                LDX     #$FFFF
                STX     _fcc_q2
                STX     _fcc_q3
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
                FGX2_FARCALL _fcc_ll_and
                STA     9,S   ; fccstk d=0 b=9
                CMP     #0
                BNE     _softdouble_L112
                LDA     #0
                JSR     _fcc_long_from_int
                TAY
                TSC
                CLC
                ADC     #__fixdfsi_FRAMESIZE
                TCS
                TYA
                RTL
_softdouble_L112
                LDA     9,S   ; fccstk d=0 b=9
                CMP     #2047
                BNE     _softdouble_L113
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_q3
                LDA     5,S   ; fccstk d=0 b=5
                STA     _fcc_q2
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_long_hi
                LDA     1,S   ; fccstk d=0 b=1
                ORA     _fcc_long_hi
                ORA     _fcc_q2
                ORA     _fcc_q3
                BEQ     _softdouble_L114
                LDA     #$8000
                STA     _fcc_long_hi
                LDA     #$0000
                BRA     _softdouble_L115
_softdouble_L114
                LDA     #$7FFF
                STA     _fcc_long_hi
                LDA     #$FFFF
_softdouble_L115
                TAY
                TSC
                CLC
                ADC     #__fixdfsi_FRAMESIZE
                TCS
                TYA
                RTL
_softdouble_L113
                LDA     9,S   ; fccstk d=0 b=9
                TAX
                SEC
                SBC     #1023
                STA     11,S   ; fccstk d=0 b=11
                CMP     #0
                BPL     _softdouble_L116
                LDA     #0
                JSR     _fcc_long_from_int
                TAY
                TSC
                CLC
                ADC     #__fixdfsi_FRAMESIZE
                TCS
                TYA
                RTL
_softdouble_L116
                LDA     11,S   ; fccstk d=0 b=11
                STA     _fcc_tmp_b
                LDA     #30
                SEC
                SBC     _fcc_tmp_b
                BVC     _softdouble_L118
                EOR     #$8000
_softdouble_L118
                BPL     _softdouble_L117
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_q3
                LDA     5,S   ; fccstk d=0 b=5
                STA     _fcc_q2
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_long_hi
                LDA     1,S   ; fccstk d=0 b=1
                ORA     _fcc_long_hi
                ORA     _fcc_q2
                ORA     _fcc_q3
                BEQ     _softdouble_L119
                LDA     #$8000
                STA     _fcc_long_hi
                LDA     #$0000
                BRA     _softdouble_L120
_softdouble_L119
                LDA     #$7FFF
                STA     _fcc_long_hi
                LDA     #$FFFF
_softdouble_L120
                TAY
                TSC
                CLC
                ADC     #__fixdfsi_FRAMESIZE
                TCS
                TYA
                RTL
_softdouble_L117
                LDA     10+__fixdfsi_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                STA     _fcc_q3
                LDA     8+__fixdfsi_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_q2
                LDA     6+__fixdfsi_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_long_hi
                LDA     4+__fixdfsi_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #15
                STA     _fcc_q3
                LDA     #65535
                STA     _fcc_q2
                LDA     #65535
                STA     _fcc_long_hi
                LDA     #65535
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
                FGX2_FARCALL _fcc_ll_and
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #16
                STA     _fcc_q3
                STZ     _fcc_q2
                STZ     _fcc_long_hi
                STZ     _fcc_long_b_lo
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
                FGX2_FARCALL _fcc_ll_or
                STA     13,S   ; fccstk d=0 b=13
                TAY
                LDA     _fcc_long_hi
                STA     15,S   ; fccstk d=0 b=15
                LDA     _fcc_q2
                STA     17,S   ; fccstk d=0 b=17
                LDA     _fcc_q3
                STA     19,S   ; fccstk d=0 b=19
                TYA
                LDA     #52
                SEC
                SBC     11,S   ; fccstk d=0 b=11
                STA     21,S   ; fccstk d=0 b=21
                CMP     #0
                BMI     _softdouble_L121
                LDA     19,S   ; fccstk d=0 b=19
                STA     _fcc_q3
                LDA     17,S   ; fccstk d=0 b=17
                STA     _fcc_q2
                LDA     15,S   ; fccstk d=0 b=15
                STA     _fcc_long_hi
                LDA     13,S   ; fccstk d=0 b=13
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     29,S   ; fccstk d=8 b=21
                STA     _fcc_long_b_lo
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_shru
                STA     13,S   ; fccstk d=0 b=13
                TAY
                LDA     _fcc_long_hi
                STA     15,S   ; fccstk d=0 b=15
                LDA     _fcc_q2
                STA     17,S   ; fccstk d=0 b=17
                LDA     _fcc_q3
                STA     19,S   ; fccstk d=0 b=19
                TYA
                BRA     _softdouble_L122
_softdouble_L121
                LDA     19,S   ; fccstk d=0 b=19
                STA     _fcc_q3
                LDA     17,S   ; fccstk d=0 b=17
                STA     _fcc_q2
                LDA     15,S   ; fccstk d=0 b=15
                STA     _fcc_long_hi
                LDA     13,S   ; fccstk d=0 b=13
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     29,S   ; fccstk d=8 b=21
                EOR     #$FFFF
                INC
                STA     _fcc_long_b_lo
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_shl
                STA     13,S   ; fccstk d=0 b=13
                TAY
                LDA     _fcc_long_hi
                STA     15,S   ; fccstk d=0 b=15
                LDA     _fcc_q2
                STA     17,S   ; fccstk d=0 b=17
                LDA     _fcc_q3
                STA     19,S   ; fccstk d=0 b=19
                TYA
_softdouble_L122
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_q3
                LDA     5,S   ; fccstk d=0 b=5
                STA     _fcc_q2
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_long_hi
                LDA     1,S   ; fccstk d=0 b=1
                ORA     _fcc_long_hi
                ORA     _fcc_q2
                ORA     _fcc_q3
                BEQ     _softdouble_L123
                LDA     19,S   ; fccstk d=0 b=19
                STA     _fcc_q3
                LDA     17,S   ; fccstk d=0 b=17
                STA     _fcc_q2
                LDA     15,S   ; fccstk d=0 b=15
                STA     _fcc_long_hi
                LDA     13,S   ; fccstk d=0 b=13
                JSR     _fcc_long_neg
                BRA     _softdouble_L124
_softdouble_L123
                LDA     19,S   ; fccstk d=0 b=19
                STA     _fcc_q3
                LDA     17,S   ; fccstk d=0 b=17
                STA     _fcc_q2
                LDA     15,S   ; fccstk d=0 b=15
                STA     _fcc_long_hi
                LDA     13,S   ; fccstk d=0 b=13
_softdouble_L124
                TAY
                TSC
                CLC
                ADC     #__fixdfsi_FRAMESIZE
                TCS
                TYA
                RTL
__fixdfsi_FRAMESIZE   EQU     22
__fixdfsi_STKGUARD    EQU     0
                FGX2_EXPORT __fixunsdfsi
__fixunsdfsi            ENT
                TSC
                SEC
                SBC     #__fixunsdfsi_FRAMESIZE
__fixunsdfsi_stkok        TCS
                LDA     10+__fixunsdfsi_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                STA     _fcc_q3
                LDA     8+__fixunsdfsi_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_q2
                LDA     6+__fixunsdfsi_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_long_hi
                LDA     4+__fixunsdfsi_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #32768
                STA     _fcc_q3
                STZ     _fcc_q2
                STZ     _fcc_long_hi
                STZ     _fcc_long_b_lo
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
                FGX2_FARCALL _fcc_ll_and
                ORA     _fcc_long_hi
                ORA     _fcc_q2
                ORA     _fcc_q3
                BEQ     _softdouble_L125
                LDA     #0
                JSR     _fcc_long_from_int
                TAY
                TSC
                CLC
                ADC     #__fixunsdfsi_FRAMESIZE
                TCS
                TYA
                RTL
_softdouble_L125
                LDA     10+__fixunsdfsi_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                STA     _fcc_q3
                LDA     8+__fixunsdfsi_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_q2
                LDA     6+__fixunsdfsi_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_long_hi
                LDA     4+__fixunsdfsi_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #52
                STA     _fcc_long_b_lo
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_shru
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #2047
                JSR     _fcc_long_from_int
                LDX     #0
                BIT     _fcc_long_hi
                BPL     *+5
                LDX     #$FFFF
                STX     _fcc_q2
                STX     _fcc_q3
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
                FGX2_FARCALL _fcc_ll_and
                STA     1,S   ; fccstk d=0 b=1
                CMP     #0
                BNE     _softdouble_L126
                LDA     #0
                JSR     _fcc_long_from_int
                TAY
                TSC
                CLC
                ADC     #__fixunsdfsi_FRAMESIZE
                TCS
                TYA
                RTL
_softdouble_L126
                LDA     1,S   ; fccstk d=0 b=1
                CMP     #2047
                BNE     _softdouble_L127
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFF
                TAY
                TSC
                CLC
                ADC     #__fixunsdfsi_FRAMESIZE
                TCS
                TYA
                RTL
_softdouble_L127
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                SEC
                SBC     #1023
                STA     3,S   ; fccstk d=0 b=3
                CMP     #0
                BPL     _softdouble_L128
                LDA     #0
                JSR     _fcc_long_from_int
                TAY
                TSC
                CLC
                ADC     #__fixunsdfsi_FRAMESIZE
                TCS
                TYA
                RTL
_softdouble_L128
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_tmp_b
                LDA     #31
                SEC
                SBC     _fcc_tmp_b
                BVC     _softdouble_L130
                EOR     #$8000
_softdouble_L130
                BPL     _softdouble_L129
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFF
                TAY
                TSC
                CLC
                ADC     #__fixunsdfsi_FRAMESIZE
                TCS
                TYA
                RTL
_softdouble_L129
                LDA     10+__fixunsdfsi_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                STA     _fcc_q3
                LDA     8+__fixunsdfsi_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_q2
                LDA     6+__fixunsdfsi_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_long_hi
                LDA     4+__fixunsdfsi_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #15
                STA     _fcc_q3
                LDA     #65535
                STA     _fcc_q2
                LDA     #65535
                STA     _fcc_long_hi
                LDA     #65535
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
                FGX2_FARCALL _fcc_ll_and
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #16
                STA     _fcc_q3
                STZ     _fcc_q2
                STZ     _fcc_long_hi
                STZ     _fcc_long_b_lo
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
                FGX2_FARCALL _fcc_ll_or
                STA     5,S   ; fccstk d=0 b=5
                TAY
                LDA     _fcc_long_hi
                STA     7,S   ; fccstk d=0 b=7
                LDA     _fcc_q2
                STA     9,S   ; fccstk d=0 b=9
                LDA     _fcc_q3
                STA     11,S   ; fccstk d=0 b=11
                TYA
                LDA     3,S   ; fccstk d=0 b=3
                SEC
                SBC     #52
                BVC     _softdouble_L132
                EOR     #$8000
_softdouble_L132
                BMI     _softdouble_L131
                LDA     11,S   ; fccstk d=0 b=11
                STA     _fcc_q3
                LDA     9,S   ; fccstk d=0 b=9
                STA     _fcc_q2
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_long_hi
                LDA     5,S   ; fccstk d=0 b=5
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     11,S   ; fccstk d=8 b=3
                SEC
                SBC     #52
                STA     _fcc_long_b_lo
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_shl
                STA     5,S   ; fccstk d=0 b=5
                TAY
                LDA     _fcc_long_hi
                STA     7,S   ; fccstk d=0 b=7
                LDA     _fcc_q2
                STA     9,S   ; fccstk d=0 b=9
                LDA     _fcc_q3
                STA     11,S   ; fccstk d=0 b=11
                TYA
                BRA     _softdouble_L133
_softdouble_L131
                LDA     11,S   ; fccstk d=0 b=11
                STA     _fcc_q3
                LDA     9,S   ; fccstk d=0 b=9
                STA     _fcc_q2
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_long_hi
                LDA     5,S   ; fccstk d=0 b=5
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #52
                SEC
                SBC     11,S   ; fccstk d=8 b=3
                STA     _fcc_long_b_lo
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_shru
                STA     5,S   ; fccstk d=0 b=5
                TAY
                LDA     _fcc_long_hi
                STA     7,S   ; fccstk d=0 b=7
                LDA     _fcc_q2
                STA     9,S   ; fccstk d=0 b=9
                LDA     _fcc_q3
                STA     11,S   ; fccstk d=0 b=11
                TYA
_softdouble_L133
                LDA     11,S   ; fccstk d=0 b=11
                STA     _fcc_q3
                LDA     9,S   ; fccstk d=0 b=9
                STA     _fcc_q2
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_long_hi
                LDA     5,S   ; fccstk d=0 b=5
                TAY
                TSC
                CLC
                ADC     #__fixunsdfsi_FRAMESIZE
                TCS
                TYA
                RTL
__fixunsdfsi_FRAMESIZE   EQU     12
__fixunsdfsi_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img18
                TSC
                SEC
                SBC     #main_FRAMESIZE-6
main_stkok        TCS
                LDA     #0
                STA     _fcc_img18
_softdouble_L134
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img18
                TAX
                CMP     #48
                BCC     *+5
                BRL     _softdouble_L136
                LDA     _fcc_img18
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     #_softdouble_vec
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0+2
                STA     _fcc_img17
                LDA     _fcc_fpr0
                STA     _fcc_img16
                LDY     #14
                LDA     [_fcc_img16],Y
                STA     _fcc_q3
                LDY     #12
                LDA     [_fcc_img16],Y
                STA     _fcc_q2
                LDY     #10
                LDA     [_fcc_img16],Y
                STA     _fcc_long_hi
                LDY     #8
                LDA     [_fcc_img16],Y
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDY     #6
                LDA     [_fcc_img16],Y
                STA     _fcc_q3
                LDY     #4
                LDA     [_fcc_img16],Y
                STA     _fcc_q2
                LDY     #2
                LDA     [_fcc_img16],Y
                STA     _fcc_long_hi
                LDY     #0
                LDA     [_fcc_img16],Y
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL __adddf3
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img17
                STA     _fcc_fpr0+2
                LDA     _fcc_img16
                STA     _fcc_fpr0
                LDY     #22
                LDA     [_fcc_fpr0],Y
                STA     _fcc_q3
                LDY     #20
                LDA     [_fcc_fpr0],Y
                STA     _fcc_q2
                LDY     #18
                LDA     [_fcc_fpr0],Y
                STA     _fcc_long_hi
                LDY     #16
                LDA     [_fcc_fpr0],Y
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
                FGX2_FARCALL _fcc_ll_cmpu
                BNE     *+7
                LDA     #0
                BRA     *+5
                LDA     #1
                BEQ     *+5
                BRL     _softdouble_L138
                LDA     _fcc_img17
                STA     _fcc_fpr0+2
                LDA     _fcc_img16
                STA     _fcc_fpr0
                LDY     #14
                LDA     [_fcc_fpr0],Y
                STA     _fcc_q3
                LDY     #12
                LDA     [_fcc_fpr0],Y
                STA     _fcc_q2
                LDY     #10
                LDA     [_fcc_fpr0],Y
                STA     _fcc_long_hi
                LDY     #8
                LDA     [_fcc_fpr0],Y
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDY     #6
                LDA     [_fcc_img16],Y
                STA     _fcc_q3
                LDY     #4
                LDA     [_fcc_img16],Y
                STA     _fcc_q2
                LDY     #2
                LDA     [_fcc_img16],Y
                STA     _fcc_long_hi
                LDY     #0
                LDA     [_fcc_img16],Y
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL __subdf3
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img17
                STA     _fcc_fpr0+2
                LDA     _fcc_img16
                STA     _fcc_fpr0
                LDY     #30
                LDA     [_fcc_fpr0],Y
                STA     _fcc_q3
                LDY     #28
                LDA     [_fcc_fpr0],Y
                STA     _fcc_q2
                LDY     #26
                LDA     [_fcc_fpr0],Y
                STA     _fcc_long_hi
                LDY     #24
                LDA     [_fcc_fpr0],Y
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
                FGX2_FARCALL _fcc_ll_cmpu
                BNE     *+7
                LDA     #0
                BRA     *+5
                LDA     #1
                BEQ     *+5
                BRL     _softdouble_L138
                LDA     _fcc_img17
                STA     _fcc_fpr0+2
                LDA     _fcc_img16
                STA     _fcc_fpr0
                LDY     #14
                LDA     [_fcc_fpr0],Y
                STA     _fcc_q3
                LDY     #12
                LDA     [_fcc_fpr0],Y
                STA     _fcc_q2
                LDY     #10
                LDA     [_fcc_fpr0],Y
                STA     _fcc_long_hi
                LDY     #8
                LDA     [_fcc_fpr0],Y
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDY     #6
                LDA     [_fcc_img16],Y
                STA     _fcc_q3
                LDY     #4
                LDA     [_fcc_img16],Y
                STA     _fcc_q2
                LDY     #2
                LDA     [_fcc_img16],Y
                STA     _fcc_long_hi
                LDY     #0
                LDA     [_fcc_img16],Y
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL __muldf3
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img17
                STA     _fcc_fpr0+2
                LDA     _fcc_img16
                STA     _fcc_fpr0
                LDY     #38
                LDA     [_fcc_fpr0],Y
                STA     _fcc_q3
                LDY     #36
                LDA     [_fcc_fpr0],Y
                STA     _fcc_q2
                LDY     #34
                LDA     [_fcc_fpr0],Y
                STA     _fcc_long_hi
                LDY     #32
                LDA     [_fcc_fpr0],Y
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
                FGX2_FARCALL _fcc_ll_cmpu
                BNE     *+7
                LDA     #0
                BRA     *+5
                LDA     #1
                BEQ     *+5
                BRL     _softdouble_L138
                LDA     _fcc_img17
                STA     _fcc_fpr0+2
                LDA     _fcc_img16
                STA     _fcc_fpr0
                LDY     #14
                LDA     [_fcc_fpr0],Y
                STA     _fcc_q3
                LDY     #12
                LDA     [_fcc_fpr0],Y
                STA     _fcc_q2
                LDY     #10
                LDA     [_fcc_fpr0],Y
                STA     _fcc_long_hi
                LDY     #8
                LDA     [_fcc_fpr0],Y
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDY     #6
                LDA     [_fcc_img16],Y
                STA     _fcc_q3
                LDY     #4
                LDA     [_fcc_img16],Y
                STA     _fcc_q2
                LDY     #2
                LDA     [_fcc_img16],Y
                STA     _fcc_long_hi
                LDY     #0
                LDA     [_fcc_img16],Y
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL __divdf3
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img17
                STA     _fcc_fpr0+2
                LDA     _fcc_img16
                STA     _fcc_fpr0
                LDY     #46
                LDA     [_fcc_fpr0],Y
                STA     _fcc_q3
                LDY     #44
                LDA     [_fcc_fpr0],Y
                STA     _fcc_q2
                LDY     #42
                LDA     [_fcc_fpr0],Y
                STA     _fcc_long_hi
                LDY     #40
                LDA     [_fcc_fpr0],Y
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
                FGX2_FARCALL _fcc_ll_cmpu
                BNE     *+7
                LDA     #0
                BRA     *+5
                LDA     #1
                BEQ     _softdouble_L137
_softdouble_L138
                LDA     _fcc_img18
                TAX
                INC
                SEC
                SBC     #42
                BVC     _softdouble_L141
                EOR     #$8000
_softdouble_L141
                BMI     _softdouble_L139
                LDA     _fcc_img18
                INC
                INC
                BRA     _softdouble_L140
_softdouble_L139
                LDA     _fcc_img18
                INC
_softdouble_L140
                TAY
                BRL     main_bandx
_softdouble_L137
                LDY     #14
                LDA     [_fcc_img16],Y
                STA     _fcc_q3
                LDY     #12
                LDA     [_fcc_img16],Y
                STA     _fcc_q2
                LDY     #10
                LDA     [_fcc_img16],Y
                STA     _fcc_long_hi
                LDY     #8
                LDA     [_fcc_img16],Y
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDY     #6
                LDA     [_fcc_img16],Y
                STA     _fcc_q3
                LDY     #4
                LDA     [_fcc_img16],Y
                STA     _fcc_q2
                LDY     #2
                LDA     [_fcc_img16],Y
                STA     _fcc_long_hi
                LDY     #0
                LDA     [_fcc_img16],Y
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL __cmpdf2
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                PHA
                LDA     _fcc_img17
                STA     _fcc_fpr0+2
                LDA     _fcc_img16
                STA     _fcc_fpr0
                LDY     #48
                LDA     [_fcc_fpr0],Y
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BEQ     _softdouble_L142
                LDA     _fcc_img18
                CLC
                ADC     #101
                TAY
                BRL     main_bandx
_softdouble_L142
_softdouble_L135
                INC     _fcc_img18
                BRL     _softdouble_L134
_softdouble_L136
                LDA     #0
                STA     _fcc_img18
_softdouble_L143
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img18
                TAX
                CMP     #9
                BCC     *+5
                BRL     _softdouble_L145
                LDA     _fcc_img18
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     #_softdouble_cvt
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_long_hi
                LDA     [_fcc_fpr0]
                PEI     _fcc_long_hi
                PHA
                FGX2_FARCALL __floatsidf
                PLY
                PLY
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img18
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     #_softdouble_cvt
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDY     #10
                LDA     [_fcc_fpr0],Y
                STA     _fcc_q3
                LDY     #8
                LDA     [_fcc_fpr0],Y
                STA     _fcc_q2
                LDY     #6
                LDA     [_fcc_fpr0],Y
                STA     _fcc_long_hi
                LDY     #4
                LDA     [_fcc_fpr0],Y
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
                FGX2_FARCALL _fcc_ll_cmpu
                BNE     *+7
                LDA     #0
                BRA     *+5
                LDA     #1
                BEQ     *+5
                BRL     _softdouble_L147
                LDA     _fcc_img18
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     #_softdouble_cvt
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDY     #10
                LDA     [_fcc_fpr0],Y
                STA     _fcc_q3
                LDY     #8
                LDA     [_fcc_fpr0],Y
                STA     _fcc_q2
                LDY     #6
                LDA     [_fcc_fpr0],Y
                STA     _fcc_long_hi
                LDY     #4
                LDA     [_fcc_fpr0],Y
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL __fixdfsi
                PLY
                PLY
                PLY
                PLY
                PEI     _fcc_long_hi
                PHA
                LDA     _fcc_img18
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     #_softdouble_cvt
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDY     #14
                LDA     [_fcc_fpr0],Y
                STA     _fcc_long_hi
                LDY     #12
                LDA     [_fcc_fpr0],Y
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                CMP     _fcc_long_b_lo
                BNE     _softdouble_L148
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _softdouble_L146
_softdouble_L148
_softdouble_L147
                LDA     _fcc_img18
                CLC
                ADC     #201
                TAY
                BRL     main_bandx
_softdouble_L146
_softdouble_L144
                INC     _fcc_img18
                BRL     _softdouble_L143
_softdouble_L145
                LDA     #0
                STA     _fcc_img18
_softdouble_L149
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img18
                TAX
                CMP     #5
                BCC     *+5
                BRL     _softdouble_L151
                LDA     _fcc_img18
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     #_softdouble_flt
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_long_hi
                LDA     [_fcc_fpr0]
                PEI     _fcc_long_hi
                PHA
                FGX2_FARCALL __extendsfdf2
                PLY
                PLY
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img18
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     #_softdouble_flt
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDY     #10
                LDA     [_fcc_fpr0],Y
                STA     _fcc_q3
                LDY     #8
                LDA     [_fcc_fpr0],Y
                STA     _fcc_q2
                LDY     #6
                LDA     [_fcc_fpr0],Y
                STA     _fcc_long_hi
                LDY     #4
                LDA     [_fcc_fpr0],Y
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
                FGX2_FARCALL _fcc_ll_cmpu
                BNE     *+7
                LDA     #0
                BRA     *+5
                LDA     #1
                BEQ     *+5
                BRL     _softdouble_L153
                LDA     _fcc_img18
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     #_softdouble_flt
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDY     #10
                LDA     [_fcc_fpr0],Y
                STA     _fcc_q3
                LDY     #8
                LDA     [_fcc_fpr0],Y
                STA     _fcc_q2
                LDY     #6
                LDA     [_fcc_fpr0],Y
                STA     _fcc_long_hi
                LDY     #4
                LDA     [_fcc_fpr0],Y
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL __truncdfsf2
                PLY
                PLY
                PLY
                PLY
                PEI     _fcc_long_hi
                PHA
                LDA     _fcc_img18
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     #_softdouble_flt
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDY     #14
                LDA     [_fcc_fpr0],Y
                STA     _fcc_long_hi
                LDY     #12
                LDA     [_fcc_fpr0],Y
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                CMP     _fcc_long_b_lo
                BNE     _softdouble_L154
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _softdouble_L152
_softdouble_L154
_softdouble_L153
                LDA     _fcc_img18
                CLC
                ADC     #211
                TAY
                BRA     main_bandx
_softdouble_L152
_softdouble_L150
                INC     _fcc_img18
                BRL     _softdouble_L149
_softdouble_L151
                LDA     #42
                TAY
main_bandx
                TSC
                CLC
                ADC     #main_FRAMESIZE-6
                TCS
                PLA
                STA     _fcc_img18
                PLA
                STA     _fcc_img17
                PLA
                STA     _fcc_img16
                TYA
                RTL
main_FRAMESIZE   EQU     12
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 235
