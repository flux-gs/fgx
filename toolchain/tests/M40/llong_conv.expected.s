                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from llong_conv.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT _llong_conv_put
_llong_conv_put            ENT
                PHA
                PHA
_llong_conv_put_stkok
                LDA     6+_llong_conv_put_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_fpr0+2
                LDA     4+_llong_conv_put_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img1
                LDA     _fcc_fpr0
                STA     _fcc_img0
                LDA     _fcc_img1
                STA     _fcc_ptr+2
                LDA     _fcc_img0
                PHA
                LDA     #0
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                TAY
                LDA     _fcc_ptr+2
                PHA
                TYA
                PHA
                LDA     18+_llong_conv_put_FRAMESIZE,S   ; fccstk d=4 b=14 fs
                STA     _fcc_long_hi
                LDA     16+_llong_conv_put_FRAMESIZE,S   ; fccstk d=4 b=12 fs
                STA     _fcc_tmp_b
                LDA     1,S
                STA     _fcc_ptr
                LDA     3,S
                STA     _fcc_ptr+2
                LDA     _fcc_tmp_b
                STA     [_fcc_ptr]
                LDA     _fcc_long_hi
                LDY     #2
                STA     [_fcc_ptr],Y
                PLA
                PLA
                LDA     _fcc_img1
                STA     _fcc_ptr+2
                LDA     _fcc_img0
                PHA
                LDA     #4
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                TAY
                LDA     _fcc_ptr+2
                PHA
                TYA
                PHA
                LDA     14+_llong_conv_put_FRAMESIZE,S   ; fccstk d=4 b=10 fs
                STA     _fcc_long_hi
                LDA     12+_llong_conv_put_FRAMESIZE,S   ; fccstk d=4 b=8 fs
                STA     _fcc_tmp_b
                LDA     1,S
                STA     _fcc_ptr
                LDA     3,S
                STA     _fcc_ptr+2
                LDA     _fcc_tmp_b
                STA     [_fcc_ptr]
                LDA     _fcc_long_hi
                LDY     #2
                STA     [_fcc_ptr],Y
                PLA
                PLA
                PLX
                PLX
                RTL
_llong_conv_put_FRAMESIZE   EQU     4
_llong_conv_put_STKGUARD    EQU     0
                FGX2_EXPORT _llong_conv_is
_llong_conv_is            ENT
                PHA
                PHA
_llong_conv_is_stkok
                STZ     _fcc_ptr+2
                TSC
                CLC
                ADC     #4+_llong_conv_is_FRAMESIZE
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0+2
                STA     _fcc_img1
                LDA     _fcc_fpr0
                STA     _fcc_img0
                LDA     _fcc_img1
                STA     _fcc_ptr+2
                LDA     _fcc_img0
                PHA
                LDA     #0
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                STA     _fcc_long_b_lo
                LDA     _fcc_ptr
                INC
                INC
                STA     _fcc_ptr
                LDA     [_fcc_ptr]
                STA     _fcc_long_hi
                LDA     _fcc_long_b_lo
                PEI     _fcc_long_hi
                PHA
                LDA     22+_llong_conv_is_FRAMESIZE,S   ; fccstk d=4 b=18 fs
                STA     _fcc_long_hi
                LDA     20+_llong_conv_is_FRAMESIZE,S   ; fccstk d=4 b=16 fs
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                CMP     _fcc_long_b_lo
                BNE     _llong_conv_L0
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _llong_conv_L0
                LDA     _fcc_img1
                STA     _fcc_ptr+2
                LDA     _fcc_img0
                PHA
                LDA     #4
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                STA     _fcc_long_b_lo
                LDA     _fcc_ptr
                INC
                INC
                STA     _fcc_ptr
                LDA     [_fcc_ptr]
                STA     _fcc_long_hi
                LDA     _fcc_long_b_lo
                PEI     _fcc_long_hi
                PHA
                LDA     18+_llong_conv_is_FRAMESIZE,S   ; fccstk d=4 b=14 fs
                STA     _fcc_long_hi
                LDA     16+_llong_conv_is_FRAMESIZE,S   ; fccstk d=4 b=12 fs
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                CMP     _fcc_long_b_lo
                BNE     _llong_conv_L0
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _llong_conv_L0
                LDA     #1
                BRA     _llong_conv_L1
_llong_conv_L0
                LDA     #0
_llong_conv_L1
                PLX
                PLX
                RTL
_llong_conv_is_FRAMESIZE   EQU     4
_llong_conv_is_STKGUARD    EQU     0
                FGX2_EXPORT _llong_conv_uis
_llong_conv_uis            ENT
                PHA
                PHA
_llong_conv_uis_stkok
                STZ     _fcc_ptr+2
                TSC
                CLC
                ADC     #4+_llong_conv_uis_FRAMESIZE
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0+2
                STA     _fcc_img1
                LDA     _fcc_fpr0
                STA     _fcc_img0
                LDA     _fcc_img1
                STA     _fcc_ptr+2
                LDA     _fcc_img0
                PHA
                LDA     #0
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                STA     _fcc_long_b_lo
                LDA     _fcc_ptr
                INC
                INC
                STA     _fcc_ptr
                LDA     [_fcc_ptr]
                STA     _fcc_long_hi
                LDA     _fcc_long_b_lo
                PEI     _fcc_long_hi
                PHA
                LDA     22+_llong_conv_uis_FRAMESIZE,S   ; fccstk d=4 b=18 fs
                STA     _fcc_long_hi
                LDA     20+_llong_conv_uis_FRAMESIZE,S   ; fccstk d=4 b=16 fs
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                CMP     _fcc_long_b_lo
                BNE     _llong_conv_L2
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _llong_conv_L2
                LDA     _fcc_img1
                STA     _fcc_ptr+2
                LDA     _fcc_img0
                PHA
                LDA     #4
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                STA     _fcc_long_b_lo
                LDA     _fcc_ptr
                INC
                INC
                STA     _fcc_ptr
                LDA     [_fcc_ptr]
                STA     _fcc_long_hi
                LDA     _fcc_long_b_lo
                PEI     _fcc_long_hi
                PHA
                LDA     18+_llong_conv_uis_FRAMESIZE,S   ; fccstk d=4 b=14 fs
                STA     _fcc_long_hi
                LDA     16+_llong_conv_uis_FRAMESIZE,S   ; fccstk d=4 b=12 fs
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                CMP     _fcc_long_b_lo
                BNE     _llong_conv_L2
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _llong_conv_L2
                LDA     #1
                BRA     _llong_conv_L3
_llong_conv_L2
                LDA     #0
_llong_conv_L3
                PLX
                PLX
                RTL
_llong_conv_uis_FRAMESIZE   EQU     4
_llong_conv_uis_STKGUARD    EQU     0
                FGX2_EXPORT takes_int
takes_int            ENT
takes_int_stkok
                LDA     4+takes_int_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                RTL
takes_int_FRAMESIZE   EQU     0
takes_int_STKGUARD    EQU     0
                FGX2_EXPORT takes_long
takes_long            ENT
takes_long_stkok
                LDA     6+takes_long_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_long_hi
                LDA     4+takes_long_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                RTL
takes_long_FRAMESIZE   EQU     0
takes_long_STKGUARD    EQU     0
                FGX2_EXPORT takes_ll
takes_ll            ENT
takes_ll_stkok
                LDA     10+takes_ll_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                STA     _fcc_q3
                LDA     8+takes_ll_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_q2
                LDA     6+takes_ll_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_long_hi
                LDA     4+takes_ll_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                RTL
takes_ll_FRAMESIZE   EQU     0
takes_ll_STKGUARD    EQU     0
                FGX2_EXPORT narrows
narrows            ENT
narrows_stkok
                LDA     10+narrows_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                STA     _fcc_q3
                LDA     8+narrows_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_q2
                LDA     6+narrows_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_long_hi
                LDA     4+narrows_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                RTL
narrows_FRAMESIZE   EQU     0
narrows_STKGUARD    EQU     0
                FGX2_EXPORT _llong_conv_sw
_llong_conv_sw            ENT
_llong_conv_sw_stkok
                LDA     10+_llong_conv_sw_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                STA     _fcc_q3
                LDA     8+_llong_conv_sw_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_q2
                LDA     6+_llong_conv_sw_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_long_hi
                LDA     4+_llong_conv_sw_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_long_b_lo
                LDA     _fcc_q3
                CMP     #65535
                BNE     _llong_conv_L9
                LDA     _fcc_q2
                CMP     #65535
                BNE     _llong_conv_L9
                LDA     _fcc_long_hi
                CMP     #65535
                BNE     _llong_conv_L9
                LDA     _fcc_long_b_lo
                CMP     #65535
                BEQ     _llong_conv_L5
_llong_conv_L9
                LDA     _fcc_q3
                BNE     _llong_conv_L10
                LDA     _fcc_q2
                BNE     _llong_conv_L10
                LDA     _fcc_long_hi
                BNE     _llong_conv_L10
                LDA     _fcc_long_b_lo
                CMP     #5
                BEQ     _llong_conv_L6
_llong_conv_L10
                LDA     _fcc_q3
                BNE     _llong_conv_L11
                LDA     _fcc_q2
                BNE     _llong_conv_L11
                LDA     _fcc_long_hi
                CMP     #65535
                BNE     _llong_conv_L11
                LDA     _fcc_long_b_lo
                CMP     #65535
                BEQ     _llong_conv_L7
_llong_conv_L11
                LDA     _fcc_q3
                BNE     _llong_conv_L12
                LDA     _fcc_q2
                BNE     _llong_conv_L12
                LDA     _fcc_long_hi
                CMP     #32767
                BNE     _llong_conv_L12
                LDA     _fcc_long_b_lo
                CMP     #65535
                BEQ     _llong_conv_L8
_llong_conv_L12
                BRA     _llong_conv_L4
_llong_conv_L5
                LDA     #1
                RTL
_llong_conv_L6
                LDA     #2
                RTL
_llong_conv_L7
                LDA     #3
                RTL
_llong_conv_L8
                LDA     #4
                RTL
_llong_conv_L4
                LDA     #9
                RTL
_llong_conv_sw_FRAMESIZE   EQU     0
_llong_conv_sw_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_img16
                TSC
                SEC
                SBC     #main_FRAMESIZE-2
main_stkok        TCS
                LDA     #1
                STA     3,S   ; fccstk d=0 b=3
                LDA     #0
                STA     5,S   ; fccstk d=0 b=5
                LDA     #$89AB
                STA     _fcc_long_hi
                LDA     #$CDEF
                PEI     _fcc_long_hi
                PHA
                LDA     #$0123
                STA     _fcc_long_hi
                LDA     #$4567
                PEI     _fcc_long_hi
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #a
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_conv_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     a+6
                STA     _fcc_q3
                LDA     a+4
                STA     _fcc_q2
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                STA     1,S   ; fccstk d=0 b=1
                CMP     #52719
                BEQ     _llong_conv_L13
                LDA     #1
                TAY
                BRL     main_bandx
_llong_conv_L13
                LDA     a+6
                STA     _fcc_q3
                LDA     a+4
                STA     _fcc_q2
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                STA     11,S   ; fccstk d=0 b=11
                TAY
                LDA     _fcc_long_hi
                STA     13,S   ; fccstk d=0 b=13
                TYA
                LDA     13,S   ; fccstk d=0 b=13
                STA     _fcc_long_hi
                LDA     11,S   ; fccstk d=0 b=11
                LDX     #52719
                STX     _fcc_long_b_lo
                LDX     #35243
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _llong_conv_L15
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _llong_conv_L14
_llong_conv_L15
                LDA     #2
                TAY
                BRL     main_bandx
_llong_conv_L14
                LDA     a+6
                STA     _fcc_q3
                LDA     a+4
                STA     _fcc_q2
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                STA     19,S   ; fccstk d=0 b=19
                AND     #$00FF
                CMP     #239
                BEQ     _llong_conv_L16
                LDA     #3
                TAY
                BRL     main_bandx
_llong_conv_L16
                LDA     a+6
                STA     _fcc_q3
                LDA     a+4
                STA     _fcc_q2
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                STA     9,S   ; fccstk d=0 b=9
                CMP     #52719
                BEQ     _llong_conv_L17
                LDA     #4
                TAY
                BRL     main_bandx
_llong_conv_L17
                LDA     #200
                STA     19,S   ; fccstk d=0 b=19
                AND     #$00FF
                LDX     #0
                STX     _fcc_long_hi
                STZ     _fcc_q2
                STZ     _fcc_q3
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                LDA     _fcc_q2
                STA     r+4
                LDA     _fcc_q3
                STA     r+6
                TYA
                STZ     _fcc_long_hi
                LDA     #$00C8
                PEI     _fcc_long_hi
                PHA
                STZ     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                LDA     r+6
                STA     _fcc_q3
                LDA     r+4
                STA     _fcc_q2
                LDA     r+2
                STA     _fcc_long_hi
                LDA     r
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL _llong_conv_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                CMP     #0
                BNE     _llong_conv_L18
                LDA     #5
                TAY
                BRL     main_bandx
_llong_conv_L18
                LDA     #$FFFB
                STA     1,S   ; fccstk d=0 b=1
                LDA     1,S   ; fccstk d=0 b=1
                JSR     _fcc_long_from_int
                LDX     #0
                BIT     _fcc_long_hi
                BPL     *+5
                LDX     #$FFFF
                STX     _fcc_q2
                STX     _fcc_q3
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                LDA     _fcc_q2
                STA     r+4
                LDA     _fcc_q3
                STA     r+6
                TYA
                STZ     _fcc_long_hi
                LDA     #$0005
                JSR     _fcc_long_neg
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                STZ     _fcc_long_hi
                LDA     #$0001
                JSR     _fcc_long_neg
                PEI     _fcc_long_hi
                PHA
                LDA     r+6
                STA     _fcc_q3
                LDA     r+4
                STA     _fcc_q2
                LDA     r+2
                STA     _fcc_long_hi
                LDA     r
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL _llong_conv_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_conv_L19
                LDA     #6
                TAY
                BRL     main_bandx
_llong_conv_L19
                STZ     _fcc_long_hi
                LDA     #$FFFF
                STA     9,S   ; fccstk d=0 b=9
                LDX     #0
                STX     _fcc_long_hi
                STZ     _fcc_q2
                STZ     _fcc_q3
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                LDA     _fcc_q2
                STA     r+4
                LDA     _fcc_q3
                STA     r+6
                TYA
                STZ     _fcc_long_hi
                LDA     #$FFFF
                PEI     _fcc_long_hi
                PHA
                STZ     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                LDA     r+6
                STA     _fcc_q3
                LDA     r+4
                STA     _fcc_q2
                LDA     r+2
                STA     _fcc_long_hi
                LDA     r
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL _llong_conv_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                CMP     #0
                BNE     _llong_conv_L20
                LDA     #7
                TAY
                BRL     main_bandx
_llong_conv_L20
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$1170
                JSR     _fcc_long_neg
                STA     11,S   ; fccstk d=0 b=11
                TAY
                LDA     _fcc_long_hi
                STA     13,S   ; fccstk d=0 b=13
                TYA
                LDA     13,S   ; fccstk d=0 b=13
                STA     _fcc_long_hi
                LDA     11,S   ; fccstk d=0 b=11
                LDX     #0
                BIT     _fcc_long_hi
                BPL     *+5
                LDX     #$FFFF
                STX     _fcc_q2
                STX     _fcc_q3
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                LDA     _fcc_q2
                STA     r+4
                LDA     _fcc_q3
                STA     r+6
                TYA
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$1170
                JSR     _fcc_long_neg
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                STZ     _fcc_long_hi
                LDA     #$0001
                JSR     _fcc_long_neg
                PEI     _fcc_long_hi
                PHA
                LDA     r+6
                STA     _fcc_q3
                LDA     r+4
                STA     _fcc_q2
                LDA     r+2
                STA     _fcc_long_hi
                LDA     r
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL _llong_conv_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_conv_L21
                LDA     #8
                TAY
                BRL     main_bandx
_llong_conv_L21
                LDA     #$89AB
                STA     _fcc_long_hi
                LDA     #$CDEF
                STA     15,S   ; fccstk d=0 b=15
                TAY
                LDA     _fcc_long_hi
                STA     17,S   ; fccstk d=0 b=17
                TYA
                LDA     17,S   ; fccstk d=0 b=17
                STA     _fcc_long_hi
                LDA     15,S   ; fccstk d=0 b=15
                STZ     _fcc_q2
                STZ     _fcc_q3
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                LDA     _fcc_q2
                STA     r+4
                LDA     _fcc_q3
                STA     r+6
                TYA
                LDA     #$89AB
                STA     _fcc_long_hi
                LDA     #$CDEF
                PEI     _fcc_long_hi
                PHA
                STZ     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                LDA     r+6
                STA     _fcc_q3
                LDA     r+4
                STA     _fcc_q2
                LDA     r+2
                STA     _fcc_long_hi
                LDA     r
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL _llong_conv_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_conv_L22
                LDA     #9
                TAY
                BRL     main_bandx
_llong_conv_L22
                LDA     #$89AB
                STA     _fcc_long_hi
                LDA     #$CDEF
                STA     15,S   ; fccstk d=0 b=15
                TAY
                LDA     _fcc_long_hi
                STA     17,S   ; fccstk d=0 b=17
                TYA
                LDA     17,S   ; fccstk d=0 b=17
                STA     _fcc_long_hi
                LDA     15,S   ; fccstk d=0 b=15
                STZ     _fcc_q2
                STZ     _fcc_q3
                STA     u
                TAY
                LDA     _fcc_long_hi
                STA     u+2
                LDA     _fcc_q2
                STA     u+4
                LDA     _fcc_q3
                STA     u+6
                TYA
                LDA     #$89AB
                STA     _fcc_long_hi
                LDA     #$CDEF
                PEI     _fcc_long_hi
                PHA
                STZ     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                LDA     u+6
                STA     _fcc_q3
                LDA     u+4
                STA     _fcc_q2
                LDA     u+2
                STA     _fcc_long_hi
                LDA     u
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL _llong_conv_uis
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                CMP     #0
                BNE     _llong_conv_L23
                LDA     #10
                TAY
                BRL     main_bandx
_llong_conv_L23
                STZ     _fcc_long_hi
                LDA     #$0001
                JSR     _fcc_long_neg
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                STZ     _fcc_long_hi
                LDA     #$0001
                JSR     _fcc_long_neg
                PEI     _fcc_long_hi
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #a
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_conv_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #1
                STA     9,S   ; fccstk d=0 b=9
                LDA     a+6
                STA     _fcc_q3
                LDA     a+4
                STA     _fcc_q2
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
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
                LDX     #0
                STX     _fcc_long_hi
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
                FGX2_FARCALL _fcc_ll_add
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                LDA     _fcc_q2
                STA     r+4
                LDA     _fcc_q3
                STA     r+6
                TYA
                STZ     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                STZ     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                LDA     r+6
                STA     _fcc_q3
                LDA     r+4
                STA     _fcc_q2
                LDA     r+2
                STA     _fcc_long_hi
                LDA     r
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL _llong_conv_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_conv_L24
                LDA     #11
                TAY
                BRL     main_bandx
_llong_conv_L24
                LDA     9,S   ; fccstk d=0 b=9
                PHA
                LDA     a+6
                STA     _fcc_q3
                LDA     a+4
                STA     _fcc_q2
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                LDX     _fcc_q2
                STX     _fcc_qb2
                LDX     _fcc_q3
                STX     _fcc_qb3
                PLA
                LDX     #0
                STX     _fcc_long_hi
                STZ     _fcc_q2
                STZ     _fcc_q3
                FGX2_FARCALL _fcc_ll_add
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                LDA     _fcc_q2
                STA     r+4
                LDA     _fcc_q3
                STA     r+6
                TYA
                STZ     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                STZ     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                LDA     r+6
                STA     _fcc_q3
                LDA     r+4
                STA     _fcc_q2
                LDA     r+2
                STA     _fcc_long_hi
                LDA     r
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL _llong_conv_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_conv_L25
                LDA     #12
                TAY
                BRL     main_bandx
_llong_conv_L25
                LDA     a+6
                STA     _fcc_q3
                LDA     a+4
                STA     _fcc_q2
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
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
                LDX     #0
                STX     _fcc_long_hi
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
                FGX2_FARCALL _fcc_ll_cmps
                BMI     _llong_conv_L27
                LDA     #0
                BRA     _llong_conv_L28
_llong_conv_L27
                LDA     #1
_llong_conv_L28
                CMP     #0
                BNE     _llong_conv_L26
                LDA     #13
                TAY
                BRL     main_bandx
_llong_conv_L26
                STZ     _fcc_long_hi
                LDA     #$0001
                PEI     _fcc_long_hi
                PHA
                STZ     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #b
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_conv_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFF
                STA     15,S   ; fccstk d=0 b=15
                TAY
                LDA     _fcc_long_hi
                STA     17,S   ; fccstk d=0 b=17
                TYA
                LDA     17,S   ; fccstk d=0 b=17
                STA     _fcc_long_hi
                LDA     15,S   ; fccstk d=0 b=15
                PEI     _fcc_long_hi
                PHA
                LDA     b+6
                STA     _fcc_q3
                LDA     b+4
                STA     _fcc_q2
                LDA     b+2
                STA     _fcc_long_hi
                LDA     b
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
                TYA
                STZ     _fcc_q2
                STZ     _fcc_q3
                FGX2_FARCALL _fcc_ll_add
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                LDA     _fcc_q2
                STA     r+4
                LDA     _fcc_q3
                STA     r+6
                TYA
                STZ     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                STZ     _fcc_long_hi
                LDA     #$0001
                PEI     _fcc_long_hi
                PHA
                LDA     r+6
                STA     _fcc_q3
                LDA     r+4
                STA     _fcc_q2
                LDA     r+2
                STA     _fcc_long_hi
                LDA     r
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL _llong_conv_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_conv_L29
                LDA     #14
                TAY
                BRL     main_bandx
_llong_conv_L29
                LDA     b+6
                STA     _fcc_q3
                LDA     b+4
                STA     _fcc_q2
                LDA     b+2
                STA     _fcc_long_hi
                LDA     b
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
                STA     _fcc_long_hi
                LDA     23,S   ; fccstk d=8 b=15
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
                FGX2_FARCALL _fcc_ll_add
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                LDA     _fcc_q2
                STA     r+4
                LDA     _fcc_q3
                STA     r+6
                TYA
                STZ     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                STZ     _fcc_long_hi
                LDA     #$0001
                PEI     _fcc_long_hi
                PHA
                LDA     r+6
                STA     _fcc_q3
                LDA     r+4
                STA     _fcc_q2
                LDA     r+2
                STA     _fcc_long_hi
                LDA     r
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL _llong_conv_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                CMP     #0
                BNE     _llong_conv_L30
                LDA     #15
                TAY
                BRL     main_bandx
_llong_conv_L30
                STZ     _fcc_long_hi
                LDA     #$0002
                JSR     _fcc_long_neg
                STA     11,S   ; fccstk d=0 b=11
                TAY
                LDA     _fcc_long_hi
                STA     13,S   ; fccstk d=0 b=13
                TYA
                LDA     a+6
                STA     _fcc_q3
                LDA     a+4
                STA     _fcc_q2
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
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
                FGX2_FARCALL _fcc_ll_cmps
                CMP     #1
                BEQ     _llong_conv_L33
                LDA     #0
                BRA     _llong_conv_L34
_llong_conv_L33
                LDA     #1
_llong_conv_L34
                CMP     #0
                BEQ     _llong_conv_L32
                LDA     13,S   ; fccstk d=0 b=13
                STA     _fcc_long_hi
                LDA     11,S   ; fccstk d=0 b=11
                PEI     _fcc_long_hi
                PHA
                LDA     a+6
                STA     _fcc_q3
                LDA     a+4
                STA     _fcc_q2
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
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
                TYA
                LDX     #0
                BIT     _fcc_long_hi
                BPL     *+5
                LDX     #$FFFF
                STX     _fcc_q2
                STX     _fcc_q3
                FGX2_FARCALL _fcc_ll_cmps
                BMI     _llong_conv_L35
                LDA     #0
                BRA     _llong_conv_L36
_llong_conv_L35
                LDA     #1
_llong_conv_L36
                CMP     #0
                BNE     _llong_conv_L31
_llong_conv_L32
                LDA     #16
                TAY
                BRL     main_bandx
_llong_conv_L31
                STZ     _fcc_long_hi
                LDA     #$0001
                PEI     _fcc_long_hi
                PHA
                STZ     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #u
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_conv_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     u+6
                STA     _fcc_q3
                LDA     u+4
                STA     _fcc_q2
                LDA     u+2
                STA     _fcc_long_hi
                LDA     u
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     a+6
                STA     _fcc_q3
                LDA     a+4
                STA     _fcc_q2
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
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
                CMP     #1
                BEQ     _llong_conv_L38
                LDA     #0
                BRA     _llong_conv_L39
_llong_conv_L38
                LDA     #1
_llong_conv_L39
                CMP     #0
                BEQ     _llong_conv_L37
                LDA     #17
                TAY
                BRL     main_bandx
_llong_conv_L37
                LDA     a+6
                STA     _fcc_q3
                LDA     a+4
                STA     _fcc_q2
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     u+6
                STA     _fcc_q3
                LDA     u+4
                STA     _fcc_q2
                LDA     u+2
                STA     _fcc_long_hi
                LDA     u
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
                CMP     #1
                BEQ     _llong_conv_L41
                LDA     #0
                BRA     _llong_conv_L42
_llong_conv_L41
                LDA     #1
_llong_conv_L42
                CMP     #0
                BNE     _llong_conv_L40
                LDA     #18
                TAY
                BRL     main_bandx
_llong_conv_L40
                LDA     #$FFFD
                STA     1,S   ; fccstk d=0 b=1
                STZ     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                STZ     _fcc_long_hi
                LDA     #$0002
                PEI     _fcc_long_hi
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #b
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_conv_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     3,S   ; fccstk d=0 b=3
                CMP     #0
                BEQ     _llong_conv_L43
                LDA     b+6
                STA     _fcc_q3
                LDA     b+4
                STA     _fcc_q2
                LDA     b+2
                STA     _fcc_long_hi
                LDA     b
                BRA     _llong_conv_L44
_llong_conv_L43
                LDA     1,S   ; fccstk d=0 b=1
                JSR     _fcc_long_from_int
                LDX     #0
                BIT     _fcc_long_hi
                BPL     *+5
                LDX     #$FFFF
                STX     _fcc_q2
                STX     _fcc_q3
_llong_conv_L44
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                LDA     _fcc_q2
                STA     r+4
                LDA     _fcc_q3
                STA     r+6
                TYA
                STZ     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                STZ     _fcc_long_hi
                LDA     #$0002
                PEI     _fcc_long_hi
                PHA
                LDA     r+6
                STA     _fcc_q3
                LDA     r+4
                STA     _fcc_q2
                LDA     r+2
                STA     _fcc_long_hi
                LDA     r
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL _llong_conv_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_conv_L45
                LDA     #19
                TAY
                BRL     main_bandx
_llong_conv_L45
                LDA     5,S   ; fccstk d=0 b=5
                CMP     #0
                BEQ     _llong_conv_L46
                LDA     b+6
                STA     _fcc_q3
                LDA     b+4
                STA     _fcc_q2
                LDA     b+2
                STA     _fcc_long_hi
                LDA     b
                BRA     _llong_conv_L47
_llong_conv_L46
                LDA     1,S   ; fccstk d=0 b=1
                JSR     _fcc_long_from_int
                LDX     #0
                BIT     _fcc_long_hi
                BPL     *+5
                LDX     #$FFFF
                STX     _fcc_q2
                STX     _fcc_q3
_llong_conv_L47
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                LDA     _fcc_q2
                STA     r+4
                LDA     _fcc_q3
                STA     r+6
                TYA
                STZ     _fcc_long_hi
                LDA     #$0003
                JSR     _fcc_long_neg
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                STZ     _fcc_long_hi
                LDA     #$0001
                JSR     _fcc_long_neg
                PEI     _fcc_long_hi
                PHA
                LDA     r+6
                STA     _fcc_q3
                LDA     r+4
                STA     _fcc_q2
                LDA     r+2
                STA     _fcc_long_hi
                LDA     r
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL _llong_conv_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_conv_L48
                LDA     #20
                TAY
                BRL     main_bandx
_llong_conv_L48
                LDA     3,S   ; fccstk d=0 b=3
                CMP     #0
                BEQ     _llong_conv_L49
                LDA     1,S   ; fccstk d=0 b=1
                JSR     _fcc_long_from_int
                LDX     #0
                BIT     _fcc_long_hi
                BPL     *+5
                LDX     #$FFFF
                STX     _fcc_q2
                STX     _fcc_q3
                BRA     _llong_conv_L50
_llong_conv_L49
                LDA     b+6
                STA     _fcc_q3
                LDA     b+4
                STA     _fcc_q2
                LDA     b+2
                STA     _fcc_long_hi
                LDA     b
_llong_conv_L50
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                LDA     _fcc_q2
                STA     r+4
                LDA     _fcc_q3
                STA     r+6
                TYA
                STZ     _fcc_long_hi
                LDA     #$0003
                JSR     _fcc_long_neg
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                STZ     _fcc_long_hi
                LDA     #$0001
                JSR     _fcc_long_neg
                PEI     _fcc_long_hi
                PHA
                LDA     r+6
                STA     _fcc_q3
                LDA     r+4
                STA     _fcc_q2
                LDA     r+2
                STA     _fcc_long_hi
                LDA     r
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL _llong_conv_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_conv_L51
                LDA     #21
                TAY
                BRL     main_bandx
_llong_conv_L51
                STZ     _fcc_long_hi
                LDA     #$9C40
                STA     9,S   ; fccstk d=0 b=9
                LDA     5,S   ; fccstk d=0 b=5
                BEQ     _llong_conv_L52
                LDA     b+6
                STA     _fcc_q3
                LDA     b+4
                STA     _fcc_q2
                LDA     b+2
                STA     _fcc_long_hi
                LDA     b
                BRA     _llong_conv_L53
_llong_conv_L52
                LDA     9,S   ; fccstk d=0 b=9
                LDX     #0
                STX     _fcc_long_hi
                STZ     _fcc_q2
                STZ     _fcc_q3
_llong_conv_L53
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                LDA     _fcc_q2
                STA     r+4
                LDA     _fcc_q3
                STA     r+6
                TYA
                STZ     _fcc_long_hi
                LDA     #$9C40
                PEI     _fcc_long_hi
                PHA
                STZ     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                LDA     r+6
                STA     _fcc_q3
                LDA     r+4
                STA     _fcc_q2
                LDA     r+2
                STA     _fcc_long_hi
                LDA     r
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL _llong_conv_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                CMP     #0
                BNE     _llong_conv_L54
                LDA     #22
                TAY
                BRL     main_bandx
_llong_conv_L54
                STZ     _fcc_long_hi
                LDA     #$0001
                JSR     _fcc_long_neg
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                STZ     _fcc_long_hi
                LDA     #$0001
                JSR     _fcc_long_neg
                PEI     _fcc_long_hi
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #a
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_conv_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     a+6
                STA     _fcc_q3
                LDA     a+4
                STA     _fcc_q2
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL _llong_conv_sw
                PLY
                PLY
                PLY
                PLY
                CMP     #1
                BEQ     _llong_conv_L55
                LDA     #23
                TAY
                BRL     main_bandx
_llong_conv_L55
                STZ     _fcc_long_hi
                LDA     #$0005
                PEI     _fcc_long_hi
                PHA
                STZ     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #a
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_conv_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     a+6
                STA     _fcc_q3
                LDA     a+4
                STA     _fcc_q2
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL _llong_conv_sw
                PLY
                PLY
                PLY
                PLY
                CMP     #2
                BEQ     _llong_conv_L56
                LDA     #24
                TAY
                BRL     main_bandx
_llong_conv_L56
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFF
                PEI     _fcc_long_hi
                PHA
                STZ     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #a
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_conv_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     a+6
                STA     _fcc_q3
                LDA     a+4
                STA     _fcc_q2
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL _llong_conv_sw
                PLY
                PLY
                PLY
                PLY
                CMP     #3
                BEQ     _llong_conv_L57
                LDA     #25
                TAY
                BRL     main_bandx
_llong_conv_L57
                LDA     #$7FFF
                STA     _fcc_long_hi
                LDA     #$FFFF
                PEI     _fcc_long_hi
                PHA
                STZ     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #a
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_conv_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     a+6
                STA     _fcc_q3
                LDA     a+4
                STA     _fcc_q2
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL _llong_conv_sw
                PLY
                PLY
                PLY
                PLY
                CMP     #4
                BEQ     _llong_conv_L58
                LDA     #26
                TAY
                BRL     main_bandx
_llong_conv_L58
                STZ     _fcc_long_hi
                LDA     #$0005
                PEI     _fcc_long_hi
                PHA
                STZ     _fcc_long_hi
                LDA     #$0001
                PEI     _fcc_long_hi
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #a
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_conv_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     a+6
                STA     _fcc_q3
                LDA     a+4
                STA     _fcc_q2
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL _llong_conv_sw
                PLY
                PLY
                PLY
                PLY
                CMP     #9
                BEQ     _llong_conv_L59
                LDA     #27
                TAY
                BRL     main_bandx
_llong_conv_L59
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFF
                PEI     _fcc_long_hi
                PHA
                LDA     #$7FFF
                STA     _fcc_long_hi
                LDA     #$FFFF
                PEI     _fcc_long_hi
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #a
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_conv_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     a+6
                STA     _fcc_q3
                LDA     a+4
                STA     _fcc_q2
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL _llong_conv_sw
                PLY
                PLY
                PLY
                PLY
                CMP     #9
                BEQ     _llong_conv_L60
                LDA     #28
                TAY
                BRL     main_bandx
_llong_conv_L60
                LDA     #$89AB
                STA     _fcc_long_hi
                LDA     #$CDEF
                PEI     _fcc_long_hi
                PHA
                LDA     #$0123
                STA     _fcc_long_hi
                LDA     #$4567
                PEI     _fcc_long_hi
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #a
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_conv_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     a+6
                STA     _fcc_q3
                LDA     a+4
                STA     _fcc_q2
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                PHA
                FGX2_FARCALL takes_int
                PLY
                CMP     #52719
                BEQ     _llong_conv_L61
                LDA     #29
                TAY
                BRL     main_bandx
_llong_conv_L61
                LDA     a+6
                STA     _fcc_q3
                LDA     a+4
                STA     _fcc_q2
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                PEI     _fcc_long_hi
                PHA
                FGX2_FARCALL takes_long
                PLY
                PLY
                LDX     #52719
                STX     _fcc_long_b_lo
                LDX     #35243
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _llong_conv_L63
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _llong_conv_L62
_llong_conv_L63
                LDA     #30
                TAY
                BRL     main_bandx
_llong_conv_L62
                LDA     a+6
                STA     _fcc_q3
                LDA     a+4
                STA     _fcc_q2
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL narrows
                PLY
                PLY
                PLY
                PLY
                TAX
                CMP     #52719
                BEQ     _llong_conv_L64
                LDA     #31
                TAY
                BRL     main_bandx
_llong_conv_L64
                LDA     #$FFF9
                STA     1,S   ; fccstk d=0 b=1
                STZ     _fcc_long_hi
                LDA     #$0007
                JSR     _fcc_long_neg
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                STZ     _fcc_long_hi
                LDA     #$0001
                JSR     _fcc_long_neg
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     9,S   ; fccstk d=8 b=1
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
                FGX2_FARCALL takes_ll
                PLY
                PLY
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
                FGX2_FARCALL _llong_conv_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_conv_L65
                LDA     #32
                TAY
                BRL     main_bandx
_llong_conv_L65
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFF
                STA     15,S   ; fccstk d=0 b=15
                TAY
                LDA     _fcc_long_hi
                STA     17,S   ; fccstk d=0 b=17
                TYA
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFF
                PEI     _fcc_long_hi
                PHA
                STZ     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                LDA     25,S   ; fccstk d=8 b=17
                STA     _fcc_long_hi
                LDA     23,S   ; fccstk d=8 b=15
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
                FGX2_FARCALL takes_ll
                PLY
                PLY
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
                FGX2_FARCALL _llong_conv_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_conv_L66
                LDA     #33
                TAY
                BRL     main_bandx
_llong_conv_L66
                STZ     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #a
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_conv_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                STZ     _fcc_long_hi
                LDA     #$0001
                PEI     _fcc_long_hi
                PHA
                STZ     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #b
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_conv_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #0
                STA     _fcc_img16
_llong_conv_L67
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     a+6
                STA     _fcc_q3
                LDA     a+4
                STA     _fcc_q2
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                ORA     _fcc_long_hi
                ORA     _fcc_q2
                ORA     _fcc_q3
                BNE     *+5
                BRL     _llong_conv_L68
                LDA     _fcc_img16
                SEC
                SBC     #3
                BVC     _llong_conv_L69
                EOR     #$8000
_llong_conv_L69
                BMI     *+5
                BRL     _llong_conv_L68
                INC     _fcc_img16
                LDA     _fcc_img16
                TAX
                CMP     #2
                BEQ     *+5
                BRL     _llong_conv_L70
                LDA     a+6
                STA     _fcc_q3
                LDA     a+4
                STA     _fcc_q2
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     a+6
                STA     _fcc_q3
                LDA     a+4
                STA     _fcc_q2
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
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
                STA     a
                TAY
                LDA     _fcc_long_hi
                STA     a+2
                LDA     _fcc_q2
                STA     a+4
                LDA     _fcc_q3
                STA     a+6
                TYA
_llong_conv_L70
                BRL     _llong_conv_L67
_llong_conv_L68
                LDA     _fcc_img16
                CMP     #2
                BEQ     _llong_conv_L71
                LDA     #34
                TAY
                BRA     main_bandx
_llong_conv_L71
                LDA     #42
                TAY
main_bandx
                TSC
                CLC
                ADC     #main_FRAMESIZE-2
                TCS
                PLA
                STA     _fcc_img16
                TYA
                RTL
main_FRAMESIZE   EQU     22
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 61
