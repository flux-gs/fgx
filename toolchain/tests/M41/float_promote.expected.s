                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from float_promote.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT _float_promote_vsum
_float_promote_vsum            ENT
                PEI     _fcc_img16
                PEI     _fcc_img17
                TSC
                SEC
                SBC     #_float_promote_vsum_FRAMESIZE-4
_float_promote_vsum_stkok        TCS
                LDA     #0
                JSR     _fcc_long_from_int
                FGX2_FARCALL _fcc_dfroml
                STA     5,S   ; fccstk d=0 b=5
                TAY
                LDA     _fcc_long_hi
                STA     7,S   ; fccstk d=0 b=7
                LDA     _fcc_q2
                STA     9,S   ; fccstk d=0 b=9
                LDA     _fcc_q3
                STA     11,S   ; fccstk d=0 b=11
                TYA
                STZ     _fcc_ptr+2
                TSC
                CLC
                ADC     #4+_float_promote_vsum_FRAMESIZE
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #2
                TAX
                INC
                AND     #65534
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img17
                LDA     _fcc_fpr0
                STA     _fcc_img16
_float_promote_L0
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     4+_float_promote_vsum_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_tmp_b
                DEC
                STA     4+_float_promote_vsum_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                LDA     _fcc_tmp_b
                STA     _fcc_tmp_b
                LDA     #0
                SEC
                SBC     _fcc_tmp_b
                BVC     _float_promote_L2
                EOR     #$8000
_float_promote_L2
                BMI     *+5
                BRL     _float_promote_L1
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
                LDA     _fcc_img17
                STA     _fcc_fpr0+2
                LDA     _fcc_img16
                STA     _fcc_fpr0
                LDA     #8
                INC
                AND     #65534
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img17
                LDA     _fcc_fpr0
                STA     _fcc_img16
                LDA     #8
                INC
                AND     #65534
                STA     _fcc_tmp_b
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_tmp_b
                STA     _fcc_fpr0
                LDY     #6
                LDA     [_fcc_fpr0],Y
                STA     _fcc_q3
                LDY     #4
                LDA     [_fcc_fpr0],Y
                STA     _fcc_q2
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_long_hi
                LDY     #0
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
                FGX2_FARCALL _fcc_dadd
                STA     5,S   ; fccstk d=0 b=5
                TAY
                LDA     _fcc_long_hi
                STA     7,S   ; fccstk d=0 b=7
                LDA     _fcc_q2
                STA     9,S   ; fccstk d=0 b=9
                LDA     _fcc_q3
                STA     11,S   ; fccstk d=0 b=11
                TYA
                BRL     _float_promote_L0
_float_promote_L1
                STZ     _fcc_fpr0
                STZ     _fcc_fpr0+2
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
                ADC     #_float_promote_vsum_FRAMESIZE-4
                TCS
                PLA
                STA     _fcc_img17
                PLA
                STA     _fcc_img16
                TYA
                RTL
_float_promote_vsum_FRAMESIZE   EQU     16
_float_promote_vsum_STKGUARD    EQU     0
                FGX2_EXPORT _float_promote_twice
_float_promote_twice            ENT
                PHA
                PHA
_float_promote_twice_stkok
                LDA     10+_float_promote_twice_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                STA     _fcc_q3
                LDA     8+_float_promote_twice_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_q2
                LDA     6+_float_promote_twice_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_long_hi
                LDA     4+_float_promote_twice_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                FGX2_FARCALL _fcc_dtof
                STA     4+_float_promote_twice_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                TAY
                LDA     _fcc_long_hi
                STA     6+_float_promote_twice_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                TYA
                STZ     _fcc_ptr+2
                TSC
                CLC
                ADC     #4+_float_promote_twice_FRAMESIZE
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0+2
                STA     3,S   ; fccstk d=0 b=3
                LDA     _fcc_fpr0
                STA     1,S   ; fccstk d=0 b=1
                STA     _fcc_ptr
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_ptr+2
                LDY     #2
                LDA     [_fcc_ptr],Y
                STA     _fcc_long_hi
                LDA     [_fcc_ptr]
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #2
                JSR     _fcc_itof
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_fmul
                PLX
                PLX
                RTL
_float_promote_twice_FRAMESIZE   EQU     4
_float_promote_twice_STKGUARD    EQU     0
                FGX2_EXPORT _float_promote_mix
_float_promote_mix            ENT
_float_promote_mix_stkok
                LDA     12+_float_promote_mix_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                STA     _fcc_q3
                LDA     10+_float_promote_mix_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                STA     _fcc_q2
                LDA     8+_float_promote_mix_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_long_hi
                LDA     6+_float_promote_mix_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FGX2_FARCALL _fcc_dtof
                STA     6+_float_promote_mix_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                TAY
                LDA     _fcc_long_hi
                STA     8+_float_promote_mix_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                TYA
                LDA     4+_float_promote_mix_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                PHA
                LDA     10+_float_promote_mix_FRAMESIZE,S   ; fccstk d=2 b=8 fs
                STA     _fcc_long_hi
                LDA     8+_float_promote_mix_FRAMESIZE,S   ; fccstk d=2 b=6 fs
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #4
                JSR     _fcc_itof
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_fmul
                JSR     _fcc_ftol
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                JSR     _fcc_long_from_int
                PEI     _fcc_long_hi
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
                JSR     _fcc_long_add
                PEI     _fcc_long_hi
                PHA
                LDA     20+_float_promote_mix_FRAMESIZE,S   ; fccstk d=4 b=16 fs
                STA     _fcc_long_hi
                LDA     18+_float_promote_mix_FRAMESIZE,S   ; fccstk d=4 b=14 fs
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                RTL
_float_promote_mix_FRAMESIZE   EQU     0
_float_promote_mix_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #main_FRAMESIZE
                BCC     main_stkovf
                CMP     _fcc_stkfloor
                BCS     main_stkok
main_stkovf       JMP     _fcc_stkoflow
main_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #$3FC0
                STA     _fcc_long_hi
                LDA     #$0000
                STA     1,S   ; fccstk d=0 b=1
                TAY
                LDA     _fcc_long_hi
                STA     3,S   ; fccstk d=0 b=3
                TYA
                LDA     #$4010
                STA     _fcc_long_hi
                LDA     #$0000
                STA     5,S   ; fccstk d=0 b=5
                TAY
                LDA     _fcc_long_hi
                STA     7,S   ; fccstk d=0 b=7
                TYA
                LDA     #$3F40
                STA     _fcc_long_hi
                LDA     #$0000
                JSR     _fcc_fneg
                STA     9,S   ; fccstk d=0 b=9
                TAY
                LDA     _fcc_long_hi
                STA     11,S   ; fccstk d=0 b=11
                TYA
                LDA     _float_promote_FA3+2
                STA     19,S   ; fccstk d=0 b=19
                LDA     _float_promote_FA3
                STA     17,S   ; fccstk d=0 b=17
                LDA     11,S   ; fccstk d=0 b=11
                STA     _fcc_long_hi
                LDA     9,S   ; fccstk d=0 b=9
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
                LDA     15,S   ; fccstk d=8 b=7
                STA     _fcc_long_hi
                LDA     13,S   ; fccstk d=8 b=5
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
                LDA     19,S   ; fccstk d=16 b=3
                STA     _fcc_long_hi
                LDA     17,S   ; fccstk d=16 b=1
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
                LDA     #3
                PHA
                FGX2_FARCALL _float_promote_vsum
                TAY
                TSC
                CLC
                ADC     #26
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
                LDA     #16392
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
                FGX2_FARCALL _fcc_dcmp
                BNE     *+7
                LDA     #0
                BRA     *+5
                LDA     #1
                CMP     #0
                BEQ     _float_promote_L4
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
_float_promote_L4
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_long_hi
                LDA     1,S   ; fccstk d=0 b=1
                PEI     _fcc_long_hi
                PHA
                LDA     7,S   ; fccstk d=4 b=3
                STA     _fcc_long_hi
                LDA     5,S   ; fccstk d=4 b=1
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_fadd
                PEI     _fcc_long_hi
                PHA
                LDA     7,S   ; fccstk d=4 b=3
                STA     _fcc_long_hi
                LDA     5,S   ; fccstk d=4 b=1
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_fadd
                PEI     _fcc_long_hi
                PHA
                LDA     7,S   ; fccstk d=4 b=3
                STA     _fcc_long_hi
                LDA     5,S   ; fccstk d=4 b=1
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_fadd
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #2
                JSR     _fcc_itof
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_fadd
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
                FGX2_FARCALL half
                PLY
                PLY
                PLY
                PLY
                FGX2_FARCALL _fcc_dtof
                STA     13,S   ; fccstk d=0 b=13
                TAY
                LDA     _fcc_long_hi
                STA     15,S   ; fccstk d=0 b=15
                TYA
                LDA     15,S   ; fccstk d=0 b=15
                STA     _fcc_long_hi
                LDA     13,S   ; fccstk d=0 b=13
                PEI     _fcc_long_hi
                PHA
                LDA     #$4080
                STA     _fcc_long_hi
                STZ     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_fne
                CMP     #0
                BEQ     _float_promote_L5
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
_float_promote_L5
                LDA     #$3FA0
                STA     _fcc_long_hi
                LDA     #$0000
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
                FGX2_FARCALL _float_promote_twice
                PLY
                PLY
                PLY
                PLY
                PEI     _fcc_long_hi
                PHA
                LDA     #$4020
                STA     _fcc_long_hi
                STZ     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_fne
                CMP     #0
                BEQ     _float_promote_L6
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
_float_promote_L6
                LDA     #3
                JSR     _fcc_long_from_int
                FGX2_FARCALL _fcc_dfroml
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL _float_promote_twice
                PLY
                PLY
                PLY
                PLY
                PEI     _fcc_long_hi
                PHA
                LDA     #$40C0
                STA     _fcc_long_hi
                STZ     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_fne
                CMP     #0
                BEQ     _float_promote_L7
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
_float_promote_L7
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$86A0
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #$3F00
                STA     _fcc_long_hi
                LDA     #$0000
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
                LDA     #1
                PHA
                FGX2_FARCALL _float_promote_mix
                TAY
                TSC
                CLC
                ADC     #14
                TCS
                TYA
                LDX     #34467
                STX     _fcc_long_b_lo
                LDX     #1
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _float_promote_L9
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _float_promote_L8
_float_promote_L9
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
_float_promote_L8
                LDA     #$4000
                STA     _fcc_long_hi
                LDA     #$0000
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
                LDA     27,S   ; fccstk d=8 b=19
                STA     _fcc_fpr0+2
                LDA     25,S   ; fccstk d=8 b=17
                STA     _fcc_fpr0
                PHK
                PEA     _float_promote_L11-1
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                PHA
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                DEC
                PHA
                RTL
_float_promote_L11
                PLY
                PLY
                PLY
                PLY
                PEI     _fcc_long_hi
                PHA
                LDA     #$4080
                STA     _fcc_long_hi
                STZ     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_fne
                CMP     #0
                BEQ     _float_promote_L10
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
_float_promote_L10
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
main_FRAMESIZE   EQU     20
main_STKGUARD    EQU     1
                FGX2_EXPORT half
half            ENT
half_stkok
                LDA     10+half_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                STA     _fcc_q3
                LDA     8+half_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_q2
                LDA     6+half_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_long_hi
                LDA     4+half_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                FGX2_FARCALL _fcc_dtof
                STA     4+half_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                TAY
                LDA     _fcc_long_hi
                STA     6+half_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                TYA
                LDA     6+half_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_long_hi
                LDA     4+half_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #2
                JSR     _fcc_itof
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_fdiv
                FGX2_FARCALL _fcc_dfromf
                RTL
half_FRAMESIZE   EQU     0
half_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 27
]__lc_fltused   =       1
