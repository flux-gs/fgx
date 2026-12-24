                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from llong_arith.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT _llong_arith_put
_llong_arith_put            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #_llong_arith_put_FRAMESIZE
                DO      _llong_arith_put_STKGUARD
                BCC     _llong_arith_put_stkovf
                CMP     _fcc_stkfloor
                BCS     _llong_arith_put_stkok
_llong_arith_put_stkovf       JMP     _fcc_stkoflow
                FIN
_llong_arith_put_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      8+_llong_arith_put_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+_llong_arith_put_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+_llong_arith_put_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_fpr0+2
                DO      6+_llong_arith_put_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+_llong_arith_put_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+_llong_arith_put_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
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
                ASL
                ASL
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
                DO      20+_llong_arith_put_FRAMESIZE/256
                TSC
                CLC
                ADC     #20+_llong_arith_put_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     20+_llong_arith_put_FRAMESIZE,S   ; fccstk d=4 b=16 fs
                FIN
                STA     _fcc_long_hi
                DO      18+_llong_arith_put_FRAMESIZE/256
                TSC
                CLC
                ADC     #18+_llong_arith_put_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     18+_llong_arith_put_FRAMESIZE,S   ; fccstk d=4 b=14 fs
                FIN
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
                LDA     #1
                ASL
                ASL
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
                DO      16+_llong_arith_put_FRAMESIZE/256
                TSC
                CLC
                ADC     #16+_llong_arith_put_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     16+_llong_arith_put_FRAMESIZE,S   ; fccstk d=4 b=12 fs
                FIN
                STA     _fcc_long_hi
                DO      14+_llong_arith_put_FRAMESIZE/256
                TSC
                CLC
                ADC     #14+_llong_arith_put_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     14+_llong_arith_put_FRAMESIZE,S   ; fccstk d=4 b=10 fs
                FIN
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
                TAY
                TSC
                CLC
                ADC     #_llong_arith_put_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_put_FRAMESIZE   EQU     4
_llong_arith_put_STKGUARD    EQU     0
                FGX2_EXPORT _llong_arith_is
_llong_arith_is            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #_llong_arith_is_FRAMESIZE
                DO      _llong_arith_is_STKGUARD
                BCC     _llong_arith_is_stkovf
                CMP     _fcc_stkfloor
                BCS     _llong_arith_is_stkok
_llong_arith_is_stkovf       JMP     _fcc_stkoflow
                FIN
_llong_arith_is_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                STZ     _fcc_ptr+2
                TSC
                CLC
                ADC     #6+_llong_arith_is_FRAMESIZE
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
                ASL
                ASL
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
                DO      24+_llong_arith_is_FRAMESIZE/256
                TSC
                CLC
                ADC     #24+_llong_arith_is_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     24+_llong_arith_is_FRAMESIZE,S   ; fccstk d=4 b=20 fs
                FIN
                STA     _fcc_long_hi
                DO      22+_llong_arith_is_FRAMESIZE/256
                TSC
                CLC
                ADC     #22+_llong_arith_is_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     22+_llong_arith_is_FRAMESIZE,S   ; fccstk d=4 b=18 fs
                FIN
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                CMP     _fcc_long_b_lo
                BNE     _llong_arith_L0
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _llong_arith_L0
                LDA     _fcc_img1
                STA     _fcc_ptr+2
                LDA     _fcc_img0
                PHA
                LDA     #1
                ASL
                ASL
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
                DO      20+_llong_arith_is_FRAMESIZE/256
                TSC
                CLC
                ADC     #20+_llong_arith_is_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     20+_llong_arith_is_FRAMESIZE,S   ; fccstk d=4 b=16 fs
                FIN
                STA     _fcc_long_hi
                DO      18+_llong_arith_is_FRAMESIZE/256
                TSC
                CLC
                ADC     #18+_llong_arith_is_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     18+_llong_arith_is_FRAMESIZE,S   ; fccstk d=4 b=14 fs
                FIN
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                CMP     _fcc_long_b_lo
                BNE     _llong_arith_L0
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _llong_arith_L0
                LDA     #1
                BRA     _llong_arith_L1
_llong_arith_L0
                LDA     #0
_llong_arith_L1
                TAY
                TSC
                CLC
                ADC     #_llong_arith_is_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_is_FRAMESIZE   EQU     4
_llong_arith_is_STKGUARD    EQU     0
                FGX2_EXPORT _llong_arith_uis
_llong_arith_uis            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #_llong_arith_uis_FRAMESIZE
                DO      _llong_arith_uis_STKGUARD
                BCC     _llong_arith_uis_stkovf
                CMP     _fcc_stkfloor
                BCS     _llong_arith_uis_stkok
_llong_arith_uis_stkovf       JMP     _fcc_stkoflow
                FIN
_llong_arith_uis_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                STZ     _fcc_ptr+2
                TSC
                CLC
                ADC     #6+_llong_arith_uis_FRAMESIZE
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
                ASL
                ASL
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
                DO      24+_llong_arith_uis_FRAMESIZE/256
                TSC
                CLC
                ADC     #24+_llong_arith_uis_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     24+_llong_arith_uis_FRAMESIZE,S   ; fccstk d=4 b=20 fs
                FIN
                STA     _fcc_long_hi
                DO      22+_llong_arith_uis_FRAMESIZE/256
                TSC
                CLC
                ADC     #22+_llong_arith_uis_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     22+_llong_arith_uis_FRAMESIZE,S   ; fccstk d=4 b=18 fs
                FIN
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                CMP     _fcc_long_b_lo
                BNE     _llong_arith_L2
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _llong_arith_L2
                LDA     _fcc_img1
                STA     _fcc_ptr+2
                LDA     _fcc_img0
                PHA
                LDA     #1
                ASL
                ASL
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
                DO      20+_llong_arith_uis_FRAMESIZE/256
                TSC
                CLC
                ADC     #20+_llong_arith_uis_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     20+_llong_arith_uis_FRAMESIZE,S   ; fccstk d=4 b=16 fs
                FIN
                STA     _fcc_long_hi
                DO      18+_llong_arith_uis_FRAMESIZE/256
                TSC
                CLC
                ADC     #18+_llong_arith_uis_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     18+_llong_arith_uis_FRAMESIZE,S   ; fccstk d=4 b=14 fs
                FIN
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                CMP     _fcc_long_b_lo
                BNE     _llong_arith_L2
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _llong_arith_L2
                LDA     #1
                BRA     _llong_arith_L3
_llong_arith_L2
                LDA     #0
_llong_arith_L3
                TAY
                TSC
                CLC
                ADC     #_llong_arith_uis_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_uis_FRAMESIZE   EQU     4
_llong_arith_uis_STKGUARD    EQU     0
                FGX2_EXPORT _llong_arith_run
_llong_arith_run            ENT
                PEI     _fcc_fb
                TSC
                DO      _llong_arith_run_STKGUARD
                BCC     _llong_arith_run_stkovf
                CMP     _fcc_stkfloor
                BCS     _llong_arith_run_stkok
_llong_arith_run_stkovf       JMP     _fcc_stkoflow
                FIN
_llong_arith_run_stkok
                STA     _fcc_fb
                INC     _fcc_fb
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
                FGX2_FARCALL _llong_arith_put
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
                FGX2_FARCALL _llong_arith_put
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L4
                LDA     #1
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L4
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
                FGX2_FARCALL _llong_arith_put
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
                FGX2_FARCALL _llong_arith_put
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
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_sub
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                LDA     _fcc_q2
                STA     r+4
                LDA     _fcc_q3
                STA     r+6
                TYA
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFE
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L5
                LDA     #2
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L5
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
                FGX2_FARCALL _llong_arith_put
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
                FGX2_FARCALL _llong_arith_put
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
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_and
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
                LDA     #$0001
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L6
                LDA     #3
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L6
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
                FGX2_FARCALL _llong_arith_put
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
                FGX2_FARCALL _llong_arith_put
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
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_or
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                LDA     _fcc_q2
                STA     r+4
                LDA     _fcc_q3
                STA     r+6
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L7
                LDA     #4
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L7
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
                FGX2_FARCALL _llong_arith_put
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
                FGX2_FARCALL _llong_arith_put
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
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_xor
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                LDA     _fcc_q2
                STA     r+4
                LDA     _fcc_q3
                STA     r+6
                TYA
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFE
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L8
                LDA     #5
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L8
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
                FGX2_FARCALL _llong_arith_put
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
                FGX2_FARCALL _llong_arith_put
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
                FGX2_FARCALL _fcc_ll_com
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
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFF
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L9
                LDA     #6
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L9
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
                FGX2_FARCALL _llong_arith_put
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
                FGX2_FARCALL _llong_arith_put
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
                FGX2_FARCALL _fcc_ll_neg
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
                LDA     #$0001
                PEI     _fcc_long_hi
                PHA
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFF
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L10
                LDA     #7
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L10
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
                FGX2_FARCALL _llong_arith_put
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
                FGX2_FARCALL _llong_arith_put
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
                LDA     #$8000
                STA     _fcc_long_hi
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L11
                LDA     #8
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L11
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
                FGX2_FARCALL _llong_arith_put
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
                FGX2_FARCALL _llong_arith_put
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
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_sub
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                LDA     _fcc_q2
                STA     r+4
                LDA     _fcc_q3
                STA     r+6
                TYA
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFE
                PEI     _fcc_long_hi
                PHA
                LDA     #$7FFF
                STA     _fcc_long_hi
                LDA     #$FFFF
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L12
                LDA     #9
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L12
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
                FGX2_FARCALL _llong_arith_put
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
                FGX2_FARCALL _llong_arith_put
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
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_and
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
                LDA     #$0001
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L13
                LDA     #10
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L13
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
                FGX2_FARCALL _llong_arith_put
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
                FGX2_FARCALL _llong_arith_put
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
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_or
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                LDA     _fcc_q2
                STA     r+4
                LDA     _fcc_q3
                STA     r+6
                TYA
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L14
                LDA     #11
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L14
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
                FGX2_FARCALL _llong_arith_put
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
                FGX2_FARCALL _llong_arith_put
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
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_xor
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                LDA     _fcc_q2
                STA     r+4
                LDA     _fcc_q3
                STA     r+6
                TYA
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFE
                PEI     _fcc_long_hi
                PHA
                LDA     #$7FFF
                STA     _fcc_long_hi
                LDA     #$FFFF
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L15
                LDA     #12
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L15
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
                FGX2_FARCALL _llong_arith_put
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
                FGX2_FARCALL _llong_arith_put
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
                FGX2_FARCALL _fcc_ll_com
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
                LDA     #$8000
                STA     _fcc_long_hi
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L16
                LDA     #13
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L16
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
                FGX2_FARCALL _llong_arith_put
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
                FGX2_FARCALL _llong_arith_put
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
                FGX2_FARCALL _fcc_ll_neg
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
                LDA     #$0001
                PEI     _fcc_long_hi
                PHA
                LDA     #$8000
                STA     _fcc_long_hi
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L17
                LDA     #14
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L17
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #$7654
                STA     _fcc_long_hi
                LDA     #$3210
                PEI     _fcc_long_hi
                PHA
                LDA     #$FEDC
                STA     _fcc_long_hi
                LDA     #$BA98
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
                FGX2_FARCALL _llong_arith_put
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
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFF
                PEI     _fcc_long_hi
                PHA
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFF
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L18
                LDA     #15
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L18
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #$7654
                STA     _fcc_long_hi
                LDA     #$3210
                PEI     _fcc_long_hi
                PHA
                LDA     #$FEDC
                STA     _fcc_long_hi
                LDA     #$BA98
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
                FGX2_FARCALL _llong_arith_put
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
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_sub
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                LDA     _fcc_q2
                STA     r+4
                LDA     _fcc_q3
                STA     r+6
                TYA
                LDA     #$1357
                STA     _fcc_long_hi
                LDA     #$9BDF
                PEI     _fcc_long_hi
                PHA
                LDA     #$0246
                STA     _fcc_long_hi
                LDA     #$8ACF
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L19
                LDA     #16
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L19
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #$7654
                STA     _fcc_long_hi
                LDA     #$3210
                PEI     _fcc_long_hi
                PHA
                LDA     #$FEDC
                STA     _fcc_long_hi
                LDA     #$BA98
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
                FGX2_FARCALL _llong_arith_put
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
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_and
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L20
                LDA     #17
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L20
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #$7654
                STA     _fcc_long_hi
                LDA     #$3210
                PEI     _fcc_long_hi
                PHA
                LDA     #$FEDC
                STA     _fcc_long_hi
                LDA     #$BA98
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
                FGX2_FARCALL _llong_arith_put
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
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_or
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                LDA     _fcc_q2
                STA     r+4
                LDA     _fcc_q3
                STA     r+6
                TYA
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFF
                PEI     _fcc_long_hi
                PHA
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFF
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L21
                LDA     #18
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L21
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #$7654
                STA     _fcc_long_hi
                LDA     #$3210
                PEI     _fcc_long_hi
                PHA
                LDA     #$FEDC
                STA     _fcc_long_hi
                LDA     #$BA98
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
                FGX2_FARCALL _llong_arith_put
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
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_xor
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                LDA     _fcc_q2
                STA     r+4
                LDA     _fcc_q3
                STA     r+6
                TYA
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFF
                PEI     _fcc_long_hi
                PHA
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFF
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L22
                LDA     #19
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L22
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #$7654
                STA     _fcc_long_hi
                LDA     #$3210
                PEI     _fcc_long_hi
                PHA
                LDA     #$FEDC
                STA     _fcc_long_hi
                LDA     #$BA98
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
                FGX2_FARCALL _llong_arith_put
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
                FGX2_FARCALL _fcc_ll_com
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                LDA     _fcc_q2
                STA     r+4
                LDA     _fcc_q3
                STA     r+6
                TYA
                LDA     #$7654
                STA     _fcc_long_hi
                LDA     #$3210
                PEI     _fcc_long_hi
                PHA
                LDA     #$FEDC
                STA     _fcc_long_hi
                LDA     #$BA98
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L23
                LDA     #20
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L23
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #$7654
                STA     _fcc_long_hi
                LDA     #$3210
                PEI     _fcc_long_hi
                PHA
                LDA     #$FEDC
                STA     _fcc_long_hi
                LDA     #$BA98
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
                FGX2_FARCALL _llong_arith_put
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
                FGX2_FARCALL _fcc_ll_neg
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                LDA     _fcc_q2
                STA     r+4
                LDA     _fcc_q3
                STA     r+6
                TYA
                LDA     #$7654
                STA     _fcc_long_hi
                LDA     #$3211
                PEI     _fcc_long_hi
                PHA
                LDA     #$FEDC
                STA     _fcc_long_hi
                LDA     #$BA98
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L24
                LDA     #21
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L24
                STZ     _fcc_long_hi
                LDA     #$0001
                PEI     _fcc_long_hi
                PHA
                LDA     #$FFFF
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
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
                FGX2_FARCALL _llong_arith_put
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L25
                LDA     #22
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L25
                STZ     _fcc_long_hi
                LDA     #$0001
                PEI     _fcc_long_hi
                PHA
                LDA     #$FFFF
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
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
                FGX2_FARCALL _llong_arith_put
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
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_sub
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
                LDA     #$0002
                PEI     _fcc_long_hi
                PHA
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFE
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L26
                LDA     #23
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L26
                STZ     _fcc_long_hi
                LDA     #$0001
                PEI     _fcc_long_hi
                PHA
                LDA     #$FFFF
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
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
                FGX2_FARCALL _llong_arith_put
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
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_and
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
                LDA     #$0001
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L27
                LDA     #24
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L27
                STZ     _fcc_long_hi
                LDA     #$0001
                PEI     _fcc_long_hi
                PHA
                LDA     #$FFFF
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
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
                FGX2_FARCALL _llong_arith_put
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
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_or
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                LDA     _fcc_q2
                STA     r+4
                LDA     _fcc_q3
                STA     r+6
                TYA
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFF
                PEI     _fcc_long_hi
                PHA
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFF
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L28
                LDA     #25
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L28
                STZ     _fcc_long_hi
                LDA     #$0001
                PEI     _fcc_long_hi
                PHA
                LDA     #$FFFF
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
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
                FGX2_FARCALL _llong_arith_put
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
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_xor
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                LDA     _fcc_q2
                STA     r+4
                LDA     _fcc_q3
                STA     r+6
                TYA
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFE
                PEI     _fcc_long_hi
                PHA
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFF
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L29
                LDA     #26
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L29
                STZ     _fcc_long_hi
                LDA     #$0001
                PEI     _fcc_long_hi
                PHA
                LDA     #$FFFF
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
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
                FGX2_FARCALL _llong_arith_put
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
                FGX2_FARCALL _fcc_ll_com
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                LDA     _fcc_q2
                STA     r+4
                LDA     _fcc_q3
                STA     r+6
                TYA
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFE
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L30
                LDA     #27
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L30
                STZ     _fcc_long_hi
                LDA     #$0001
                PEI     _fcc_long_hi
                PHA
                LDA     #$FFFF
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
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
                FGX2_FARCALL _llong_arith_put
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
                FGX2_FARCALL _fcc_ll_neg
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                LDA     _fcc_q2
                STA     r+4
                LDA     _fcc_q3
                STA     r+6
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L31
                LDA     #28
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L31
                STZ     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                LDA     #$8000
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
                FGX2_FARCALL _llong_arith_put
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
                FGX2_FARCALL _llong_arith_put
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
                LDA     #$0001
                PEI     _fcc_long_hi
                PHA
                LDA     #$8000
                STA     _fcc_long_hi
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L32
                LDA     #29
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L32
                STZ     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                LDA     #$8000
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
                FGX2_FARCALL _llong_arith_put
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
                FGX2_FARCALL _llong_arith_put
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
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_sub
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                LDA     _fcc_q2
                STA     r+4
                LDA     _fcc_q3
                STA     r+6
                TYA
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L33
                LDA     #30
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L33
                STZ     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                LDA     #$8000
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
                FGX2_FARCALL _llong_arith_put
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
                FGX2_FARCALL _llong_arith_put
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
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_and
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L34
                LDA     #31
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L34
                STZ     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                LDA     #$8000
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
                FGX2_FARCALL _llong_arith_put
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
                FGX2_FARCALL _llong_arith_put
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
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_or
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
                LDA     #$0001
                PEI     _fcc_long_hi
                PHA
                LDA     #$8000
                STA     _fcc_long_hi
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L35
                LDA     #32
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L35
                STZ     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                LDA     #$8000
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
                FGX2_FARCALL _llong_arith_put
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
                FGX2_FARCALL _llong_arith_put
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
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_xor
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
                LDA     #$0001
                PEI     _fcc_long_hi
                PHA
                LDA     #$8000
                STA     _fcc_long_hi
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L36
                LDA     #33
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L36
                STZ     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                LDA     #$8000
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
                FGX2_FARCALL _llong_arith_put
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
                FGX2_FARCALL _llong_arith_put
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
                FGX2_FARCALL _fcc_ll_com
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                LDA     _fcc_q2
                STA     r+4
                LDA     _fcc_q3
                STA     r+6
                TYA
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L37
                LDA     #34
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L37
                STZ     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                LDA     #$8000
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
                FGX2_FARCALL _llong_arith_put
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
                FGX2_FARCALL _llong_arith_put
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
                FGX2_FARCALL _fcc_ll_neg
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
                LDA     #$8000
                STA     _fcc_long_hi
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L38
                LDA     #35
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L38
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFF
                PEI     _fcc_long_hi
                PHA
                LDA     #$FFFF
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                STZ     _fcc_long_hi
                LDA     #$0002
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
                FGX2_FARCALL _llong_arith_put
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
                LDA     #$0001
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L39
                LDA     #36
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L39
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFF
                PEI     _fcc_long_hi
                PHA
                LDA     #$FFFF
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                STZ     _fcc_long_hi
                LDA     #$0002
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
                FGX2_FARCALL _llong_arith_put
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
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_sub
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                LDA     _fcc_q2
                STA     r+4
                LDA     _fcc_q3
                STA     r+6
                TYA
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFD
                PEI     _fcc_long_hi
                PHA
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFF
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L40
                LDA     #37
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L40
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFF
                PEI     _fcc_long_hi
                PHA
                LDA     #$FFFF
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                STZ     _fcc_long_hi
                LDA     #$0002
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
                FGX2_FARCALL _llong_arith_put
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
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_and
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
                LDA     #$0002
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L41
                LDA     #38
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L41
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFF
                PEI     _fcc_long_hi
                PHA
                LDA     #$FFFF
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                STZ     _fcc_long_hi
                LDA     #$0002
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
                FGX2_FARCALL _llong_arith_put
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
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_or
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                LDA     _fcc_q2
                STA     r+4
                LDA     _fcc_q3
                STA     r+6
                TYA
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFF
                PEI     _fcc_long_hi
                PHA
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFF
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L42
                LDA     #39
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L42
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFF
                PEI     _fcc_long_hi
                PHA
                LDA     #$FFFF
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                STZ     _fcc_long_hi
                LDA     #$0002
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
                FGX2_FARCALL _llong_arith_put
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
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_xor
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                LDA     _fcc_q2
                STA     r+4
                LDA     _fcc_q3
                STA     r+6
                TYA
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFD
                PEI     _fcc_long_hi
                PHA
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFF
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L43
                LDA     #40
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L43
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFF
                PEI     _fcc_long_hi
                PHA
                LDA     #$FFFF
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                STZ     _fcc_long_hi
                LDA     #$0002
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
                FGX2_FARCALL _llong_arith_put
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
                FGX2_FARCALL _fcc_ll_com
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L44
                LDA     #41
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L44
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFF
                PEI     _fcc_long_hi
                PHA
                LDA     #$FFFF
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                STZ     _fcc_long_hi
                LDA     #$0002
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
                FGX2_FARCALL _llong_arith_put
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
                FGX2_FARCALL _fcc_ll_neg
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
                LDA     #$0001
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L45
                LDA     #43
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L45
                LDA     #$FFFF
                STA     _fcc_long_hi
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                STZ     _fcc_long_hi
                LDA     #$FFFF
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
                FGX2_FARCALL _llong_arith_put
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
                LDA     #$0002
                STA     _fcc_long_hi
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L46
                LDA     #44
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L46
                LDA     #$FFFF
                STA     _fcc_long_hi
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                STZ     _fcc_long_hi
                LDA     #$FFFF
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
                FGX2_FARCALL _llong_arith_put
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
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_sub
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                LDA     _fcc_q2
                STA     r+4
                LDA     _fcc_q3
                STA     r+6
                TYA
                LDA     #$FFFE
                STA     _fcc_long_hi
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L47
                LDA     #45
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L47
                LDA     #$FFFF
                STA     _fcc_long_hi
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                STZ     _fcc_long_hi
                LDA     #$FFFF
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
                FGX2_FARCALL _llong_arith_put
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
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_and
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L48
                LDA     #46
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L48
                LDA     #$FFFF
                STA     _fcc_long_hi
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                STZ     _fcc_long_hi
                LDA     #$FFFF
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
                FGX2_FARCALL _llong_arith_put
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
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_or
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                LDA     _fcc_q2
                STA     r+4
                LDA     _fcc_q3
                STA     r+6
                TYA
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$FFFF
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L49
                LDA     #47
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L49
                LDA     #$FFFF
                STA     _fcc_long_hi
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                STZ     _fcc_long_hi
                LDA     #$FFFF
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
                FGX2_FARCALL _llong_arith_put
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
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_xor
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                LDA     _fcc_q2
                STA     r+4
                LDA     _fcc_q3
                STA     r+6
                TYA
                LDA     #$FFFE
                STA     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$FFFF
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L50
                LDA     #48
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L50
                LDA     #$FFFF
                STA     _fcc_long_hi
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                STZ     _fcc_long_hi
                LDA     #$FFFF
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
                FGX2_FARCALL _llong_arith_put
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
                FGX2_FARCALL _fcc_ll_com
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
                LDA     #$FFFE
                STA     _fcc_long_hi
                LDA     #$FFFF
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L51
                LDA     #49
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L51
                LDA     #$FFFF
                STA     _fcc_long_hi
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                STZ     _fcc_long_hi
                LDA     #$FFFF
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
                FGX2_FARCALL _llong_arith_put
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
                FGX2_FARCALL _fcc_ll_neg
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
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                LDA     #$FFFE
                STA     _fcc_long_hi
                LDA     #$FFFF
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L52
                LDA     #50
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L52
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #1
                STA     n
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
                LDA     n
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
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                LDA     _fcc_q2
                STA     r+4
                LDA     _fcc_q3
                STA     r+6
                TYA
                LDA     #$1357
                STA     _fcc_long_hi
                LDA     #$9BDE
                PEI     _fcc_long_hi
                PHA
                LDA     #$0246
                STA     _fcc_long_hi
                LDA     #$8ACF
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L53
                LDA     #51
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L53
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #1
                STA     n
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
                LDA     n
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
                FGX2_FARCALL _fcc_ll_shr
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                LDA     _fcc_q2
                STA     r+4
                LDA     _fcc_q3
                STA     r+6
                TYA
                LDA     #$C4D5
                STA     _fcc_long_hi
                LDA     #$E6F7
                PEI     _fcc_long_hi
                PHA
                LDA     #$0091
                STA     _fcc_long_hi
                LDA     #$A2B3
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L54
                LDA     #52
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L54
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
                LDA     #ua
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #1
                STA     n
                LDA     ua+6
                STA     _fcc_q3
                LDA     ua+4
                STA     _fcc_q2
                LDA     ua+2
                STA     _fcc_long_hi
                LDA     ua
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     n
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
                STA     u
                TAY
                LDA     _fcc_long_hi
                STA     u+2
                LDA     _fcc_q2
                STA     u+4
                LDA     _fcc_q3
                STA     u+6
                TYA
                LDA     #$C4D5
                STA     _fcc_long_hi
                LDA     #$E6F7
                PEI     _fcc_long_hi
                PHA
                LDA     #$0091
                STA     _fcc_long_hi
                LDA     #$A2B3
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
                FGX2_FARCALL _llong_arith_uis
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L55
                LDA     #53
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L55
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #15
                STA     n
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
                LDA     n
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
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                LDA     _fcc_q2
                STA     r+4
                LDA     _fcc_q3
                STA     r+6
                TYA
                LDA     #$E6F7
                STA     _fcc_long_hi
                LDA     #$8000
                PEI     _fcc_long_hi
                PHA
                LDA     #$A2B3
                STA     _fcc_long_hi
                LDA     #$C4D5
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L56
                LDA     #54
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L56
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #15
                STA     n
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
                LDA     n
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
                FGX2_FARCALL _fcc_ll_shr
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                LDA     _fcc_q2
                STA     r+4
                LDA     _fcc_q3
                STA     r+6
                TYA
                LDA     #$8ACF
                STA     _fcc_long_hi
                LDA     #$1357
                PEI     _fcc_long_hi
                PHA
                STZ     _fcc_long_hi
                LDA     #$0246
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L57
                LDA     #55
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L57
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
                LDA     #ua
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #15
                STA     n
                LDA     ua+6
                STA     _fcc_q3
                LDA     ua+4
                STA     _fcc_q2
                LDA     ua+2
                STA     _fcc_long_hi
                LDA     ua
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     n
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
                STA     u
                TAY
                LDA     _fcc_long_hi
                STA     u+2
                LDA     _fcc_q2
                STA     u+4
                LDA     _fcc_q3
                STA     u+6
                TYA
                LDA     #$8ACF
                STA     _fcc_long_hi
                LDA     #$1357
                PEI     _fcc_long_hi
                PHA
                STZ     _fcc_long_hi
                LDA     #$0246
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
                FGX2_FARCALL _llong_arith_uis
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L58
                LDA     #56
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L58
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #16
                STA     n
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
                LDA     n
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
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                LDA     _fcc_q2
                STA     r+4
                LDA     _fcc_q3
                STA     r+6
                TYA
                LDA     #$CDEF
                STA     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                LDA     #$4567
                STA     _fcc_long_hi
                LDA     #$89AB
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L59
                LDA     #57
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L59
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #16
                STA     n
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
                LDA     n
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
                FGX2_FARCALL _fcc_ll_shr
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                LDA     _fcc_q2
                STA     r+4
                LDA     _fcc_q3
                STA     r+6
                TYA
                LDA     #$4567
                STA     _fcc_long_hi
                LDA     #$89AB
                PEI     _fcc_long_hi
                PHA
                STZ     _fcc_long_hi
                LDA     #$0123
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L60
                LDA     #58
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L60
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
                LDA     #ua
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #16
                STA     n
                LDA     ua+6
                STA     _fcc_q3
                LDA     ua+4
                STA     _fcc_q2
                LDA     ua+2
                STA     _fcc_long_hi
                LDA     ua
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     n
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
                STA     u
                TAY
                LDA     _fcc_long_hi
                STA     u+2
                LDA     _fcc_q2
                STA     u+4
                LDA     _fcc_q3
                STA     u+6
                TYA
                LDA     #$4567
                STA     _fcc_long_hi
                LDA     #$89AB
                PEI     _fcc_long_hi
                PHA
                STZ     _fcc_long_hi
                LDA     #$0123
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
                FGX2_FARCALL _llong_arith_uis
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L61
                LDA     #59
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L61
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #17
                STA     n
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
                LDA     n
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
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                LDA     _fcc_q2
                STA     r+4
                LDA     _fcc_q3
                STA     r+6
                TYA
                LDA     #$9BDE
                STA     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                LDA     #$8ACF
                STA     _fcc_long_hi
                LDA     #$1357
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L62
                LDA     #60
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L62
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #17
                STA     n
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
                LDA     n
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
                FGX2_FARCALL _fcc_ll_shr
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                LDA     _fcc_q2
                STA     r+4
                LDA     _fcc_q3
                STA     r+6
                TYA
                LDA     #$A2B3
                STA     _fcc_long_hi
                LDA     #$C4D5
                PEI     _fcc_long_hi
                PHA
                STZ     _fcc_long_hi
                LDA     #$0091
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L63
                LDA     #61
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L63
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
                LDA     #ua
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #17
                STA     n
                LDA     ua+6
                STA     _fcc_q3
                LDA     ua+4
                STA     _fcc_q2
                LDA     ua+2
                STA     _fcc_long_hi
                LDA     ua
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     n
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
                STA     u
                TAY
                LDA     _fcc_long_hi
                STA     u+2
                LDA     _fcc_q2
                STA     u+4
                LDA     _fcc_q3
                STA     u+6
                TYA
                LDA     #$A2B3
                STA     _fcc_long_hi
                LDA     #$C4D5
                PEI     _fcc_long_hi
                PHA
                STZ     _fcc_long_hi
                LDA     #$0091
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
                FGX2_FARCALL _llong_arith_uis
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L64
                LDA     #62
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L64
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #31
                STA     n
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
                LDA     n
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
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                LDA     _fcc_q2
                STA     r+4
                LDA     _fcc_q3
                STA     r+6
                TYA
                LDA     #$8000
                STA     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                LDA     #$C4D5
                STA     _fcc_long_hi
                LDA     #$E6F7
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L65
                LDA     #63
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L65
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #31
                STA     n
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
                LDA     n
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
                FGX2_FARCALL _fcc_ll_shr
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                LDA     _fcc_q2
                STA     r+4
                LDA     _fcc_q3
                STA     r+6
                TYA
                LDA     #$0246
                STA     _fcc_long_hi
                LDA     #$8ACF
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L66
                LDA     #64
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L66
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
                LDA     #ua
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #31
                STA     n
                LDA     ua+6
                STA     _fcc_q3
                LDA     ua+4
                STA     _fcc_q2
                LDA     ua+2
                STA     _fcc_long_hi
                LDA     ua
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     n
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
                STA     u
                TAY
                LDA     _fcc_long_hi
                STA     u+2
                LDA     _fcc_q2
                STA     u+4
                LDA     _fcc_q3
                STA     u+6
                TYA
                LDA     #$0246
                STA     _fcc_long_hi
                LDA     #$8ACF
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
                FGX2_FARCALL _llong_arith_uis
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L67
                LDA     #65
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L67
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #32
                STA     n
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
                LDA     n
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
                LDA     #$89AB
                STA     _fcc_long_hi
                LDA     #$CDEF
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L68
                LDA     #66
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L68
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #32
                STA     n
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
                LDA     n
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
                FGX2_FARCALL _fcc_ll_shr
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                LDA     _fcc_q2
                STA     r+4
                LDA     _fcc_q3
                STA     r+6
                TYA
                LDA     #$0123
                STA     _fcc_long_hi
                LDA     #$4567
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L69
                LDA     #67
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L69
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
                LDA     #ua
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #32
                STA     n
                LDA     ua+6
                STA     _fcc_q3
                LDA     ua+4
                STA     _fcc_q2
                LDA     ua+2
                STA     _fcc_long_hi
                LDA     ua
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     n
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
                STA     u
                TAY
                LDA     _fcc_long_hi
                STA     u+2
                LDA     _fcc_q2
                STA     u+4
                LDA     _fcc_q3
                STA     u+6
                TYA
                LDA     #$0123
                STA     _fcc_long_hi
                LDA     #$4567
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
                FGX2_FARCALL _llong_arith_uis
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L70
                LDA     #68
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L70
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #33
                STA     n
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
                LDA     n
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
                LDA     #$1357
                STA     _fcc_long_hi
                LDA     #$9BDE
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L71
                LDA     #69
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L71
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #33
                STA     n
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
                LDA     n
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
                FGX2_FARCALL _fcc_ll_shr
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                LDA     _fcc_q2
                STA     r+4
                LDA     _fcc_q3
                STA     r+6
                TYA
                LDA     #$0091
                STA     _fcc_long_hi
                LDA     #$A2B3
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L72
                LDA     #70
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L72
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
                LDA     #ua
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #33
                STA     n
                LDA     ua+6
                STA     _fcc_q3
                LDA     ua+4
                STA     _fcc_q2
                LDA     ua+2
                STA     _fcc_long_hi
                LDA     ua
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     n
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
                STA     u
                TAY
                LDA     _fcc_long_hi
                STA     u+2
                LDA     _fcc_q2
                STA     u+4
                LDA     _fcc_q3
                STA     u+6
                TYA
                LDA     #$0091
                STA     _fcc_long_hi
                LDA     #$A2B3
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
                FGX2_FARCALL _llong_arith_uis
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L73
                LDA     #71
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L73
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #47
                STA     n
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
                LDA     n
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
                LDA     #$E6F7
                STA     _fcc_long_hi
                LDA     #$8000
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L74
                LDA     #72
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L74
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #47
                STA     n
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
                LDA     n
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
                FGX2_FARCALL _fcc_ll_shr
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
                LDA     #$0246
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L75
                LDA     #73
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L75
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
                LDA     #ua
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #47
                STA     n
                LDA     ua+6
                STA     _fcc_q3
                LDA     ua+4
                STA     _fcc_q2
                LDA     ua+2
                STA     _fcc_long_hi
                LDA     ua
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     n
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
                STA     u
                TAY
                LDA     _fcc_long_hi
                STA     u+2
                LDA     _fcc_q2
                STA     u+4
                LDA     _fcc_q3
                STA     u+6
                TYA
                STZ     _fcc_long_hi
                LDA     #$0246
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
                FGX2_FARCALL _llong_arith_uis
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L76
                LDA     #74
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L76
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #48
                STA     n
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
                LDA     n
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
                LDA     #$CDEF
                STA     _fcc_long_hi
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L77
                LDA     #75
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L77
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #48
                STA     n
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
                LDA     n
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
                FGX2_FARCALL _fcc_ll_shr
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
                LDA     #$0123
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L78
                LDA     #76
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L78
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
                LDA     #ua
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #48
                STA     n
                LDA     ua+6
                STA     _fcc_q3
                LDA     ua+4
                STA     _fcc_q2
                LDA     ua+2
                STA     _fcc_long_hi
                LDA     ua
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     n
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
                STA     u
                TAY
                LDA     _fcc_long_hi
                STA     u+2
                LDA     _fcc_q2
                STA     u+4
                LDA     _fcc_q3
                STA     u+6
                TYA
                STZ     _fcc_long_hi
                LDA     #$0123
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
                FGX2_FARCALL _llong_arith_uis
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L79
                LDA     #77
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L79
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #63
                STA     n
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
                LDA     n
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
                LDA     #$8000
                STA     _fcc_long_hi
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L80
                LDA     #78
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L80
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #63
                STA     n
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
                LDA     n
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
                FGX2_FARCALL _fcc_ll_shr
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L81
                LDA     #79
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L81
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
                LDA     #ua
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #63
                STA     n
                LDA     ua+6
                STA     _fcc_q3
                LDA     ua+4
                STA     _fcc_q2
                LDA     ua+2
                STA     _fcc_long_hi
                LDA     ua
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     n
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
                STA     u
                TAY
                LDA     _fcc_long_hi
                STA     u+2
                LDA     _fcc_q2
                STA     u+4
                LDA     _fcc_q3
                STA     u+6
                TYA
                STZ     _fcc_long_hi
                LDA     #$0000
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
                FGX2_FARCALL _llong_arith_uis
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L82
                LDA     #80
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L82
                STZ     _fcc_long_hi
                LDA     #$0001
                PEI     _fcc_long_hi
                PHA
                LDA     #$8000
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #1
                STA     n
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
                LDA     n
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
                LDA     #$0002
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L83
                LDA     #81
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L83
                STZ     _fcc_long_hi
                LDA     #$0001
                PEI     _fcc_long_hi
                PHA
                LDA     #$8000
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #1
                STA     n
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
                LDA     n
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
                FGX2_FARCALL _fcc_ll_shr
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
                LDA     #$C000
                STA     _fcc_long_hi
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L84
                LDA     #82
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L84
                STZ     _fcc_long_hi
                LDA     #$0001
                PEI     _fcc_long_hi
                PHA
                LDA     #$8000
                STA     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #ua
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #1
                STA     n
                LDA     ua+6
                STA     _fcc_q3
                LDA     ua+4
                STA     _fcc_q2
                LDA     ua+2
                STA     _fcc_long_hi
                LDA     ua
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     n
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
                STA     u
                TAY
                LDA     _fcc_long_hi
                STA     u+2
                LDA     _fcc_q2
                STA     u+4
                LDA     _fcc_q3
                STA     u+6
                TYA
                STZ     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                LDA     #$4000
                STA     _fcc_long_hi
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
                FGX2_FARCALL _llong_arith_uis
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L85
                LDA     #83
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L85
                STZ     _fcc_long_hi
                LDA     #$0001
                PEI     _fcc_long_hi
                PHA
                LDA     #$8000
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #15
                STA     n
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
                LDA     n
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
                LDA     #$8000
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L86
                LDA     #84
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L86
                STZ     _fcc_long_hi
                LDA     #$0001
                PEI     _fcc_long_hi
                PHA
                LDA     #$8000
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #15
                STA     n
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
                LDA     n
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
                FGX2_FARCALL _fcc_ll_shr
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
                LDA     #$FFFF
                STA     _fcc_long_hi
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L87
                LDA     #85
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L87
                STZ     _fcc_long_hi
                LDA     #$0001
                PEI     _fcc_long_hi
                PHA
                LDA     #$8000
                STA     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #ua
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #15
                STA     n
                LDA     ua+6
                STA     _fcc_q3
                LDA     ua+4
                STA     _fcc_q2
                LDA     ua+2
                STA     _fcc_long_hi
                LDA     ua
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     n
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
                STA     u
                TAY
                LDA     _fcc_long_hi
                STA     u+2
                LDA     _fcc_q2
                STA     u+4
                LDA     _fcc_q3
                STA     u+6
                TYA
                STZ     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                LDA     #$0001
                STA     _fcc_long_hi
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
                FGX2_FARCALL _llong_arith_uis
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L88
                LDA     #86
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L88
                STZ     _fcc_long_hi
                LDA     #$0001
                PEI     _fcc_long_hi
                PHA
                LDA     #$8000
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #16
                STA     n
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
                LDA     n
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L89
                LDA     #87
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L89
                STZ     _fcc_long_hi
                LDA     #$0001
                PEI     _fcc_long_hi
                PHA
                LDA     #$8000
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #16
                STA     n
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
                LDA     n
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
                FGX2_FARCALL _fcc_ll_shr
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
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$8000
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L90
                LDA     #88
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L90
                STZ     _fcc_long_hi
                LDA     #$0001
                PEI     _fcc_long_hi
                PHA
                LDA     #$8000
                STA     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #ua
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #16
                STA     n
                LDA     ua+6
                STA     _fcc_q3
                LDA     ua+4
                STA     _fcc_q2
                LDA     ua+2
                STA     _fcc_long_hi
                LDA     ua
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     n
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
                STA     u
                TAY
                LDA     _fcc_long_hi
                STA     u+2
                LDA     _fcc_q2
                STA     u+4
                LDA     _fcc_q3
                STA     u+6
                TYA
                STZ     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                STZ     _fcc_long_hi
                LDA     #$8000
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
                FGX2_FARCALL _llong_arith_uis
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L91
                LDA     #89
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L91
                STZ     _fcc_long_hi
                LDA     #$0001
                PEI     _fcc_long_hi
                PHA
                LDA     #$8000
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #17
                STA     n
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
                LDA     n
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
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                LDA     _fcc_q2
                STA     r+4
                LDA     _fcc_q3
                STA     r+6
                TYA
                LDA     #$0002
                STA     _fcc_long_hi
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L92
                LDA     #90
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L92
                STZ     _fcc_long_hi
                LDA     #$0001
                PEI     _fcc_long_hi
                PHA
                LDA     #$8000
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #17
                STA     n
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
                LDA     n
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
                FGX2_FARCALL _fcc_ll_shr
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
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$C000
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L93
                LDA     #91
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L93
                STZ     _fcc_long_hi
                LDA     #$0001
                PEI     _fcc_long_hi
                PHA
                LDA     #$8000
                STA     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #ua
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #17
                STA     n
                LDA     ua+6
                STA     _fcc_q3
                LDA     ua+4
                STA     _fcc_q2
                LDA     ua+2
                STA     _fcc_long_hi
                LDA     ua
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     n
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
                STA     u
                TAY
                LDA     _fcc_long_hi
                STA     u+2
                LDA     _fcc_q2
                STA     u+4
                LDA     _fcc_q3
                STA     u+6
                TYA
                STZ     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                STZ     _fcc_long_hi
                LDA     #$4000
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
                FGX2_FARCALL _llong_arith_uis
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L94
                LDA     #92
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L94
                STZ     _fcc_long_hi
                LDA     #$0001
                PEI     _fcc_long_hi
                PHA
                LDA     #$8000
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #31
                STA     n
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
                LDA     n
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
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                LDA     _fcc_q2
                STA     r+4
                LDA     _fcc_q3
                STA     r+6
                TYA
                LDA     #$8000
                STA     _fcc_long_hi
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L95
                LDA     #93
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L95
                STZ     _fcc_long_hi
                LDA     #$0001
                PEI     _fcc_long_hi
                PHA
                LDA     #$8000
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #31
                STA     n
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
                LDA     n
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
                FGX2_FARCALL _fcc_ll_shr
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
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFF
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L96
                LDA     #94
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L96
                STZ     _fcc_long_hi
                LDA     #$0001
                PEI     _fcc_long_hi
                PHA
                LDA     #$8000
                STA     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #ua
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #31
                STA     n
                LDA     ua+6
                STA     _fcc_q3
                LDA     ua+4
                STA     _fcc_q2
                LDA     ua+2
                STA     _fcc_long_hi
                LDA     ua
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     n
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
                STA     u
                TAY
                LDA     _fcc_long_hi
                STA     u+2
                LDA     _fcc_q2
                STA     u+4
                LDA     _fcc_q3
                STA     u+6
                TYA
                STZ     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                STZ     _fcc_long_hi
                LDA     #$0001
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
                FGX2_FARCALL _llong_arith_uis
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L97
                LDA     #95
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L97
                STZ     _fcc_long_hi
                LDA     #$0001
                PEI     _fcc_long_hi
                PHA
                LDA     #$8000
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #32
                STA     n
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
                LDA     n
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L98
                LDA     #96
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L98
                STZ     _fcc_long_hi
                LDA     #$0001
                PEI     _fcc_long_hi
                PHA
                LDA     #$8000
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #32
                STA     n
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
                LDA     n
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
                FGX2_FARCALL _fcc_ll_shr
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                LDA     _fcc_q2
                STA     r+4
                LDA     _fcc_q3
                STA     r+6
                TYA
                LDA     #$8000
                STA     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFF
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L99
                LDA     #97
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L99
                STZ     _fcc_long_hi
                LDA     #$0001
                PEI     _fcc_long_hi
                PHA
                LDA     #$8000
                STA     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #ua
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #32
                STA     n
                LDA     ua+6
                STA     _fcc_q3
                LDA     ua+4
                STA     _fcc_q2
                LDA     ua+2
                STA     _fcc_long_hi
                LDA     ua
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     n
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
                STA     u
                TAY
                LDA     _fcc_long_hi
                STA     u+2
                LDA     _fcc_q2
                STA     u+4
                LDA     _fcc_q3
                STA     u+6
                TYA
                LDA     #$8000
                STA     _fcc_long_hi
                LDA     #$0000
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
                FGX2_FARCALL _llong_arith_uis
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L100
                LDA     #98
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L100
                STZ     _fcc_long_hi
                LDA     #$0001
                PEI     _fcc_long_hi
                PHA
                LDA     #$8000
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #33
                STA     n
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
                LDA     n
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L101
                LDA     #99
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L101
                STZ     _fcc_long_hi
                LDA     #$0001
                PEI     _fcc_long_hi
                PHA
                LDA     #$8000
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #33
                STA     n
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
                LDA     n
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
                FGX2_FARCALL _fcc_ll_shr
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                LDA     _fcc_q2
                STA     r+4
                LDA     _fcc_q3
                STA     r+6
                TYA
                LDA     #$C000
                STA     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFF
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L102
                LDA     #100
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L102
                STZ     _fcc_long_hi
                LDA     #$0001
                PEI     _fcc_long_hi
                PHA
                LDA     #$8000
                STA     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #ua
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #33
                STA     n
                LDA     ua+6
                STA     _fcc_q3
                LDA     ua+4
                STA     _fcc_q2
                LDA     ua+2
                STA     _fcc_long_hi
                LDA     ua
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     n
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
                STA     u
                TAY
                LDA     _fcc_long_hi
                STA     u+2
                LDA     _fcc_q2
                STA     u+4
                LDA     _fcc_q3
                STA     u+6
                TYA
                LDA     #$4000
                STA     _fcc_long_hi
                LDA     #$0000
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
                FGX2_FARCALL _llong_arith_uis
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L103
                LDA     #101
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L103
                STZ     _fcc_long_hi
                LDA     #$0001
                PEI     _fcc_long_hi
                PHA
                LDA     #$8000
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #47
                STA     n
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
                LDA     n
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
                LDA     #$8000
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L104
                LDA     #102
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L104
                STZ     _fcc_long_hi
                LDA     #$0001
                PEI     _fcc_long_hi
                PHA
                LDA     #$8000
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #47
                STA     n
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
                LDA     n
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
                FGX2_FARCALL _fcc_ll_shr
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                LDA     _fcc_q2
                STA     r+4
                LDA     _fcc_q3
                STA     r+6
                TYA
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFF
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L105
                LDA     #103
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L105
                STZ     _fcc_long_hi
                LDA     #$0001
                PEI     _fcc_long_hi
                PHA
                LDA     #$8000
                STA     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #ua
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #47
                STA     n
                LDA     ua+6
                STA     _fcc_q3
                LDA     ua+4
                STA     _fcc_q2
                LDA     ua+2
                STA     _fcc_long_hi
                LDA     ua
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     n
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
                STA     u
                TAY
                LDA     _fcc_long_hi
                STA     u+2
                LDA     _fcc_q2
                STA     u+4
                LDA     _fcc_q3
                STA     u+6
                TYA
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$0000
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
                FGX2_FARCALL _llong_arith_uis
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L106
                LDA     #104
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L106
                STZ     _fcc_long_hi
                LDA     #$0001
                PEI     _fcc_long_hi
                PHA
                LDA     #$8000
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #48
                STA     n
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
                LDA     n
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
                LDA     #$0001
                STA     _fcc_long_hi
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L107
                LDA     #105
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L107
                STZ     _fcc_long_hi
                LDA     #$0001
                PEI     _fcc_long_hi
                PHA
                LDA     #$8000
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #48
                STA     n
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
                LDA     n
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
                FGX2_FARCALL _fcc_ll_shr
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                LDA     _fcc_q2
                STA     r+4
                LDA     _fcc_q3
                STA     r+6
                TYA
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$8000
                PEI     _fcc_long_hi
                PHA
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFF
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L108
                LDA     #106
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L108
                STZ     _fcc_long_hi
                LDA     #$0001
                PEI     _fcc_long_hi
                PHA
                LDA     #$8000
                STA     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #ua
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #48
                STA     n
                LDA     ua+6
                STA     _fcc_q3
                LDA     ua+4
                STA     _fcc_q2
                LDA     ua+2
                STA     _fcc_long_hi
                LDA     ua
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     n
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
                STA     u
                TAY
                LDA     _fcc_long_hi
                STA     u+2
                LDA     _fcc_q2
                STA     u+4
                LDA     _fcc_q3
                STA     u+6
                TYA
                STZ     _fcc_long_hi
                LDA     #$8000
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
                FGX2_FARCALL _llong_arith_uis
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L109
                LDA     #107
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L109
                STZ     _fcc_long_hi
                LDA     #$0001
                PEI     _fcc_long_hi
                PHA
                LDA     #$8000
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #63
                STA     n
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
                LDA     n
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
                LDA     #$8000
                STA     _fcc_long_hi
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L110
                LDA     #108
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L110
                STZ     _fcc_long_hi
                LDA     #$0001
                PEI     _fcc_long_hi
                PHA
                LDA     #$8000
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #63
                STA     n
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
                LDA     n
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
                FGX2_FARCALL _fcc_ll_shr
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                LDA     _fcc_q2
                STA     r+4
                LDA     _fcc_q3
                STA     r+6
                TYA
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFF
                PEI     _fcc_long_hi
                PHA
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFF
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L111
                LDA     #109
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L111
                STZ     _fcc_long_hi
                LDA     #$0001
                PEI     _fcc_long_hi
                PHA
                LDA     #$8000
                STA     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #ua
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #63
                STA     n
                LDA     ua+6
                STA     _fcc_q3
                LDA     ua+4
                STA     _fcc_q2
                LDA     ua+2
                STA     _fcc_long_hi
                LDA     ua
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     n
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
                STA     u
                TAY
                LDA     _fcc_long_hi
                STA     u+2
                LDA     _fcc_q2
                STA     u+4
                LDA     _fcc_q3
                STA     u+6
                TYA
                STZ     _fcc_long_hi
                LDA     #$0001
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
                FGX2_FARCALL _llong_arith_uis
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L112
                LDA     #110
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L112
                STZ     _fcc_long_hi
                LDA     #$0000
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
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
                FGX2_FARCALL _llong_arith_put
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
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_cmps
                BMI     _llong_arith_L113
                LDA     #0
                BRA     _llong_arith_L114
_llong_arith_L113
                LDA     #1
_llong_arith_L114
                STA     i
                CMP     #0
                BEQ     _llong_arith_L115
                LDA     #111
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L115
                STZ     _fcc_long_hi
                LDA     #$0000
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
                LDA     #ua
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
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
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #ub
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     ua+6
                STA     _fcc_q3
                LDA     ua+4
                STA     _fcc_q2
                LDA     ua+2
                STA     _fcc_long_hi
                LDA     ua
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     ub+6
                STA     _fcc_q3
                LDA     ub+4
                STA     _fcc_q2
                LDA     ub+2
                STA     _fcc_long_hi
                LDA     ub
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
                BMI     _llong_arith_L116
                LDA     #0
                BRA     _llong_arith_L117
_llong_arith_L116
                LDA     #1
_llong_arith_L117
                STA     i
                CMP     #0
                BEQ     _llong_arith_L118
                LDA     #112
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L118
                STZ     _fcc_long_hi
                LDA     #$0000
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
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
                FGX2_FARCALL _llong_arith_put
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
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_cmps
                CMP     #1
                BEQ     _llong_arith_L119
                LDA     #0
                BRA     _llong_arith_L120
_llong_arith_L119
                LDA     #1
_llong_arith_L120
                STA     i
                TAX
                CMP     #1
                BEQ     _llong_arith_L121
                LDA     #113
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L121
                STZ     _fcc_long_hi
                LDA     #$0000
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
                LDA     #ua
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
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
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #ub
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     ua+6
                STA     _fcc_q3
                LDA     ua+4
                STA     _fcc_q2
                LDA     ua+2
                STA     _fcc_long_hi
                LDA     ua
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     ub+6
                STA     _fcc_q3
                LDA     ub+4
                STA     _fcc_q2
                LDA     ub+2
                STA     _fcc_long_hi
                LDA     ub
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
                BEQ     _llong_arith_L122
                LDA     #0
                BRA     _llong_arith_L123
_llong_arith_L122
                LDA     #1
_llong_arith_L123
                STA     i
                TAX
                CMP     #1
                BEQ     _llong_arith_L124
                LDA     #114
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L124
                STZ     _fcc_long_hi
                LDA     #$0000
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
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
                FGX2_FARCALL _llong_arith_put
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
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_cmps
                CMP     #1
                BNE     _llong_arith_L125
                LDA     #0
                BRA     _llong_arith_L126
_llong_arith_L125
                LDA     #1
_llong_arith_L126
                STA     i
                CMP     #0
                BEQ     _llong_arith_L127
                LDA     #115
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L127
                STZ     _fcc_long_hi
                LDA     #$0000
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
                LDA     #ua
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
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
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #ub
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     ua+6
                STA     _fcc_q3
                LDA     ua+4
                STA     _fcc_q2
                LDA     ua+2
                STA     _fcc_long_hi
                LDA     ua
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     ub+6
                STA     _fcc_q3
                LDA     ub+4
                STA     _fcc_q2
                LDA     ub+2
                STA     _fcc_long_hi
                LDA     ub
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
                BNE     _llong_arith_L128
                LDA     #0
                BRA     _llong_arith_L129
_llong_arith_L128
                LDA     #1
_llong_arith_L129
                STA     i
                CMP     #0
                BEQ     _llong_arith_L130
                LDA     #116
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L130
                STZ     _fcc_long_hi
                LDA     #$0000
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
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
                FGX2_FARCALL _llong_arith_put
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
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_cmps
                BPL     _llong_arith_L131
                LDA     #0
                BRA     _llong_arith_L132
_llong_arith_L131
                LDA     #1
_llong_arith_L132
                STA     i
                TAX
                CMP     #1
                BEQ     _llong_arith_L133
                LDA     #117
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L133
                STZ     _fcc_long_hi
                LDA     #$0000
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
                LDA     #ua
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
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
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #ub
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     ua+6
                STA     _fcc_q3
                LDA     ua+4
                STA     _fcc_q2
                LDA     ua+2
                STA     _fcc_long_hi
                LDA     ua
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     ub+6
                STA     _fcc_q3
                LDA     ub+4
                STA     _fcc_q2
                LDA     ub+2
                STA     _fcc_long_hi
                LDA     ub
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
                BPL     _llong_arith_L134
                LDA     #0
                BRA     _llong_arith_L135
_llong_arith_L134
                LDA     #1
_llong_arith_L135
                STA     i
                TAX
                CMP     #1
                BEQ     _llong_arith_L136
                LDA     #118
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L136
                STZ     _fcc_long_hi
                LDA     #$0000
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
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
                FGX2_FARCALL _llong_arith_put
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
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_cmps
                BEQ     _llong_arith_L137
                LDA     #0
                BRA     _llong_arith_L138
_llong_arith_L137
                LDA     #1
_llong_arith_L138
                STA     i
                CMP     #0
                BEQ     _llong_arith_L139
                LDA     #119
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L139
                STZ     _fcc_long_hi
                LDA     #$0000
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
                LDA     #ua
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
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
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #ub
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     ua+6
                STA     _fcc_q3
                LDA     ua+4
                STA     _fcc_q2
                LDA     ua+2
                STA     _fcc_long_hi
                LDA     ua
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     ub+6
                STA     _fcc_q3
                LDA     ub+4
                STA     _fcc_q2
                LDA     ub+2
                STA     _fcc_long_hi
                LDA     ub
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
                BEQ     _llong_arith_L140
                LDA     #0
                BRA     _llong_arith_L141
_llong_arith_L140
                LDA     #1
_llong_arith_L141
                STA     i
                CMP     #0
                BEQ     _llong_arith_L142
                LDA     #120
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L142
                STZ     _fcc_long_hi
                LDA     #$0000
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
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
                FGX2_FARCALL _llong_arith_put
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
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_cmps
                BNE     _llong_arith_L143
                LDA     #0
                BRA     _llong_arith_L144
_llong_arith_L143
                LDA     #1
_llong_arith_L144
                STA     i
                TAX
                CMP     #1
                BEQ     _llong_arith_L145
                LDA     #121
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L145
                STZ     _fcc_long_hi
                LDA     #$0000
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
                LDA     #ua
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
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
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #ub
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     ua+6
                STA     _fcc_q3
                LDA     ua+4
                STA     _fcc_q2
                LDA     ua+2
                STA     _fcc_long_hi
                LDA     ua
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     ub+6
                STA     _fcc_q3
                LDA     ub+4
                STA     _fcc_q2
                LDA     ub+2
                STA     _fcc_long_hi
                LDA     ub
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
                BNE     _llong_arith_L146
                LDA     #0
                BRA     _llong_arith_L147
_llong_arith_L146
                LDA     #1
_llong_arith_L147
                STA     i
                TAX
                CMP     #1
                BEQ     _llong_arith_L148
                LDA     #122
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L148
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFF
                PEI     _fcc_long_hi
                PHA
                LDA     #$FFFF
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
                FGX2_FARCALL _llong_arith_put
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
                FGX2_FARCALL _llong_arith_put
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
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_cmps
                BMI     _llong_arith_L149
                LDA     #0
                BRA     _llong_arith_L150
_llong_arith_L149
                LDA     #1
_llong_arith_L150
                STA     i
                TAX
                CMP     #1
                BEQ     _llong_arith_L151
                LDA     #123
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L151
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFF
                PEI     _fcc_long_hi
                PHA
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFF
                PEI     _fcc_long_hi
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #ua
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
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
                LDA     #ub
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     ua+6
                STA     _fcc_q3
                LDA     ua+4
                STA     _fcc_q2
                LDA     ua+2
                STA     _fcc_long_hi
                LDA     ua
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     ub+6
                STA     _fcc_q3
                LDA     ub+4
                STA     _fcc_q2
                LDA     ub+2
                STA     _fcc_long_hi
                LDA     ub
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
                BMI     _llong_arith_L152
                LDA     #0
                BRA     _llong_arith_L153
_llong_arith_L152
                LDA     #1
_llong_arith_L153
                STA     i
                CMP     #0
                BEQ     _llong_arith_L154
                LDA     #124
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L154
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFF
                PEI     _fcc_long_hi
                PHA
                LDA     #$FFFF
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
                FGX2_FARCALL _llong_arith_put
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
                FGX2_FARCALL _llong_arith_put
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
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_cmps
                CMP     #1
                BEQ     _llong_arith_L155
                LDA     #0
                BRA     _llong_arith_L156
_llong_arith_L155
                LDA     #1
_llong_arith_L156
                STA     i
                CMP     #0
                BEQ     _llong_arith_L157
                LDA     #125
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L157
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFF
                PEI     _fcc_long_hi
                PHA
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFF
                PEI     _fcc_long_hi
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #ua
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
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
                LDA     #ub
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     ua+6
                STA     _fcc_q3
                LDA     ua+4
                STA     _fcc_q2
                LDA     ua+2
                STA     _fcc_long_hi
                LDA     ua
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     ub+6
                STA     _fcc_q3
                LDA     ub+4
                STA     _fcc_q2
                LDA     ub+2
                STA     _fcc_long_hi
                LDA     ub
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
                BEQ     _llong_arith_L158
                LDA     #0
                BRA     _llong_arith_L159
_llong_arith_L158
                LDA     #1
_llong_arith_L159
                STA     i
                TAX
                CMP     #1
                BEQ     _llong_arith_L160
                LDA     #126
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L160
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFF
                PEI     _fcc_long_hi
                PHA
                LDA     #$FFFF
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
                FGX2_FARCALL _llong_arith_put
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
                FGX2_FARCALL _llong_arith_put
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
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_cmps
                CMP     #1
                BNE     _llong_arith_L161
                LDA     #0
                BRA     _llong_arith_L162
_llong_arith_L161
                LDA     #1
_llong_arith_L162
                STA     i
                TAX
                CMP     #1
                BEQ     _llong_arith_L163
                LDA     #127
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L163
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFF
                PEI     _fcc_long_hi
                PHA
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFF
                PEI     _fcc_long_hi
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #ua
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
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
                LDA     #ub
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     ua+6
                STA     _fcc_q3
                LDA     ua+4
                STA     _fcc_q2
                LDA     ua+2
                STA     _fcc_long_hi
                LDA     ua
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     ub+6
                STA     _fcc_q3
                LDA     ub+4
                STA     _fcc_q2
                LDA     ub+2
                STA     _fcc_long_hi
                LDA     ub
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
                BNE     _llong_arith_L164
                LDA     #0
                BRA     _llong_arith_L165
_llong_arith_L164
                LDA     #1
_llong_arith_L165
                STA     i
                CMP     #0
                BEQ     _llong_arith_L166
                LDA     #128
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L166
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFF
                PEI     _fcc_long_hi
                PHA
                LDA     #$FFFF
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
                FGX2_FARCALL _llong_arith_put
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
                FGX2_FARCALL _llong_arith_put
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
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_cmps
                BPL     _llong_arith_L167
                LDA     #0
                BRA     _llong_arith_L168
_llong_arith_L167
                LDA     #1
_llong_arith_L168
                STA     i
                CMP     #0
                BEQ     _llong_arith_L169
                LDA     #129
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L169
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFF
                PEI     _fcc_long_hi
                PHA
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFF
                PEI     _fcc_long_hi
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #ua
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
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
                LDA     #ub
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     ua+6
                STA     _fcc_q3
                LDA     ua+4
                STA     _fcc_q2
                LDA     ua+2
                STA     _fcc_long_hi
                LDA     ua
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     ub+6
                STA     _fcc_q3
                LDA     ub+4
                STA     _fcc_q2
                LDA     ub+2
                STA     _fcc_long_hi
                LDA     ub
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
                BPL     _llong_arith_L170
                LDA     #0
                BRA     _llong_arith_L171
_llong_arith_L170
                LDA     #1
_llong_arith_L171
                STA     i
                TAX
                CMP     #1
                BEQ     _llong_arith_L172
                LDA     #130
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L172
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFF
                PEI     _fcc_long_hi
                PHA
                LDA     #$FFFF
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
                FGX2_FARCALL _llong_arith_put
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
                FGX2_FARCALL _llong_arith_put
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
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_cmps
                BEQ     _llong_arith_L173
                LDA     #0
                BRA     _llong_arith_L174
_llong_arith_L173
                LDA     #1
_llong_arith_L174
                STA     i
                CMP     #0
                BEQ     _llong_arith_L175
                LDA     #131
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L175
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFF
                PEI     _fcc_long_hi
                PHA
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFF
                PEI     _fcc_long_hi
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #ua
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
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
                LDA     #ub
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     ua+6
                STA     _fcc_q3
                LDA     ua+4
                STA     _fcc_q2
                LDA     ua+2
                STA     _fcc_long_hi
                LDA     ua
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     ub+6
                STA     _fcc_q3
                LDA     ub+4
                STA     _fcc_q2
                LDA     ub+2
                STA     _fcc_long_hi
                LDA     ub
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
                BEQ     _llong_arith_L176
                LDA     #0
                BRA     _llong_arith_L177
_llong_arith_L176
                LDA     #1
_llong_arith_L177
                STA     i
                CMP     #0
                BEQ     _llong_arith_L178
                LDA     #132
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L178
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFF
                PEI     _fcc_long_hi
                PHA
                LDA     #$FFFF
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
                FGX2_FARCALL _llong_arith_put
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
                FGX2_FARCALL _llong_arith_put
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
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_cmps
                BNE     _llong_arith_L179
                LDA     #0
                BRA     _llong_arith_L180
_llong_arith_L179
                LDA     #1
_llong_arith_L180
                STA     i
                TAX
                CMP     #1
                BEQ     _llong_arith_L181
                LDA     #133
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L181
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFF
                PEI     _fcc_long_hi
                PHA
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFF
                PEI     _fcc_long_hi
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #ua
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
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
                LDA     #ub
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     ua+6
                STA     _fcc_q3
                LDA     ua+4
                STA     _fcc_q2
                LDA     ua+2
                STA     _fcc_long_hi
                LDA     ua
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     ub+6
                STA     _fcc_q3
                LDA     ub+4
                STA     _fcc_q2
                LDA     ub+2
                STA     _fcc_long_hi
                LDA     ub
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
                BNE     _llong_arith_L182
                LDA     #0
                BRA     _llong_arith_L183
_llong_arith_L182
                LDA     #1
_llong_arith_L183
                STA     i
                TAX
                CMP     #1
                BEQ     _llong_arith_L184
                LDA     #134
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L184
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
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
                LDA     #b
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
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
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_cmps
                BMI     _llong_arith_L185
                LDA     #0
                BRA     _llong_arith_L186
_llong_arith_L185
                LDA     #1
_llong_arith_L186
                STA     i
                CMP     #0
                BEQ     _llong_arith_L187
                LDA     #135
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L187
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
                LDA     #ua
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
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
                LDA     #ub
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     ua+6
                STA     _fcc_q3
                LDA     ua+4
                STA     _fcc_q2
                LDA     ua+2
                STA     _fcc_long_hi
                LDA     ua
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     ub+6
                STA     _fcc_q3
                LDA     ub+4
                STA     _fcc_q2
                LDA     ub+2
                STA     _fcc_long_hi
                LDA     ub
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
                BMI     _llong_arith_L188
                LDA     #0
                BRA     _llong_arith_L189
_llong_arith_L188
                LDA     #1
_llong_arith_L189
                STA     i
                CMP     #0
                BEQ     _llong_arith_L190
                LDA     #136
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L190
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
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
                LDA     #b
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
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
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_cmps
                CMP     #1
                BEQ     _llong_arith_L191
                LDA     #0
                BRA     _llong_arith_L192
_llong_arith_L191
                LDA     #1
_llong_arith_L192
                STA     i
                CMP     #0
                BEQ     _llong_arith_L193
                LDA     #137
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L193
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
                LDA     #ua
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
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
                LDA     #ub
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     ua+6
                STA     _fcc_q3
                LDA     ua+4
                STA     _fcc_q2
                LDA     ua+2
                STA     _fcc_long_hi
                LDA     ua
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     ub+6
                STA     _fcc_q3
                LDA     ub+4
                STA     _fcc_q2
                LDA     ub+2
                STA     _fcc_long_hi
                LDA     ub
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
                BEQ     _llong_arith_L194
                LDA     #0
                BRA     _llong_arith_L195
_llong_arith_L194
                LDA     #1
_llong_arith_L195
                STA     i
                CMP     #0
                BEQ     _llong_arith_L196
                LDA     #138
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L196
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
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
                LDA     #b
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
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
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_cmps
                CMP     #1
                BNE     _llong_arith_L197
                LDA     #0
                BRA     _llong_arith_L198
_llong_arith_L197
                LDA     #1
_llong_arith_L198
                STA     i
                TAX
                CMP     #1
                BEQ     _llong_arith_L199
                LDA     #139
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L199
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
                LDA     #ua
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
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
                LDA     #ub
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     ua+6
                STA     _fcc_q3
                LDA     ua+4
                STA     _fcc_q2
                LDA     ua+2
                STA     _fcc_long_hi
                LDA     ua
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     ub+6
                STA     _fcc_q3
                LDA     ub+4
                STA     _fcc_q2
                LDA     ub+2
                STA     _fcc_long_hi
                LDA     ub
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
                BNE     _llong_arith_L200
                LDA     #0
                BRA     _llong_arith_L201
_llong_arith_L200
                LDA     #1
_llong_arith_L201
                STA     i
                TAX
                CMP     #1
                BEQ     _llong_arith_L202
                LDA     #140
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L202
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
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
                LDA     #b
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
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
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_cmps
                BPL     _llong_arith_L203
                LDA     #0
                BRA     _llong_arith_L204
_llong_arith_L203
                LDA     #1
_llong_arith_L204
                STA     i
                TAX
                CMP     #1
                BEQ     _llong_arith_L205
                LDA     #141
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L205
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
                LDA     #ua
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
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
                LDA     #ub
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     ua+6
                STA     _fcc_q3
                LDA     ua+4
                STA     _fcc_q2
                LDA     ua+2
                STA     _fcc_long_hi
                LDA     ua
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     ub+6
                STA     _fcc_q3
                LDA     ub+4
                STA     _fcc_q2
                LDA     ub+2
                STA     _fcc_long_hi
                LDA     ub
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
                BPL     _llong_arith_L206
                LDA     #0
                BRA     _llong_arith_L207
_llong_arith_L206
                LDA     #1
_llong_arith_L207
                STA     i
                TAX
                CMP     #1
                BEQ     _llong_arith_L208
                LDA     #142
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L208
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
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
                LDA     #b
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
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
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_cmps
                BEQ     _llong_arith_L209
                LDA     #0
                BRA     _llong_arith_L210
_llong_arith_L209
                LDA     #1
_llong_arith_L210
                STA     i
                TAX
                CMP     #1
                BEQ     _llong_arith_L211
                LDA     #143
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L211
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
                LDA     #ua
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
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
                LDA     #ub
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     ua+6
                STA     _fcc_q3
                LDA     ua+4
                STA     _fcc_q2
                LDA     ua+2
                STA     _fcc_long_hi
                LDA     ua
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     ub+6
                STA     _fcc_q3
                LDA     ub+4
                STA     _fcc_q2
                LDA     ub+2
                STA     _fcc_long_hi
                LDA     ub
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
                BEQ     _llong_arith_L212
                LDA     #0
                BRA     _llong_arith_L213
_llong_arith_L212
                LDA     #1
_llong_arith_L213
                STA     i
                TAX
                CMP     #1
                BEQ     _llong_arith_L214
                LDA     #144
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L214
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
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
                LDA     #b
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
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
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_cmps
                BNE     _llong_arith_L215
                LDA     #0
                BRA     _llong_arith_L216
_llong_arith_L215
                LDA     #1
_llong_arith_L216
                STA     i
                CMP     #0
                BEQ     _llong_arith_L217
                LDA     #145
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L217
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
                LDA     #ua
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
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
                LDA     #ub
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     ua+6
                STA     _fcc_q3
                LDA     ua+4
                STA     _fcc_q2
                LDA     ua+2
                STA     _fcc_long_hi
                LDA     ua
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     ub+6
                STA     _fcc_q3
                LDA     ub+4
                STA     _fcc_q2
                LDA     ub+2
                STA     _fcc_long_hi
                LDA     ub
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
                BNE     _llong_arith_L218
                LDA     #0
                BRA     _llong_arith_L219
_llong_arith_L218
                LDA     #1
_llong_arith_L219
                STA     i
                CMP     #0
                BEQ     _llong_arith_L220
                LDA     #146
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L220
                STZ     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                LDA     #$8000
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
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
                LDA     #b
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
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
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_cmps
                BMI     _llong_arith_L221
                LDA     #0
                BRA     _llong_arith_L222
_llong_arith_L221
                LDA     #1
_llong_arith_L222
                STA     i
                TAX
                CMP     #1
                BEQ     _llong_arith_L223
                LDA     #147
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L223
                STZ     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                LDA     #$8000
                STA     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #ua
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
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
                LDA     #ub
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     ua+6
                STA     _fcc_q3
                LDA     ua+4
                STA     _fcc_q2
                LDA     ua+2
                STA     _fcc_long_hi
                LDA     ua
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     ub+6
                STA     _fcc_q3
                LDA     ub+4
                STA     _fcc_q2
                LDA     ub+2
                STA     _fcc_long_hi
                LDA     ub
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
                BMI     _llong_arith_L224
                LDA     #0
                BRA     _llong_arith_L225
_llong_arith_L224
                LDA     #1
_llong_arith_L225
                STA     i
                CMP     #0
                BEQ     _llong_arith_L226
                LDA     #148
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L226
                STZ     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                LDA     #$8000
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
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
                LDA     #b
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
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
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_cmps
                CMP     #1
                BEQ     _llong_arith_L227
                LDA     #0
                BRA     _llong_arith_L228
_llong_arith_L227
                LDA     #1
_llong_arith_L228
                STA     i
                CMP     #0
                BEQ     _llong_arith_L229
                LDA     #149
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L229
                STZ     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                LDA     #$8000
                STA     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #ua
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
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
                LDA     #ub
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     ua+6
                STA     _fcc_q3
                LDA     ua+4
                STA     _fcc_q2
                LDA     ua+2
                STA     _fcc_long_hi
                LDA     ua
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     ub+6
                STA     _fcc_q3
                LDA     ub+4
                STA     _fcc_q2
                LDA     ub+2
                STA     _fcc_long_hi
                LDA     ub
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
                BEQ     _llong_arith_L230
                LDA     #0
                BRA     _llong_arith_L231
_llong_arith_L230
                LDA     #1
_llong_arith_L231
                STA     i
                TAX
                CMP     #1
                BEQ     _llong_arith_L232
                LDA     #150
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L232
                STZ     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                LDA     #$8000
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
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
                LDA     #b
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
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
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_cmps
                CMP     #1
                BNE     _llong_arith_L233
                LDA     #0
                BRA     _llong_arith_L234
_llong_arith_L233
                LDA     #1
_llong_arith_L234
                STA     i
                TAX
                CMP     #1
                BEQ     _llong_arith_L235
                LDA     #151
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L235
                STZ     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                LDA     #$8000
                STA     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #ua
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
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
                LDA     #ub
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     ua+6
                STA     _fcc_q3
                LDA     ua+4
                STA     _fcc_q2
                LDA     ua+2
                STA     _fcc_long_hi
                LDA     ua
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     ub+6
                STA     _fcc_q3
                LDA     ub+4
                STA     _fcc_q2
                LDA     ub+2
                STA     _fcc_long_hi
                LDA     ub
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
                BNE     _llong_arith_L236
                LDA     #0
                BRA     _llong_arith_L237
_llong_arith_L236
                LDA     #1
_llong_arith_L237
                STA     i
                CMP     #0
                BEQ     _llong_arith_L238
                LDA     #152
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L238
                STZ     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                LDA     #$8000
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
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
                LDA     #b
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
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
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_cmps
                BPL     _llong_arith_L239
                LDA     #0
                BRA     _llong_arith_L240
_llong_arith_L239
                LDA     #1
_llong_arith_L240
                STA     i
                CMP     #0
                BEQ     _llong_arith_L241
                LDA     #153
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L241
                STZ     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                LDA     #$8000
                STA     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #ua
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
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
                LDA     #ub
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     ua+6
                STA     _fcc_q3
                LDA     ua+4
                STA     _fcc_q2
                LDA     ua+2
                STA     _fcc_long_hi
                LDA     ua
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     ub+6
                STA     _fcc_q3
                LDA     ub+4
                STA     _fcc_q2
                LDA     ub+2
                STA     _fcc_long_hi
                LDA     ub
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
                BPL     _llong_arith_L242
                LDA     #0
                BRA     _llong_arith_L243
_llong_arith_L242
                LDA     #1
_llong_arith_L243
                STA     i
                TAX
                CMP     #1
                BEQ     _llong_arith_L244
                LDA     #154
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L244
                STZ     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                LDA     #$8000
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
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
                LDA     #b
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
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
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_cmps
                BEQ     _llong_arith_L245
                LDA     #0
                BRA     _llong_arith_L246
_llong_arith_L245
                LDA     #1
_llong_arith_L246
                STA     i
                CMP     #0
                BEQ     _llong_arith_L247
                LDA     #155
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L247
                STZ     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                LDA     #$8000
                STA     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #ua
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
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
                LDA     #ub
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     ua+6
                STA     _fcc_q3
                LDA     ua+4
                STA     _fcc_q2
                LDA     ua+2
                STA     _fcc_long_hi
                LDA     ua
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     ub+6
                STA     _fcc_q3
                LDA     ub+4
                STA     _fcc_q2
                LDA     ub+2
                STA     _fcc_long_hi
                LDA     ub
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
                BEQ     _llong_arith_L248
                LDA     #0
                BRA     _llong_arith_L249
_llong_arith_L248
                LDA     #1
_llong_arith_L249
                STA     i
                CMP     #0
                BEQ     _llong_arith_L250
                LDA     #156
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L250
                STZ     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                LDA     #$8000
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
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
                LDA     #b
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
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
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_cmps
                BNE     _llong_arith_L251
                LDA     #0
                BRA     _llong_arith_L252
_llong_arith_L251
                LDA     #1
_llong_arith_L252
                STA     i
                TAX
                CMP     #1
                BEQ     _llong_arith_L253
                LDA     #157
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L253
                STZ     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                LDA     #$8000
                STA     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #ua
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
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
                LDA     #ub
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     ua+6
                STA     _fcc_q3
                LDA     ua+4
                STA     _fcc_q2
                LDA     ua+2
                STA     _fcc_long_hi
                LDA     ua
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     ub+6
                STA     _fcc_q3
                LDA     ub+4
                STA     _fcc_q2
                LDA     ub+2
                STA     _fcc_long_hi
                LDA     ub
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
                BNE     _llong_arith_L254
                LDA     #0
                BRA     _llong_arith_L255
_llong_arith_L254
                LDA     #1
_llong_arith_L255
                STA     i
                TAX
                CMP     #1
                BEQ     _llong_arith_L256
                LDA     #158
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L256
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                STZ     _fcc_long_hi
                LDA     #$0006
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
                FGX2_FARCALL _llong_arith_put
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
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_cmps
                BMI     _llong_arith_L257
                LDA     #0
                BRA     _llong_arith_L258
_llong_arith_L257
                LDA     #1
_llong_arith_L258
                STA     i
                TAX
                CMP     #1
                BEQ     _llong_arith_L259
                LDA     #159
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L259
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
                LDA     #ua
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                STZ     _fcc_long_hi
                LDA     #$0006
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
                LDA     #ub
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     ua+6
                STA     _fcc_q3
                LDA     ua+4
                STA     _fcc_q2
                LDA     ua+2
                STA     _fcc_long_hi
                LDA     ua
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     ub+6
                STA     _fcc_q3
                LDA     ub+4
                STA     _fcc_q2
                LDA     ub+2
                STA     _fcc_long_hi
                LDA     ub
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
                BMI     _llong_arith_L260
                LDA     #0
                BRA     _llong_arith_L261
_llong_arith_L260
                LDA     #1
_llong_arith_L261
                STA     i
                TAX
                CMP     #1
                BEQ     _llong_arith_L262
                LDA     #160
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L262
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                STZ     _fcc_long_hi
                LDA     #$0006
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
                FGX2_FARCALL _llong_arith_put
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
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_cmps
                CMP     #1
                BEQ     _llong_arith_L263
                LDA     #0
                BRA     _llong_arith_L264
_llong_arith_L263
                LDA     #1
_llong_arith_L264
                STA     i
                CMP     #0
                BEQ     _llong_arith_L265
                LDA     #161
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L265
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
                LDA     #ua
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                STZ     _fcc_long_hi
                LDA     #$0006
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
                LDA     #ub
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     ua+6
                STA     _fcc_q3
                LDA     ua+4
                STA     _fcc_q2
                LDA     ua+2
                STA     _fcc_long_hi
                LDA     ua
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     ub+6
                STA     _fcc_q3
                LDA     ub+4
                STA     _fcc_q2
                LDA     ub+2
                STA     _fcc_long_hi
                LDA     ub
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
                BEQ     _llong_arith_L266
                LDA     #0
                BRA     _llong_arith_L267
_llong_arith_L266
                LDA     #1
_llong_arith_L267
                STA     i
                CMP     #0
                BEQ     _llong_arith_L268
                LDA     #162
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L268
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                STZ     _fcc_long_hi
                LDA     #$0006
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
                FGX2_FARCALL _llong_arith_put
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
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_cmps
                CMP     #1
                BNE     _llong_arith_L269
                LDA     #0
                BRA     _llong_arith_L270
_llong_arith_L269
                LDA     #1
_llong_arith_L270
                STA     i
                TAX
                CMP     #1
                BEQ     _llong_arith_L271
                LDA     #163
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L271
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
                LDA     #ua
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                STZ     _fcc_long_hi
                LDA     #$0006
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
                LDA     #ub
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     ua+6
                STA     _fcc_q3
                LDA     ua+4
                STA     _fcc_q2
                LDA     ua+2
                STA     _fcc_long_hi
                LDA     ua
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     ub+6
                STA     _fcc_q3
                LDA     ub+4
                STA     _fcc_q2
                LDA     ub+2
                STA     _fcc_long_hi
                LDA     ub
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
                BNE     _llong_arith_L272
                LDA     #0
                BRA     _llong_arith_L273
_llong_arith_L272
                LDA     #1
_llong_arith_L273
                STA     i
                TAX
                CMP     #1
                BEQ     _llong_arith_L274
                LDA     #164
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L274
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                STZ     _fcc_long_hi
                LDA     #$0006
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
                FGX2_FARCALL _llong_arith_put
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
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_cmps
                BPL     _llong_arith_L275
                LDA     #0
                BRA     _llong_arith_L276
_llong_arith_L275
                LDA     #1
_llong_arith_L276
                STA     i
                CMP     #0
                BEQ     _llong_arith_L277
                LDA     #165
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L277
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
                LDA     #ua
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                STZ     _fcc_long_hi
                LDA     #$0006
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
                LDA     #ub
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     ua+6
                STA     _fcc_q3
                LDA     ua+4
                STA     _fcc_q2
                LDA     ua+2
                STA     _fcc_long_hi
                LDA     ua
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     ub+6
                STA     _fcc_q3
                LDA     ub+4
                STA     _fcc_q2
                LDA     ub+2
                STA     _fcc_long_hi
                LDA     ub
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
                BPL     _llong_arith_L278
                LDA     #0
                BRA     _llong_arith_L279
_llong_arith_L278
                LDA     #1
_llong_arith_L279
                STA     i
                CMP     #0
                BEQ     _llong_arith_L280
                LDA     #166
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L280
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                STZ     _fcc_long_hi
                LDA     #$0006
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
                FGX2_FARCALL _llong_arith_put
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
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_cmps
                BEQ     _llong_arith_L281
                LDA     #0
                BRA     _llong_arith_L282
_llong_arith_L281
                LDA     #1
_llong_arith_L282
                STA     i
                CMP     #0
                BEQ     _llong_arith_L283
                LDA     #167
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L283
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
                LDA     #ua
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                STZ     _fcc_long_hi
                LDA     #$0006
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
                LDA     #ub
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     ua+6
                STA     _fcc_q3
                LDA     ua+4
                STA     _fcc_q2
                LDA     ua+2
                STA     _fcc_long_hi
                LDA     ua
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     ub+6
                STA     _fcc_q3
                LDA     ub+4
                STA     _fcc_q2
                LDA     ub+2
                STA     _fcc_long_hi
                LDA     ub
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
                BEQ     _llong_arith_L284
                LDA     #0
                BRA     _llong_arith_L285
_llong_arith_L284
                LDA     #1
_llong_arith_L285
                STA     i
                CMP     #0
                BEQ     _llong_arith_L286
                LDA     #168
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L286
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                STZ     _fcc_long_hi
                LDA     #$0006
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
                FGX2_FARCALL _llong_arith_put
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
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ll_cmps
                BNE     _llong_arith_L287
                LDA     #0
                BRA     _llong_arith_L288
_llong_arith_L287
                LDA     #1
_llong_arith_L288
                STA     i
                TAX
                CMP     #1
                BEQ     _llong_arith_L289
                LDA     #169
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L289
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
                LDA     #ua
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                STZ     _fcc_long_hi
                LDA     #$0006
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
                LDA     #ub
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     ua+6
                STA     _fcc_q3
                LDA     ua+4
                STA     _fcc_q2
                LDA     ua+2
                STA     _fcc_long_hi
                LDA     ua
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     ub+6
                STA     _fcc_q3
                LDA     ub+4
                STA     _fcc_q2
                LDA     ub+2
                STA     _fcc_long_hi
                LDA     ub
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
                BNE     _llong_arith_L290
                LDA     #0
                BRA     _llong_arith_L291
_llong_arith_L290
                LDA     #1
_llong_arith_L291
                STA     i
                TAX
                CMP     #1
                BEQ     _llong_arith_L292
                LDA     #170
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L292
                LDA     #0
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_run_FRAMESIZE   EQU     0
_llong_arith_run_STKGUARD    EQU     0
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
                FGX2_FARCALL _llong_arith_run
                STA     1,S   ; fccstk d=0 b=1
                CMP     #0
                BEQ     _llong_arith_L293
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
_llong_arith_L293
                STZ     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                STZ     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                INC
                INC
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     9,S   ; fccstk d=0 b=9
                STA     _fcc_q3
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_q2
                LDA     5,S   ; fccstk d=0 b=5
                STA     _fcc_long_hi
                LDA     3,S   ; fccstk d=0 b=3
                ORA     _fcc_long_hi
                ORA     _fcc_q2
                ORA     _fcc_q3
                BNE     _llong_arith_L295
                LDA     9,S   ; fccstk d=0 b=9
                STA     _fcc_q3
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_q2
                LDA     5,S   ; fccstk d=0 b=5
                STA     _fcc_long_hi
                LDA     3,S   ; fccstk d=0 b=3
                ORA     _fcc_long_hi
                ORA     _fcc_q2
                ORA     _fcc_q3
                BEQ     _llong_arith_L294
_llong_arith_L295
                LDA     #200
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L294
                STZ     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                INC
                INC
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     9,S   ; fccstk d=0 b=9
                STA     _fcc_q3
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_q2
                LDA     5,S   ; fccstk d=0 b=5
                STA     _fcc_long_hi
                LDA     3,S   ; fccstk d=0 b=3
                ORA     _fcc_long_hi
                ORA     _fcc_q2
                ORA     _fcc_q3
                BNE     _llong_arith_L296
                LDA     #201
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L296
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
                FGX2_FARCALL _llong_arith_put
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                LDA     #1
                STA     i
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
                LDA     i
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                CMP     #0
                BNE     _llong_arith_L297
                LDA     #202
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L297
                LDA     i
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
                JSR     _fcc_long_from_int
                LDX     #0
                BIT     _fcc_long_hi
                BPL     *+5
                LDX     #$FFFF
                STX     _fcc_q2
                STX     _fcc_q3
                FGX2_FARCALL _fcc_ll_sub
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
                LDA     #$0002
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                CMP     #0
                BNE     _llong_arith_L298
                LDA     #203
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L298
                LDA     #$FFFF
                STA     i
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
                LDA     i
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
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFE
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
                FGX2_FARCALL _llong_arith_is
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BNE     _llong_arith_L299
                LDA     #204
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L299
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
                FGX2_FARCALL _llong_arith_put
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
                LDX     #52719
                STX     _fcc_long_b_lo
                LDX     #35243
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _llong_arith_L301
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _llong_arith_L301
                LDA     a+6
                STA     _fcc_q3
                LDA     a+4
                STA     _fcc_q2
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                TAX
                CMP     #52719
                BEQ     _llong_arith_L300
_llong_arith_L301
                LDA     #205
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_llong_arith_L300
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
main_FRAMESIZE   EQU     10
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 573
