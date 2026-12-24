                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from pffast.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT ref
ref            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #ref_FRAMESIZE
                DO      ref_STKGUARD
                BCC     ref_stkovf
                CMP     _fcc_stkfloor
                BCS     ref_stkok
ref_stkovf       JMP     _fcc_stkoflow
                FIN
ref_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #2
                CLC
                ADC     #64
                CLC
                ADC     #128
                STA     19,S   ; fccstk d=0 b=19
                DO      8+ref_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+ref_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+ref_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_fpr0+2
                DO      6+ref_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+ref_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+ref_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_ptr+2
                LDA     _fcc_fpr0
                STA     _fcc_tmp_b
                STA     9,S   ; fccstk d=0 b=9
                LDA     _fcc_ptr+2
                STA     11,S   ; fccstk d=0 b=11
                LDA     _fcc_tmp_b
                DO      8+ref_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+ref_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+ref_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_fpr0+2
                DO      6+ref_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+ref_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+ref_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_ptr+2
                LDA     _fcc_fpr0
                STA     _fcc_tmp_b
                STA     13,S   ; fccstk d=0 b=13
                LDA     _fcc_ptr+2
                STA     15,S   ; fccstk d=0 b=15
                LDA     #0
                STA     7,S   ; fccstk d=0 b=7
                DO      10+ref_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+ref_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+ref_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                STA     17,S   ; fccstk d=0 b=17
                STZ     _fcc_ptr+2
                TSC
                CLC
                ADC     #12+ref_FRAMESIZE
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #4
                TAX
                INC
                PHA
                LDA     #1
                EOR     #$FFFF
                STA     _fcc_tmp_b
                PLA
                AND     _fcc_tmp_b
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     3,S   ; fccstk d=0 b=3
                LDA     _fcc_fpr0
                STA     1,S   ; fccstk d=0 b=1
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #6
                PEI     _fcc_fpr0+2
                PHA
                LDA     7,S   ; fccstk d=4 b=3
                STA     _fcc_fpr0+2
                LDA     5,S   ; fccstk d=4 b=1
                PEI     _fcc_fpr0+2
                PHA
                DO      22+ref_FRAMESIZE/256
                TSC
                CLC
                ADC     #22+ref_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     22+ref_FRAMESIZE,S   ; fccstk d=8 b=14 fs
                FIN
                STA     _fcc_fpr0+2
                DO      20+ref_FRAMESIZE/256
                TSC
                CLC
                ADC     #20+ref_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     20+ref_FRAMESIZE,S   ; fccstk d=8 b=12 fs
                FIN
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL _doprnt
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                STA     5,S   ; fccstk d=0 b=5
                STZ     _fcc_fpr0
                STZ     _fcc_fpr0+2
                LDA     _fcc_fpr0+2
                STA     3,S   ; fccstk d=0 b=3
                LDA     _fcc_fpr0
                STA     1,S   ; fccstk d=0 b=1
                LDA     11,S   ; fccstk d=0 b=11
                STA     _fcc_fpr0+2
                LDA     9,S   ; fccstk d=0 b=9
                STA     _fcc_fpr0
                LDA     #0
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                LDA     5,S   ; fccstk d=0 b=5
                TAY
                TSC
                CLC
                ADC     #ref_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
ref_FRAMESIZE   EQU     22
ref_STKGUARD    EQU     0
                FGX2_EXPORT same
same            ENT
                PEI     _fcc_fb
                TSC
                DO      same_STKGUARD
                BCC     same_stkovf
                CMP     _fcc_stkfloor
                BCS     same_stkok
same_stkovf       JMP     _fcc_stkoflow
                FIN
same_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                DO      10+same_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+same_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+same_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                TAX
                DO      12+same_FRAMESIZE/256
                TSC
                CLC
                ADC     #12+same_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     12+same_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                FIN
                STA     _fcc_tmp_b
                TXA
                CMP     _fcc_tmp_b
                BNE     _pffast_L1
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
                FGX2_FARCALL strcmp
                PLY
                PLY
                PLY
                PLY
                CMP     #0
                BEQ     _pffast_L0
_pffast_L1
                INC     bad
                DO      12+same_FRAMESIZE/256
                TSC
                CLC
                ADC     #12+same_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     12+same_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                FIN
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
                DO      16+same_FRAMESIZE/256
                TSC
                CLC
                ADC     #16+same_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     16+same_FRAMESIZE,S   ; fccstk d=6 b=10 fs
                FIN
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
                DO      20+same_FRAMESIZE/256
                TSC
                CLC
                ADC     #20+same_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     20+same_FRAMESIZE,S   ; fccstk d=12 b=8 fs
                FIN
                STA     _fcc_fpr0+2
                DO      18+same_FRAMESIZE/256
                TSC
                CLC
                ADC     #18+same_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     18+same_FRAMESIZE,S   ; fccstk d=12 b=6 fs
                FIN
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S0
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL printf
                TSC
                CLC
                ADC     #20
                TCS
_pffast_L0
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
same_FRAMESIZE   EQU     0
same_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                PEI     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img18
                PEI     _fcc_img19
                PEI     _fcc_img20
                PEI     _fcc_img21
                TSC
                SEC
                SBC     #main_FRAMESIZE-12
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
                STA     _fcc_img21
_pffast_L2
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img21
                TAX
                SEC
                SBC     #5
                BVC     _pffast_L5
                EOR     #$8000
_pffast_L5
                BMI     *+5
                BRL     _pffast_L4
                LDA     _fcc_img21
                ASL
                TAX
                LDA:    sizes,X
                STA     _fcc_img17
                LDA     #0
                STA     _fcc_img16
_pffast_L6
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                TAX
                SEC
                SBC     #25
                BVC     _pffast_L9
                EOR     #$8000
_pffast_L9
                BMI     *+5
                BRL     _pffast_L8
                LDA     #0
                STA     _fcc_img18
_pffast_L10
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img18
                TAX
                SEC
                SBC     #15
                BVC     _pffast_L13
                EOR     #$8000
_pffast_L13
                BMI     *+5
                BRL     _pffast_L12
                LDA     _fcc_img16
                SEC
                SBC     #14
                BVC     _pffast_L15
                EOR     #$8000
_pffast_L15
                BMI     _pffast_L14
                LDA     _fcc_img16
                SEC
                SBC     #18
                BVC     _pffast_L16
                EOR     #$8000
_pffast_L16
                BPL     _pffast_L14
                LDA     _fcc_img18
                ASL
                TAX
                LDA:    ival,X
                TAX
                CMP     #10
                BNE     _pffast_L14
                BRL     _pffast_L11
_pffast_L14
                LDA     _fcc_img18
                ASL
                TAX
                LDA:    ival,X
                PHA
                LDA     _fcc_img16
                ASL
                ASL
                TAX
                SEP     #$20
                MX      %10
                LDA:    ifmt+2,X
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA:    ifmt,X
                PEI     _fcc_fpr0+2
                PHA
                LDA     _fcc_img17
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
                FGX2_FARCALL snprintf
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                STA     _fcc_img19
                LDA     _fcc_img18
                ASL
                TAX
                LDA:    ival,X
                PHA
                LDA     _fcc_img16
                ASL
                ASL
                TAX
                SEP     #$20
                MX      %10
                LDA:    ifmt+2,X
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA:    ifmt,X
                PEI     _fcc_fpr0+2
                PHA
                LDA     _fcc_img17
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
                FGX2_FARCALL ref
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                STA     _fcc_img20
                PHA
                LDA     _fcc_img19
                PHA
                LDA     _fcc_img16
                ASL
                ASL
                TAX
                SEP     #$20
                MX      %10
                LDA:    ifmt+2,X
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA:    ifmt,X
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL same
                PLY
                PLY
                PLY
                PLY
_pffast_L11
                INC     _fcc_img18
                BRL     _pffast_L10
_pffast_L12
_pffast_L7
                INC     _fcc_img16
                BRL     _pffast_L6
_pffast_L8
                LDA     #0
                STA     _fcc_img16
_pffast_L17
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                TAX
                SEC
                SBC     #11
                BVC     _pffast_L20
                EOR     #$8000
_pffast_L20
                BMI     *+5
                BRL     _pffast_L19
                LDA     #0
                STA     _fcc_img18
_pffast_L21
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img18
                TAX
                SEC
                SBC     #20
                BVC     _pffast_L24
                EOR     #$8000
_pffast_L24
                BMI     *+5
                BRL     _pffast_L23
                LDA     _fcc_img18
                ASL
                ASL
                TAX
                LDA:    lval+2,X
                STA     _fcc_long_hi
                LDA:    lval,X
                PEI     _fcc_long_hi
                PHA
                LDA     _fcc_img16
                ASL
                ASL
                TAX
                SEP     #$20
                MX      %10
                LDA:    lfmt+2,X
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA:    lfmt,X
                PEI     _fcc_fpr0+2
                PHA
                LDA     _fcc_img17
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
                FGX2_FARCALL snprintf
                TAY
                TSC
                CLC
                ADC     #14
                TCS
                TYA
                STA     _fcc_img19
                LDA     _fcc_img18
                ASL
                ASL
                TAX
                LDA:    lval+2,X
                STA     _fcc_long_hi
                LDA:    lval,X
                PEI     _fcc_long_hi
                PHA
                LDA     _fcc_img16
                ASL
                ASL
                TAX
                SEP     #$20
                MX      %10
                LDA:    lfmt+2,X
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA:    lfmt,X
                PEI     _fcc_fpr0+2
                PHA
                LDA     _fcc_img17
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
                FGX2_FARCALL ref
                TAY
                TSC
                CLC
                ADC     #14
                TCS
                TYA
                STA     _fcc_img20
                PHA
                LDA     _fcc_img19
                PHA
                LDA     _fcc_img16
                ASL
                ASL
                TAX
                SEP     #$20
                MX      %10
                LDA:    lfmt+2,X
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA:    lfmt,X
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL same
                PLY
                PLY
                PLY
                PLY
_pffast_L22
                INC     _fcc_img18
                BRL     _pffast_L21
_pffast_L23
_pffast_L18
                INC     _fcc_img16
                BRL     _pffast_L17
_pffast_L19
                LDA     #0
                STA     _fcc_img16
_pffast_L25
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                TAX
                SEC
                SBC     #12
                BVC     _pffast_L28
                EOR     #$8000
_pffast_L28
                BMI     *+5
                BRL     _pffast_L27
                LDA     #0
                STA     _fcc_img18
_pffast_L29
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img18
                TAX
                SEC
                SBC     #4
                BVC     _pffast_L32
                EOR     #$8000
_pffast_L32
                BMI     *+5
                BRL     _pffast_L31
                LDA     _fcc_img18
                ASL
                ASL
                TAX
                SEP     #$20
                MX      %10
                LDA:    sval+2,X
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA:    sval,X
                PEI     _fcc_fpr0+2
                PHA
                LDA     _fcc_img16
                ASL
                ASL
                TAX
                SEP     #$20
                MX      %10
                LDA:    sfmt+2,X
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA:    sfmt,X
                PEI     _fcc_fpr0+2
                PHA
                LDA     _fcc_img17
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
                FGX2_FARCALL snprintf
                TAY
                TSC
                CLC
                ADC     #14
                TCS
                TYA
                STA     _fcc_img19
                LDA     _fcc_img18
                ASL
                ASL
                TAX
                SEP     #$20
                MX      %10
                LDA:    sval+2,X
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA:    sval,X
                PEI     _fcc_fpr0+2
                PHA
                LDA     _fcc_img16
                ASL
                ASL
                TAX
                SEP     #$20
                MX      %10
                LDA:    sfmt+2,X
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA:    sfmt,X
                PEI     _fcc_fpr0+2
                PHA
                LDA     _fcc_img17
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
                FGX2_FARCALL ref
                TAY
                TSC
                CLC
                ADC     #14
                TCS
                TYA
                STA     _fcc_img20
                PHA
                LDA     _fcc_img19
                PHA
                LDA     _fcc_img16
                ASL
                ASL
                TAX
                SEP     #$20
                MX      %10
                LDA:    sfmt+2,X
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA:    sfmt,X
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL same
                PLY
                PLY
                PLY
                PLY
_pffast_L30
                INC     _fcc_img18
                BRL     _pffast_L29
_pffast_L31
_pffast_L26
                INC     _fcc_img16
                BRL     _pffast_L25
_pffast_L27
_pffast_L3
                INC     _fcc_img21
                BRL     _pffast_L2
_pffast_L4
                LDA     #1
                STA     _fcc_img17
_pffast_L33
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img17
                TAX
                SEC
                SBC     #60
                BVC     _pffast_L36
                EOR     #$8000
_pffast_L36
                BMI     *+5
                BRL     _pffast_L35
                PEA     113
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$86A0
                PEI     _fcc_long_hi
                PHA
                PEA     9
                LDA     #7
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S54
                PEI     _fcc_fpr0+2
                PHA
                PEA     255
                LDA     #5
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S53
                PEI     _fcc_fpr0+2
                PHA
                LDA     _fcc_img17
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
                FGX2_FARCALL snprintf
                TAY
                TSC
                CLC
                ADC     #28
                TCS
                TYA
                STA     _fcc_img19
                PEA     113
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$86A0
                PEI     _fcc_long_hi
                PHA
                PEA     9
                LDA     #7
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S54
                PEI     _fcc_fpr0+2
                PHA
                PEA     255
                LDA     #5
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S53
                PEI     _fcc_fpr0+2
                PHA
                LDA     _fcc_img17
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
                FGX2_FARCALL ref
                TAY
                TSC
                CLC
                ADC     #28
                TCS
                TYA
                STA     _fcc_img20
                PHA
                LDA     _fcc_img19
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S55
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL same
                PLY
                PLY
                PLY
                PLY
                PEA     7
                STZ     _fcc_long_hi
                LDA     #$FFFF
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #$0005
                STA     _fcc_long_hi
                LDA     #$B180
                JSR     _fcc_long_neg
                PEI     _fcc_long_hi
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S58
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S57
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S49
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S50
                PEI     _fcc_fpr0+2
                PHA
                PEA     22
                LDA     #$FFFF
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S56
                PEI     _fcc_fpr0+2
                PHA
                LDA     _fcc_img17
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
                FGX2_FARCALL snprintf
                TAY
                TSC
                CLC
                ADC     #40
                TCS
                TYA
                STA     _fcc_img19
                PEA     7
                STZ     _fcc_long_hi
                LDA     #$FFFF
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #$0005
                STA     _fcc_long_hi
                LDA     #$B180
                JSR     _fcc_long_neg
                PEI     _fcc_long_hi
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S58
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S57
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S49
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S50
                PEI     _fcc_fpr0+2
                PHA
                PEA     22
                LDA     #$FFFF
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S56
                PEI     _fcc_fpr0+2
                PHA
                LDA     _fcc_img17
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
                FGX2_FARCALL ref
                TAY
                TSC
                CLC
                ADC     #40
                TCS
                TYA
                STA     _fcc_img20
                PHA
                LDA     _fcc_img19
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S59
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL same
                PLY
                PLY
                PLY
                PLY
                PEA     65
                LDA     #$EE6B
                STA     _fcc_long_hi
                LDA     #$2800
                PEI     _fcc_long_hi
                PHA
                LDA     #3
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S61
                PEI     _fcc_fpr0+2
                PHA
                LDA     #0
                STA     _fcc_fpr0
                STZ     _fcc_fpr0+2
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S60
                PEI     _fcc_fpr0+2
                PHA
                LDA     _fcc_img17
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
                FGX2_FARCALL snprintf
                TAY
                TSC
                CLC
                ADC     #26
                TCS
                TYA
                STA     _fcc_img19
                PEA     65
                LDA     #$EE6B
                STA     _fcc_long_hi
                LDA     #$2800
                PEI     _fcc_long_hi
                PHA
                LDA     #3
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S61
                PEI     _fcc_fpr0+2
                PHA
                LDA     #0
                STA     _fcc_fpr0
                STZ     _fcc_fpr0+2
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S60
                PEI     _fcc_fpr0+2
                PHA
                LDA     _fcc_img17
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
                FGX2_FARCALL ref
                TAY
                TSC
                CLC
                ADC     #26
                TCS
                TYA
                STA     _fcc_img20
                PHA
                LDA     _fcc_img19
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S62
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL same
                PLY
                PLY
                PLY
                PLY
                LDA     #16376
                STA     _fcc_q3
                STZ     _fcc_q2
                STZ     _fcc_long_hi
                LDA     #0
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                PEA     255
                PEA     8
                PEA     6
                PEA     4
                PEA     5
                PEA     4
                STZ     _fcc_q3
                LDA     #28
                STA     _fcc_q2
                LDA     #48793
                STA     _fcc_long_hi
                LDA     #6676
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #7
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S63
                PEI     _fcc_fpr0+2
                PHA
                LDA     _fcc_img17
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
                FGX2_FARCALL snprintf
                TAY
                TSC
                CLC
                ADC     #40
                TCS
                TYA
                STA     _fcc_img19
                LDA     #16376
                STA     _fcc_q3
                STZ     _fcc_q2
                STZ     _fcc_long_hi
                LDA     #0
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                PEA     255
                PEA     8
                PEA     6
                PEA     4
                PEA     5
                PEA     4
                STZ     _fcc_q3
                LDA     #28
                STA     _fcc_q2
                LDA     #48793
                STA     _fcc_long_hi
                LDA     #6676
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #7
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S63
                PEI     _fcc_fpr0+2
                PHA
                LDA     _fcc_img17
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
                FGX2_FARCALL ref
                TAY
                TSC
                CLC
                ADC     #40
                TCS
                TYA
                STA     _fcc_img20
                PHA
                LDA     _fcc_img19
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S64
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL same
                PLY
                PLY
                PLY
                PLY
_pffast_L34
                LDA     _fcc_img17
                TAX
                CLC
                ADC     #3
                STA     _fcc_img17
                BRL     _pffast_L33
_pffast_L35
                LDA     bad
                BEQ     _pffast_L37
                LDA     bad
                LDX     #40
                STA     _fcc_tmp_b
                TXA
                SEC
                SBC     _fcc_tmp_b
                BVC     _pffast_L41
                EOR     #$8000
_pffast_L41
                BPL     _pffast_L39
                LDA     #41
                BRA     _pffast_L40
_pffast_L39
                LDA     bad
_pffast_L40
                BRA     _pffast_L38
_pffast_L37
                LDA     #42
_pffast_L38
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-12
                TCS
                PLA
                STA     _fcc_img21
                PLA
                STA     _fcc_img20
                PLA
                STA     _fcc_img19
                PLA
                STA     _fcc_img18
                PLA
                STA     _fcc_img17
                PLA
                STA     _fcc_img16
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     24
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 28
]__lc_fltused   =       1
