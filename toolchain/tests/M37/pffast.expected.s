                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from pffast.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT _pffast_ref_qdiv
_pffast_ref_qdiv            ENT
                TSC
                SEC
                SBC     #_pffast_ref_qdiv_FRAMESIZE
_pffast_ref_qdiv_stkok        TCS
                LDA     8+_pffast_ref_qdiv_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_img1
                LDA     4+_pffast_ref_qdiv_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_img2
                LDA     6+_pffast_ref_qdiv_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_img3
                LDA     #0
                STA     _fcc_img4
                TAY
                JSR     _fcc_long_from_int
                LDA     _fcc_long_hi
                STA     _fcc_img5
                TYA
                LDA     #3
                STA     _fcc_img0
_pffast_L0
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img0
                BPL     *+5
                BRL     _pffast_L2
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     #0
                PEI     _fcc_long_hi
                PHA
                LDA     _fcc_img3
                STA     _fcc_ptr+2
                LDA     _fcc_img2
                PHA
                LDA     _fcc_img0
                ASL
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                LDX     #0
                STX     _fcc_long_hi
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_or
                STA     _fcc_img6
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img7
                TYA
                LDA     _fcc_img3
                STA     _fcc_ptr+2
                LDA     _fcc_img2
                PHA
                LDA     _fcc_img0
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
                LDA     _fcc_img7
                STA     _fcc_long_hi
                LDA     _fcc_img6
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img1
                JSR     _fcc_long_from_int
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_divu
                TAY
                LDA     1,S
                STA     _fcc_ptr
                LDA     3,S
                STA     _fcc_ptr+2
                TYA
                STA     [_fcc_ptr]
                PLA
                PLA
                TYA
                LDA     _fcc_img7
                STA     _fcc_long_hi
                LDA     _fcc_img6
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img1
                JSR     _fcc_long_from_int
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_modu
                STA     _fcc_img4
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img5
                TYA
_pffast_L1
                DEC     _fcc_img0
                BRL     _pffast_L0
_pffast_L2
                LDA     _fcc_img5
                STA     _fcc_long_hi
                LDA     _fcc_img4
                TAY
                TSC
                CLC
                ADC     #_pffast_ref_qdiv_FRAMESIZE
                TCS
                TYA
                RTL
_pffast_ref_qdiv_FRAMESIZE   EQU     10
_pffast_ref_qdiv_STKGUARD    EQU     0
                FGX2_EXPORT ref_doprnt
ref_doprnt            ENT
                PEI     _fcc_fb
                PEI     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img18
                PEI     _fcc_img19
                PEI     _fcc_img20
                PEI     _fcc_img21
                PEI     _fcc_img22
                PEI     _fcc_img23
                PEI     _fcc_img24
                PEI     _fcc_img25
                PEI     _fcc_img26
                PEI     _fcc_img27
                PEI     _fcc_img28
                PEI     _fcc_img29
                PEI     _fcc_img30
                PEI     _fcc_img31
                TSC
                SEC
                SBC     #ref_doprnt_FRAMESIZE-32
                BCC     ref_doprnt_stkovf
                CMP     _fcc_stkfloor
                BCS     ref_doprnt_stkok
ref_doprnt_stkovf       JMP     _fcc_stkoflow
ref_doprnt_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                TSC
                CLC
                ADC     #6+ref_doprnt_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                STA     1,S   ; fccstk d=0 b=1
                TSC
                CLC
                ADC     #8+ref_doprnt_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                STA     3,S   ; fccstk d=0 b=3
                TSC
                CLC
                ADC     #10+ref_doprnt_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                STA     5,S   ; fccstk d=0 b=5
                TSC
                CLC
                ADC     #12+ref_doprnt_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                STA     7,S   ; fccstk d=0 b=7
                TSC
                CLC
                ADC     #14+ref_doprnt_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                STA     9,S   ; fccstk d=0 b=9
                TSC
                CLC
                ADC     #16+ref_doprnt_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                STA     11,S   ; fccstk d=0 b=11
                LDA     9,S   ; fccstk d=0 b=9
                STA     _fcc_img16
                LDA     11,S   ; fccstk d=0 b=11
                STA     _fcc_img17
                LDA     5,S   ; fccstk d=0 b=5
                STA     _fcc_img18
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_img19
                LDY     #12
                LDA     [_fcc_img16],Y
                AND     #256
                BEQ     _pffast_L3
                LDY     #12
                LDA     [_fcc_img16],Y
                ORA     #2
                LDY     #12
                STA     [_fcc_img16],Y
                LDY     #12
                LDA     [_fcc_img16],Y
                PHA
                LDA     #16
                ORA     #1
                EOR     #$FFFF
                STA     _fcc_tmp_b
                PLA
                AND     _fcc_tmp_b
                LDY     #12
                STA     [_fcc_img16],Y
_pffast_L3
                LDY     #12
                LDA     [_fcc_img16],Y
                TAX
                AND     #2
                CMP     #0
                BNE     _pffast_L4
                LDA     #$FFFF
                TAY
                BRL     ref_doprnt_bandx
_pffast_L4
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img23
                LDA     _fcc_fpr0
                STA     _fcc_img22
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     71,S   ; fccstk d=0 b=71
                LDA     _fcc_fpr0
                STA     69,S   ; fccstk d=0 b=69
                LDA     #0
                STA     19,S   ; fccstk d=0 b=19
_pffast_L5
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img23
                STA     _fcc_fpr0+2
                LDA     _fcc_img22
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img21
                LDA     _fcc_fpr0
                STA     _fcc_img20
                LDA     17,S   ; fccstk d=0 b=17
                STA     _fcc_img0
_pffast_L8
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     [_fcc_img22]
                AND     #$00FF
                STA     _fcc_img0
                BEQ     _pffast_L10
                LDA     _fcc_img0
                TAX
                CMP     #37
                BEQ     _pffast_L10
_pffast_L9
                LDA     _fcc_img23
                STA     _fcc_ptr+2
                LDA     _fcc_img22
                CLC
                ADC     #1
                STA     _fcc_img22
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                BRA     _pffast_L8
_pffast_L10
                LDA     _fcc_img0
                STA     17,S   ; fccstk d=0 b=17
                LDA     _fcc_img21
                STA     _fcc_fpr1+2
                LDA     _fcc_img20
                STA     _fcc_fpr1
                LDA     _fcc_img22
                SEC
                SBC     _fcc_fpr1
                STA     _fcc_img30
                BNE     *+5
                BRL     _pffast_L11
                LDA     19,S   ; fccstk d=0 b=19
                CLC
                ADC     _fcc_img30
                STA     19,S   ; fccstk d=0 b=19
                LDY     #12
                LDA     [_fcc_img16],Y
                TAX
                AND     #128
                BEQ     _pffast_L13
                LDA     [_fcc_img16]
                SEC
                SBC     _fcc_img30
                EOR     #$FFFF
                INC
                PHA
                LDA     _fcc_img17
                STA     _fcc_fpr0+2
                LDA     _fcc_img16
                STA     _fcc_fpr0
                LDY     #10
                LDA     [_fcc_fpr0],Y
                STA     _fcc_tmp_b
                PLA
                JSR     _fcc_lts16
                BRA     _pffast_L14
_pffast_L13
                LDA     _fcc_img17
                STA     _fcc_fpr0+2
                LDA     _fcc_img16
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                SEC
                SBC     _fcc_img30
                TAX
                STZ     _fcc_tmp_b
                TXA
                JSR     _fcc_ges16
_pffast_L14
                CMP     #0
                BEQ     _pffast_L12
                LDY     #12
                LDA     [_fcc_img16],Y
                AND     #128
                CMP     #0
                BEQ     _pffast_L15
                LDA     _fcc_img30
                PHA
                PEA     10
                LDA     _fcc_img20
                PEI     _fcc_img21
                PEI     _fcc_img20
                FGX2_FARCALL memchr
                PLY
                PLY
                PLY
                PLY
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BNE     _pffast_L12
_pffast_L15
                LDA     [_fcc_img16]
                SEC
                SBC     _fcc_img30
                STA     [_fcc_img16]
                LDA     _fcc_img30
                PHA
                LDY     #2
                LDA     [_fcc_img16],Y
                PHA
                INY
                INY
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                PLA
                PEI     _fcc_fpr0+2
                PHA
                LDA     _fcc_img20
                PEI     _fcc_img21
                PEI     _fcc_img20
                FGX2_FARCALL bcopy
                TSC
                CLC
                ADC     #10
                TCS
                LDY     #2
                LDA     [_fcc_img16],Y
                CLC
                ADC     _fcc_img30
                LDY     #2
                STA     [_fcc_img16],Y
                BRL     _pffast_L16
_pffast_L12
_pffast_L17
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img30
                DEC
                STA     _fcc_img30
                BPL     *+5
                BRL     _pffast_L18
                LDA     [_fcc_img16]
                DEC
                STA     [_fcc_img16]
                BMI     _pffast_L19
                LDY     #2
                LDA     [_fcc_img16],Y
                STA     _fcc_tmp_b
                CLC
                ADC     #1
                STA     [_fcc_img16],Y
                LDY     #4
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                LDA     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     [_fcc_img20]
                INC     _fcc_img20
                AND     #$00FF
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                AND     #$00FF
                BRL     _pffast_L20
_pffast_L19
                LDY     #12
                LDA     [_fcc_img16],Y
                AND     #128
                CMP     #0
                BNE     *+5
                BRL     _pffast_L21
                LDA     [_fcc_img16]
                EOR     #$FFFF
                INC
                PHA
                LDY     #10
                LDA     [_fcc_img16],Y
                STA     _fcc_tmp_b
                PLA
                SEC
                SBC     _fcc_tmp_b
                BVC     _pffast_L23
                EOR     #$8000
_pffast_L23
                BPL     _pffast_L21
                LDY     #2
                LDA     [_fcc_img16],Y
                PHA
                INY
                INY
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     [_fcc_img20]
                INC     _fcc_img20
                AND     #$00FF
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                AND     #$00FF
                TAX
                CMP     #10
                BEQ     _pffast_L24
                LDY     #2
                LDA     [_fcc_img16],Y
                STA     _fcc_tmp_b
                CLC
                ADC     #1
                STA     [_fcc_img16],Y
                LDY     #4
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                LDA     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                BRA     _pffast_L25
_pffast_L24
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                LDY     #2
                LDA     [_fcc_img16],Y
                PHA
                INY
                INY
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                PHA
                FGX2_FARCALL _flsbuf
                PLY
                PLY
                PLY
_pffast_L25
                BRA     _pffast_L22
_pffast_L21
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                LDA     [_fcc_img20]
                INC     _fcc_img20
                AND     #$00FF
                PHA
                FGX2_FARCALL _flsbuf
                PLY
                PLY
                PLY
_pffast_L22
_pffast_L20
                BRL     _pffast_L17
_pffast_L18
_pffast_L16
_pffast_L11
                LDA     17,S   ; fccstk d=0 b=17
                BNE     _pffast_L26
                LDA     19,S   ; fccstk d=0 b=19
                TAY
                BRL     ref_doprnt_bandx
_pffast_L26
                STZ     _fcc_img31
                LDA     #0
                STA     49,S   ; fccstk d=0 b=49
                LDA     #0
                STA     55,S   ; fccstk d=0 b=55
                LDA     #0
                STA     63,S   ; fccstk d=0 b=63
                LDA     #$FFFF
                STA     57,S   ; fccstk d=0 b=57
                LDA     #0
                STA     65,S   ; fccstk d=0 b=65
ref_doprnt_uL_rflag
                LDA     _fcc_img23
                STA     _fcc_ptr+2
                LDA     _fcc_img22
                INC
                STA     _fcc_img22
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     [_fcc_fpr0]
                AND     #$00FF
                CMP     #115
                BNE     *+5
                BRL     _pffast_L28
                CMP     #68
                BNE     *+5
                BRL     _pffast_L29
                CMP     #100
                BNE     *+5
                BRL     _pffast_L30
                CMP     #105
                BNE     *+5
                BRL     _pffast_L31
                CMP     #49
                BNE     *+5
                BRL     _pffast_L32
                CMP     #50
                BNE     *+5
                BRL     _pffast_L33
                CMP     #51
                BNE     *+5
                BRL     _pffast_L34
                CMP     #52
                BNE     *+5
                BRL     _pffast_L35
                CMP     #53
                BNE     *+5
                BRL     _pffast_L36
                CMP     #54
                BNE     *+5
                BRL     _pffast_L37
                CMP     #55
                BNE     *+5
                BRL     _pffast_L38
                CMP     #56
                BNE     *+5
                BRL     _pffast_L39
                CMP     #57
                BNE     *+5
                BRL     _pffast_L40
                CMP     #42
                BNE     *+5
                BRL     _pffast_L41
                CMP     #45
                BNE     *+5
                BRL     _pffast_L42
                CMP     #46
                BNE     *+5
                BRL     _pffast_L43
                CMP     #108
                BNE     *+5
                BRL     _pffast_L44
                CMP     #85
                BNE     *+5
                BRL     _pffast_L45
                CMP     #117
                BNE     *+5
                BRL     _pffast_L46
                CMP     #99
                BNE     *+5
                BRL     _pffast_L47
                CMP     #32
                BNE     *+5
                BRL     _pffast_L48
                CMP     #35
                BNE     *+5
                BRL     _pffast_L49
                CMP     #43
                BNE     *+5
                BRL     _pffast_L50
                CMP     #48
                BNE     *+5
                BRL     _pffast_L51
                CMP     #76
                BNE     *+5
                BRL     _pffast_L52
                CMP     #104
                BNE     *+5
                BRL     _pffast_L53
                CMP     #113
                BNE     *+5
                BRL     _pffast_L54
                CMP     #101
                BNE     *+5
                BRL     _pffast_L55
                CMP     #69
                BNE     *+5
                BRL     _pffast_L56
                CMP     #102
                BNE     *+5
                BRL     _pffast_L57
                CMP     #103
                BNE     *+5
                BRL     _pffast_L58
                CMP     #71
                BNE     *+5
                BRL     _pffast_L59
                CMP     #110
                BNE     *+5
                BRL     _pffast_L60
                CMP     #79
                BNE     *+5
                BRL     _pffast_L61
                CMP     #111
                BNE     *+5
                BRL     _pffast_L62
                CMP     #112
                BNE     *+5
                BRL     _pffast_L63
                CMP     #88
                BNE     *+5
                BRL     _pffast_L64
                CMP     #120
                BNE     *+5
                BRL     _pffast_L65
                CMP     #0
                BNE     *+5
                BRL     _pffast_L66
                BRL     _pffast_L67
_pffast_L28
                LDA     _fcc_img19
                STA     _fcc_fpr0+2
                LDA     _fcc_img18
                STA     _fcc_fpr0
                LDA     #4
                INC
                AND     #65534
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img19
                LDA     _fcc_fpr0
                STA     _fcc_img18
                LDA     #4
                INC
                AND     #65534
                STA     _fcc_tmp_b
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                PHA
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img21
                LDA     _fcc_fpr0
                STA     _fcc_img20
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BNE     _pffast_L68
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S1
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img21
                LDA     _fcc_fpr0
                STA     _fcc_img20
_pffast_L68
                LDA     57,S   ; fccstk d=0 b=57
                BMI     _pffast_L69
                LDA     57,S   ; fccstk d=0 b=57
                PHA
                LDA     #0
                PHA
                LDA     _fcc_img20
                PEI     _fcc_img21
                PEI     _fcc_img20
                FGX2_FARCALL memchr
                PLY
                PLY
                PLY
                PLY
                LDA     _fcc_fpr0+2
                STA     _fcc_img25
                LDA     _fcc_fpr0
                STA     _fcc_img24
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BEQ     _pffast_L70
                LDA     _fcc_img25
                STA     _fcc_fpr0+2
                LDA     _fcc_img24
                STA     _fcc_fpr0
                LDA     _fcc_img21
                STA     _fcc_fpr1+2
                LDA     _fcc_img20
                STA     _fcc_fpr1
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                STA     61,S   ; fccstk d=0 b=61
                PHA
                LDA     59,S   ; fccstk d=2 b=57
                STA     _fcc_tmp_b
                PLA
                LDX     _fcc_tmp_b
                STA     _fcc_tmp_b
                TXA
                SEC
                SBC     _fcc_tmp_b
                BVC     _pffast_L72
                EOR     #$8000
_pffast_L72
                BPL     _pffast_L71
                LDA     57,S   ; fccstk d=0 b=57
                STA     61,S   ; fccstk d=0 b=61
_pffast_L71
                BRA     _pffast_L73
_pffast_L70
                LDA     57,S   ; fccstk d=0 b=57
                STA     61,S   ; fccstk d=0 b=61
_pffast_L73
                BRA     _pffast_L74
_pffast_L69
                LDA     _fcc_img20
                PEI     _fcc_img21
                PEI     _fcc_img20
                FGX2_FARCALL strlen
                PLY
                PLY
                STA     61,S   ; fccstk d=0 b=61
_pffast_L74
                LDA     #0
                STA     65,S   ; fccstk d=0 b=65
                BRL     ref_doprnt_uL_pforw
_pffast_L29
                LDA     _fcc_img31
                ORA     #1
                STA     _fcc_img31
_pffast_L30
_pffast_L31
                LDA     _fcc_img31
                TAX
                AND     #128
                CMP     #0
                BNE     *+5
                BRL     _pffast_L75
                LDA     #0
                STA     _fcc_img30
_pffast_L76
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img30
                SEC
                SBC     #4
                BVC     _pffast_L79
                EOR     #$8000
_pffast_L79
                BPL     _pffast_L78
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #38
                PHA
                LDA     _fcc_img30
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     _fcc_img19
                STA     _fcc_fpr0+2
                LDA     _fcc_img18
                STA     _fcc_fpr0
                LDA     #2
                INC
                AND     #65534
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img19
                LDA     _fcc_fpr0
                STA     _fcc_img18
                LDA     #2
                TAX
                INC
                AND     #65534
                STA     _fcc_tmp_b
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                TAY
                LDA     1,S
                STA     _fcc_ptr
                STZ     _fcc_ptr+2
                TYA
                STA     [_fcc_ptr]
                PLA
_pffast_L77
                INC     _fcc_img30
                BRA     _pffast_L76
_pffast_L78
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #38
                PHA
                LDA     #6
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                TAX
                AND     #32768
                CMP     #0
                BNE     *+5
                BRL     _pffast_L80
                LDA     #0
                STA     _fcc_img30
_pffast_L81
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img30
                TAX
                SEC
                SBC     #4
                BVC     _pffast_L84
                EOR     #$8000
_pffast_L84
                BPL     _pffast_L83
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #38
                PHA
                LDA     _fcc_img30
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #38
                PHA
                LDA     _fcc_img30
                ASL
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                EOR     #$FFFF
                TAY
                LDA     1,S
                STA     _fcc_ptr
                STZ     _fcc_ptr+2
                TYA
                STA     [_fcc_ptr]
                PLA
_pffast_L82
                INC     _fcc_img30
                BRA     _pffast_L81
_pffast_L83
                LDA     #0
                STA     _fcc_img30
_pffast_L85
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img30
                TAX
                SEC
                SBC     #4
                BVC     _pffast_L88
                EOR     #$8000
_pffast_L88
                BPL     _pffast_L87
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #38
                STA     _fcc_fpr0
                LDA     _fcc_img30
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                INC
                STA     [_fcc_fpr0]
                CMP     #0
                BEQ     _pffast_L89
                BRA     _pffast_L87
_pffast_L89
_pffast_L86
                INC     _fcc_img30
                BRA     _pffast_L85
_pffast_L87
                LDA     #45
                STA     65,S   ; fccstk d=0 b=65
_pffast_L80
                BRL     _pffast_L90
_pffast_L75
                LDA     _fcc_img31
                AND     #1
                BEQ     _pffast_L91
                LDA     _fcc_img19
                STA     _fcc_fpr0+2
                LDA     _fcc_img18
                STA     _fcc_fpr0
                LDA     #4
                INC
                AND     #65534
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img19
                LDA     _fcc_fpr0
                STA     _fcc_img18
                LDA     #4
                INC
                AND     #65534
                STA     _fcc_tmp_b
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_tmp_b
                STA     _fcc_fpr0
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_long_hi
                LDA     [_fcc_fpr0]
                BRA     _pffast_L92
_pffast_L91
                LDA     _fcc_img31
                AND     #4
                BEQ     _pffast_L93
                LDA     _fcc_img19
                STA     _fcc_fpr0+2
                LDA     _fcc_img18
                STA     _fcc_fpr0
                LDA     #2
                INC
                AND     #65534
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img19
                LDA     _fcc_fpr0
                STA     _fcc_img18
                LDA     #2
                TAX
                INC
                AND     #65534
                STA     _fcc_tmp_b
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                BRA     _pffast_L94
_pffast_L93
                LDA     _fcc_img19
                STA     _fcc_fpr0+2
                LDA     _fcc_img18
                STA     _fcc_fpr0
                LDA     #2
                INC
                AND     #65534
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img19
                LDA     _fcc_fpr0
                STA     _fcc_img18
                LDA     #2
                TAX
                INC
                AND     #65534
                STA     _fcc_tmp_b
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
_pffast_L94
                JSR     _fcc_long_from_int
_pffast_L92
                STA     _fcc_img26
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img27
                TYA
                LDA     _fcc_img27
                STA     _fcc_long_hi
                LDA     _fcc_img26
                LDX     #0
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                LDA     _fcc_long_hi
                SBC     _fcc_long_b_hi
                BVC     _pffast_L96
                EOR     #$8000
_pffast_L96
                BPL     _pffast_L95
                LDA     _fcc_img27
                STA     _fcc_long_hi
                LDA     _fcc_img26
                JSR     _fcc_long_neg
                STA     _fcc_img26
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img27
                TYA
                LDA     #45
                STA     65,S   ; fccstk d=0 b=65
_pffast_L95
_pffast_L90
                LDA     #10
                STA     47,S   ; fccstk d=0 b=47
                BRL     ref_doprnt_uL_number
_pffast_L32
_pffast_L33
_pffast_L34
_pffast_L35
_pffast_L36
_pffast_L37
_pffast_L38
_pffast_L39
_pffast_L40
                LDA     #0
                STA     _fcc_img30
_pffast_L97
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img30
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                PHA
                LDA     [_fcc_img22]
                AND     #$00FF
                SEC
                SBC     #48
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     _fcc_img30
_pffast_L98
                LDA     _fcc_img23
                STA     _fcc_ptr+2
                LDA     _fcc_img22
                INC
                STA     _fcc_img22
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     [_fcc_fpr0]
                AND     #$00FF
                SEC
                SBC     #48
                LDX     #9
                STA     _fcc_tmp_b
                TXA
                CMP     _fcc_tmp_b
                BCC     _pffast_L99
                BRA     _pffast_L97
_pffast_L99
                LDA     _fcc_img30
                STA     63,S   ; fccstk d=0 b=63
                LDA     _fcc_img23
                STA     _fcc_ptr+2
                LDA     _fcc_img22
                SEC
                SBC     #1
                STA     _fcc_img22
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                BRL     ref_doprnt_uL_rflag
_pffast_L41
                LDA     _fcc_img19
                STA     _fcc_fpr0+2
                LDA     _fcc_img18
                STA     _fcc_fpr0
                LDA     #2
                INC
                AND     #65534
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img19
                LDA     _fcc_fpr0
                STA     _fcc_img18
                LDA     #2
                TAX
                INC
                AND     #65534
                STA     _fcc_tmp_b
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                STA     63,S   ; fccstk d=0 b=63
                CMP     #0
                BMI     _pffast_L100
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                BRL     ref_doprnt_uL_rflag
_pffast_L100
                LDA     63,S   ; fccstk d=0 b=63
                EOR     #$FFFF
                INC
                STA     63,S   ; fccstk d=0 b=63
_pffast_L42
                LDA     _fcc_img31
                TAX
                ORA     #16
                STA     _fcc_img31
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                BRL     ref_doprnt_uL_rflag
_pffast_L43
                LDA     _fcc_img23
                STA     _fcc_ptr+2
                LDA     _fcc_img22
                INC
                STA     _fcc_img22
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     [_fcc_fpr0]
                AND     #$00FF
                TAX
                CMP     #42
                BNE     _pffast_L101
                LDA     _fcc_img19
                STA     _fcc_fpr0+2
                LDA     _fcc_img18
                STA     _fcc_fpr0
                LDA     #2
                INC
                AND     #65534
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img19
                LDA     _fcc_fpr0
                STA     _fcc_img18
                LDA     #2
                TAX
                INC
                AND     #65534
                STA     _fcc_tmp_b
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                STA     _fcc_img30
                BRA     _pffast_L102
_pffast_L101
                LDA     #0
                STA     _fcc_img30
_pffast_L103
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     [_fcc_img22]
                AND     #$00FF
                SEC
                SBC     #48
                LDX     #9
                STA     _fcc_tmp_b
                TXA
                CMP     _fcc_tmp_b
                BCC     _pffast_L104
                LDA     _fcc_img30
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                PHA
                LDA     [_fcc_img22]
                INC     _fcc_img22
                AND     #$00FF
                TAX
                SEC
                SBC     #48
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     _fcc_img30
                BRA     _pffast_L103
_pffast_L104
                LDA     _fcc_img23
                STA     _fcc_ptr+2
                DEC     _fcc_img22
_pffast_L102
                LDA     _fcc_img30
                CMP     #0
                BPL     _pffast_L105
                LDA     #$FFFF
                BRA     _pffast_L106
_pffast_L105
                LDA     _fcc_img30
_pffast_L106
                STA     57,S   ; fccstk d=0 b=57
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                BRL     ref_doprnt_uL_rflag
_pffast_L44
                LDA     _fcc_img31
                AND     #1
                CMP     #0
                BEQ     _pffast_L107
                LDA     _fcc_img31
                ORA     #128
                STA     _fcc_img31
_pffast_L107
                LDA     _fcc_img31
                TAX
                ORA     #1
                STA     _fcc_img31
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                BRL     ref_doprnt_uL_rflag
_pffast_L45
                LDA     _fcc_img31
                ORA     #1
                STA     _fcc_img31
_pffast_L46
                LDA     _fcc_img31
                TAX
                AND     #128
                CMP     #0
                BEQ     _pffast_L108
                LDA     #0
                STA     _fcc_img30
_pffast_L109
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img30
                TAX
                SEC
                SBC     #4
                BVC     _pffast_L112
                EOR     #$8000
_pffast_L112
                BPL     _pffast_L111
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #38
                PHA
                LDA     _fcc_img30
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     _fcc_img19
                STA     _fcc_fpr0+2
                LDA     _fcc_img18
                STA     _fcc_fpr0
                LDA     #2
                INC
                AND     #65534
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img19
                LDA     _fcc_fpr0
                STA     _fcc_img18
                LDA     #2
                TAX
                INC
                AND     #65534
                STA     _fcc_tmp_b
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                TAY
                LDA     1,S
                STA     _fcc_ptr
                STZ     _fcc_ptr+2
                TYA
                STA     [_fcc_ptr]
                PLA
_pffast_L110
                INC     _fcc_img30
                BRA     _pffast_L109
_pffast_L111
                BRL     _pffast_L113
_pffast_L108
                LDA     _fcc_img31
                AND     #1
                BEQ     _pffast_L114
                LDA     _fcc_img19
                STA     _fcc_fpr0+2
                LDA     _fcc_img18
                STA     _fcc_fpr0
                LDA     #4
                INC
                AND     #65534
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img19
                LDA     _fcc_fpr0
                STA     _fcc_img18
                LDA     #4
                INC
                AND     #65534
                STA     _fcc_tmp_b
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_tmp_b
                STA     _fcc_fpr0
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_long_hi
                LDA     [_fcc_fpr0]
                BRA     _pffast_L115
_pffast_L114
                LDA     _fcc_img31
                AND     #4
                BEQ     _pffast_L116
                LDA     _fcc_img19
                STA     _fcc_fpr0+2
                LDA     _fcc_img18
                STA     _fcc_fpr0
                LDA     #2
                INC
                AND     #65534
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img19
                LDA     _fcc_fpr0
                STA     _fcc_img18
                LDA     #2
                INC
                AND     #65534
                STA     _fcc_tmp_b
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                BRA     _pffast_L117
_pffast_L116
                LDA     _fcc_img19
                STA     _fcc_fpr0+2
                LDA     _fcc_img18
                STA     _fcc_fpr0
                LDA     #2
                INC
                AND     #65534
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img19
                LDA     _fcc_fpr0
                STA     _fcc_img18
                LDA     #2
                INC
                AND     #65534
                STA     _fcc_tmp_b
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
_pffast_L117
                LDX     #0
                STX     _fcc_long_hi
_pffast_L115
                STA     _fcc_img26
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img27
                TYA
_pffast_L113
                LDA     #10
                STA     47,S   ; fccstk d=0 b=47
                BRL     ref_doprnt_uL_nosign
_pffast_L47
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #76
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img21
                LDA     _fcc_fpr0
                STA     _fcc_img20
                LDA     _fcc_img19
                STA     _fcc_fpr1+2
                LDA     _fcc_img18
                STA     _fcc_fpr1
                LDA     #2
                INC
                AND     #65534
                CLC
                ADC     _fcc_fpr1
                STA     _fcc_fpr1
                LDA     _fcc_fpr1+2
                STA     _fcc_img19
                LDA     _fcc_fpr1
                STA     _fcc_img18
                LDA     #2
                INC
                AND     #65534
                STA     _fcc_tmp_b
                LDA     _fcc_fpr1
                SEC
                SBC     _fcc_tmp_b
                STA     _fcc_fpr1
                LDA     [_fcc_fpr1]
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                LDA     #1
                STA     61,S   ; fccstk d=0 b=61
                LDA     #0
                STA     65,S   ; fccstk d=0 b=65
                BRL     ref_doprnt_uL_pforw
_pffast_L48
                LDA     65,S   ; fccstk d=0 b=65
                AND     #$00FF
                CMP     #0
                BNE     _pffast_L118
                LDA     #32
                STA     65,S   ; fccstk d=0 b=65
_pffast_L118
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                BRL     ref_doprnt_uL_rflag
_pffast_L49
                LDA     _fcc_img31
                TAX
                ORA     #8
                STA     _fcc_img31
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                BRL     ref_doprnt_uL_rflag
_pffast_L50
                LDA     #43
                STA     65,S   ; fccstk d=0 b=65
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                BRL     ref_doprnt_uL_rflag
_pffast_L51
                LDA     _fcc_img31
                TAX
                ORA     #32
                STA     _fcc_img31
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                BRL     ref_doprnt_uL_rflag
_pffast_L52
                LDA     _fcc_img31
                TAX
                ORA     #2
                STA     _fcc_img31
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                BRL     ref_doprnt_uL_rflag
_pffast_L53
                LDA     _fcc_img31
                TAX
                ORA     #4
                STA     _fcc_img31
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                BRL     ref_doprnt_uL_rflag
_pffast_L54
                LDA     _fcc_img31
                TAX
                ORA     #128
                STA     _fcc_img31
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                BRL     ref_doprnt_uL_rflag
_pffast_L55
_pffast_L56
_pffast_L57
_pffast_L58
_pffast_L59
                LDA     57,S   ; fccstk d=0 b=57
                STA     _fcc_tmp_b
                LDA     #39
                SEC
                SBC     _fcc_tmp_b
                BVC     _pffast_L120
                EOR     #$8000
_pffast_L120
                BPL     _pffast_L119
                LDA     [_fcc_img22]
                AND     #$00FF
                CMP     #103
                BEQ     _pffast_L123
                LDA     [_fcc_img22]
                AND     #$00FF
                CMP     #71
                BNE     _pffast_L122
_pffast_L123
                LDA     _fcc_img31
                AND     #8
                BEQ     _pffast_L121
_pffast_L122
                LDA     57,S   ; fccstk d=0 b=57
                SEC
                SBC     #39
                STA     55,S   ; fccstk d=0 b=55
_pffast_L121
                LDA     #39
                STA     57,S   ; fccstk d=0 b=57
                BRA     _pffast_L124
_pffast_L119
                LDA     57,S   ; fccstk d=0 b=57
                CMP     #$FFFF
                BNE     _pffast_L125
                LDA     #6
                STA     57,S   ; fccstk d=0 b=57
_pffast_L125
_pffast_L124
                LDA     #0
                STA     67,S   ; fccstk d=0 b=67
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #76
                STA     _fcc_fpr0
                LDA     #0
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #76
                CLC
                ADC     #348
                PEI     _fcc_fpr0+2
                PHA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #76
                PEI     _fcc_fpr0+2
                PHA
                LDA     [_fcc_img22]
                AND     #$00FF
                PHA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #66
                PEI     _fcc_fpr0+2
                PHA
                LDA     _fcc_img31
                PHA
                LDA     73,S   ; fccstk d=16 b=57
                PHA
                LDA     _fcc_img19
                STA     _fcc_fpr0+2
                LDA     _fcc_img18
                STA     _fcc_fpr0
                LDA     #8
                INC
                AND     #65534
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img19
                LDA     _fcc_fpr0
                STA     _fcc_img18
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
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL __lc_pf_cvt
                TAY
                TSC
                CLC
                ADC     #26
                TCS
                TYA
                STA     61,S   ; fccstk d=0 b=61
                LDA     67,S   ; fccstk d=0 b=67
                AND     #$00FF
                BEQ     _pffast_L126
                LDA     #45
                STA     65,S   ; fccstk d=0 b=65
_pffast_L126
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #76
                PHA
                LDA     #0
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                BEQ     _pffast_L127
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #76
                STA     _fcc_fpr0
                BRA     _pffast_L128
_pffast_L127
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #76
                INC
                STA     _fcc_fpr0
_pffast_L128
                LDA     _fcc_fpr0+2
                STA     _fcc_img21
                LDA     _fcc_fpr0
                STA     _fcc_img20
                BRL     ref_doprnt_uL_pforw
_pffast_L60
                LDA     _fcc_img31
                AND     #1
                BEQ     _pffast_L129
                LDA     _fcc_img19
                STA     _fcc_fpr0+2
                LDA     _fcc_img18
                STA     _fcc_fpr0
                LDA     #4
                INC
                AND     #65534
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img19
                LDA     _fcc_fpr0
                STA     _fcc_img18
                LDA     #4
                TAX
                INC
                AND     #65534
                STA     _fcc_tmp_b
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                PHA
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     19,S   ; fccstk d=0 b=19
                JSR     _fcc_long_from_int
                STA     [_fcc_fpr0]
                TAX
                LDA     _fcc_long_hi
                LDY     #2
                STA     [_fcc_fpr0],Y
                TXA
                BRL     _pffast_L130
_pffast_L129
                LDA     _fcc_img31
                AND     #4
                BEQ     _pffast_L131
                LDA     _fcc_img19
                STA     _fcc_fpr0+2
                LDA     _fcc_img18
                STA     _fcc_fpr0
                LDA     #4
                INC
                AND     #65534
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img19
                LDA     _fcc_fpr0
                STA     _fcc_img18
                LDA     #4
                TAX
                INC
                AND     #65534
                STA     _fcc_tmp_b
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                PHA
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     19,S   ; fccstk d=0 b=19
                STA     [_fcc_fpr0]
                BRA     _pffast_L132
_pffast_L131
                LDA     _fcc_img19
                STA     _fcc_fpr0+2
                LDA     _fcc_img18
                STA     _fcc_fpr0
                LDA     #4
                INC
                AND     #65534
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img19
                LDA     _fcc_fpr0
                STA     _fcc_img18
                LDA     #4
                TAX
                INC
                AND     #65534
                STA     _fcc_tmp_b
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                PHA
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     19,S   ; fccstk d=0 b=19
                STA     [_fcc_fpr0]
_pffast_L132
_pffast_L130
                BRL     _pffast_L27
_pffast_L61
                LDA     _fcc_img31
                ORA     #1
                STA     _fcc_img31
_pffast_L62
                LDA     _fcc_img31
                TAX
                AND     #128
                CMP     #0
                BEQ     _pffast_L133
                LDA     #0
                STA     _fcc_img30
_pffast_L134
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img30
                TAX
                SEC
                SBC     #4
                BVC     _pffast_L137
                EOR     #$8000
_pffast_L137
                BPL     _pffast_L136
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #38
                PHA
                LDA     _fcc_img30
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     _fcc_img19
                STA     _fcc_fpr0+2
                LDA     _fcc_img18
                STA     _fcc_fpr0
                LDA     #2
                INC
                AND     #65534
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img19
                LDA     _fcc_fpr0
                STA     _fcc_img18
                LDA     #2
                TAX
                INC
                AND     #65534
                STA     _fcc_tmp_b
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                TAY
                LDA     1,S
                STA     _fcc_ptr
                STZ     _fcc_ptr+2
                TYA
                STA     [_fcc_ptr]
                PLA
_pffast_L135
                INC     _fcc_img30
                BRA     _pffast_L134
_pffast_L136
                BRL     _pffast_L138
_pffast_L133
                LDA     _fcc_img31
                AND     #1
                BEQ     _pffast_L139
                LDA     _fcc_img19
                STA     _fcc_fpr0+2
                LDA     _fcc_img18
                STA     _fcc_fpr0
                LDA     #4
                INC
                AND     #65534
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img19
                LDA     _fcc_fpr0
                STA     _fcc_img18
                LDA     #4
                INC
                AND     #65534
                STA     _fcc_tmp_b
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_tmp_b
                STA     _fcc_fpr0
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_long_hi
                LDA     [_fcc_fpr0]
                BRA     _pffast_L140
_pffast_L139
                LDA     _fcc_img31
                AND     #4
                BEQ     _pffast_L141
                LDA     _fcc_img19
                STA     _fcc_fpr0+2
                LDA     _fcc_img18
                STA     _fcc_fpr0
                LDA     #2
                INC
                AND     #65534
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img19
                LDA     _fcc_fpr0
                STA     _fcc_img18
                LDA     #2
                INC
                AND     #65534
                STA     _fcc_tmp_b
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                BRA     _pffast_L142
_pffast_L141
                LDA     _fcc_img19
                STA     _fcc_fpr0+2
                LDA     _fcc_img18
                STA     _fcc_fpr0
                LDA     #2
                INC
                AND     #65534
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img19
                LDA     _fcc_fpr0
                STA     _fcc_img18
                LDA     #2
                INC
                AND     #65534
                STA     _fcc_tmp_b
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
_pffast_L142
                LDX     #0
                STX     _fcc_long_hi
_pffast_L140
                STA     _fcc_img26
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img27
                TYA
_pffast_L138
                LDA     #8
                STA     47,S   ; fccstk d=0 b=47
                BRL     ref_doprnt_uL_nosign
_pffast_L63
                LDA     _fcc_img19
                STA     _fcc_fpr0+2
                LDA     _fcc_img18
                STA     _fcc_fpr0
                LDA     #4
                INC
                AND     #65534
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img19
                LDA     _fcc_fpr0
                STA     _fcc_img18
                LDA     #4
                INC
                AND     #65534
                STA     _fcc_tmp_b
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                PHA
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                AND     #$00FF
                STA     _fcc_long_hi
                LDA     _fcc_fpr0
                STA     _fcc_img26
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img27
                TYA
                LDA     #16
                STA     47,S   ; fccstk d=0 b=47
                BRL     ref_doprnt_uL_nosign
_pffast_L64
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S2
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     71,S   ; fccstk d=0 b=71
                LDA     _fcc_fpr0
                STA     69,S   ; fccstk d=0 b=69
_pffast_L65
                LDA     _fcc_img31
                TAX
                AND     #128
                CMP     #0
                BEQ     _pffast_L143
                LDA     #0
                STA     _fcc_img30
_pffast_L144
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img30
                SEC
                SBC     #4
                BVC     _pffast_L147
                EOR     #$8000
_pffast_L147
                BPL     _pffast_L146
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #38
                PHA
                LDA     _fcc_img30
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     _fcc_img19
                STA     _fcc_fpr0+2
                LDA     _fcc_img18
                STA     _fcc_fpr0
                LDA     #2
                INC
                AND     #65534
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img19
                LDA     _fcc_fpr0
                STA     _fcc_img18
                LDA     #2
                TAX
                INC
                AND     #65534
                STA     _fcc_tmp_b
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                TAY
                LDA     1,S
                STA     _fcc_ptr
                STZ     _fcc_ptr+2
                TYA
                STA     [_fcc_ptr]
                PLA
_pffast_L145
                INC     _fcc_img30
                BRA     _pffast_L144
_pffast_L146
                BRL     _pffast_L148
_pffast_L143
                LDA     _fcc_img31
                AND     #1
                BEQ     _pffast_L149
                LDA     _fcc_img19
                STA     _fcc_fpr0+2
                LDA     _fcc_img18
                STA     _fcc_fpr0
                LDA     #4
                INC
                AND     #65534
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img19
                LDA     _fcc_fpr0
                STA     _fcc_img18
                LDA     #4
                INC
                AND     #65534
                STA     _fcc_tmp_b
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_tmp_b
                STA     _fcc_fpr0
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_long_hi
                LDA     [_fcc_fpr0]
                BRA     _pffast_L150
_pffast_L149
                LDA     _fcc_img31
                AND     #4
                BEQ     _pffast_L151
                LDA     _fcc_img19
                STA     _fcc_fpr0+2
                LDA     _fcc_img18
                STA     _fcc_fpr0
                LDA     #2
                INC
                AND     #65534
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img19
                LDA     _fcc_fpr0
                STA     _fcc_img18
                LDA     #2
                INC
                AND     #65534
                STA     _fcc_tmp_b
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                BRA     _pffast_L152
_pffast_L151
                LDA     _fcc_img19
                STA     _fcc_fpr0+2
                LDA     _fcc_img18
                STA     _fcc_fpr0
                LDA     #2
                INC
                AND     #65534
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img19
                LDA     _fcc_fpr0
                STA     _fcc_img18
                LDA     #2
                INC
                AND     #65534
                STA     _fcc_tmp_b
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
_pffast_L152
                LDX     #0
                STX     _fcc_long_hi
_pffast_L150
                STA     _fcc_img26
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img27
                TYA
_pffast_L148
                LDA     #16
                STA     47,S   ; fccstk d=0 b=47
                LDA     _fcc_img31
                AND     #8
                BNE     *+5
                BRL     _pffast_L153
                LDA     _fcc_img31
                AND     #128
                BEQ     _pffast_L154
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #38
                PHA
                LDA     #0
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                PHA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #38
                PHA
                LDA     #2
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                STA     _fcc_tmp_b
                PLA
                ORA     _fcc_tmp_b
                PHA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #38
                PHA
                LDA     #4
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                STA     _fcc_tmp_b
                PLA
                ORA     _fcc_tmp_b
                PHA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #38
                PHA
                LDA     #6
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                STA     _fcc_tmp_b
                PLA
                ORA     _fcc_tmp_b
                LDX     #0
                STX     _fcc_long_hi
                BRA     _pffast_L155
_pffast_L154
                LDA     _fcc_img27
                STA     _fcc_long_hi
                LDA     _fcc_img26
_pffast_L155
                LDX     #0
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _pffast_L156
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _pffast_L153
_pffast_L156
                LDA     _fcc_img31
                ORA     #64
                STA     _fcc_img31
_pffast_L153
ref_doprnt_uL_nosign
                LDA     #0
                STA     65,S   ; fccstk d=0 b=65
ref_doprnt_uL_number
                LDA     57,S   ; fccstk d=0 b=57
                STA     49,S   ; fccstk d=0 b=49
                BMI     _pffast_L157
                LDA     _fcc_img31
                AND     #65503
                STA     _fcc_img31
_pffast_L157
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #76
                STA     _fcc_fpr0
                LDA     #308
                CLC
                ADC     #39
                INC
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img21
                LDA     _fcc_fpr0
                STA     _fcc_img20
                LDA     _fcc_img31
                TAX
                AND     #128
                BNE     *+5
                BRL     _pffast_L158
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #38
                PHA
                LDA     #0
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                PHA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #38
                PHA
                LDA     #2
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                STA     _fcc_tmp_b
                PLA
                ORA     _fcc_tmp_b
                PHA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #38
                PHA
                LDA     #4
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                STA     _fcc_tmp_b
                PLA
                ORA     _fcc_tmp_b
                PHA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #38
                PHA
                LDA     #6
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                STA     _fcc_tmp_b
                PLA
                ORA     _fcc_tmp_b
                CMP     #0
                BNE     _pffast_L160
                LDA     57,S   ; fccstk d=0 b=57
                CMP     #0
                BNE     *+5
                BRL     _pffast_L159
_pffast_L160
_pffast_L161
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img21
                STA     _fcc_ptr+2
                LDA     _fcc_img20
                DEC
                STA     _fcc_img20
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     71,S   ; fccstk d=0 b=71
                STA     _fcc_ptr+2
                LDA     69,S   ; fccstk d=0 b=69
                PHA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     53,S   ; fccstk d=6 b=47
                PHA
                STZ     _fcc_fpr1+2
                LDA     _fcc_fb
                CLC
                ADC     #38
                PEI     _fcc_fpr1+2
                PHA
                FGX2_FARCALL _pffast_ref_qdiv
                PLY
                PLY
                PLY
                TAY
                PLA
                STA     _fcc_fpr0
                PLA
                STA     _fcc_fpr0+2
                TYA
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     71,S   ; fccstk d=0 b=71
                STA     _fcc_ptr+2
                LDA     [_fcc_ptr]
                AND     #$00FF
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
_pffast_L162
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #38
                PHA
                LDA     #0
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                PHA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #38
                PHA
                LDA     #2
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                STA     _fcc_tmp_b
                PLA
                ORA     _fcc_tmp_b
                PHA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #38
                PHA
                LDA     #4
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                STA     _fcc_tmp_b
                PLA
                ORA     _fcc_tmp_b
                PHA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #38
                PHA
                LDA     #6
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                STA     _fcc_tmp_b
                PLA
                ORA     _fcc_tmp_b
                CMP     #0
                BEQ     _pffast_L163
                BRL     _pffast_L161
_pffast_L163
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     71,S   ; fccstk d=0 b=71
                LDA     _fcc_fpr0
                STA     69,S   ; fccstk d=0 b=69
                LDA     _fcc_img31
                AND     #8
                BEQ     _pffast_L164
                LDA     47,S   ; fccstk d=0 b=47
                CMP     #8
                BNE     _pffast_L164
                LDA     [_fcc_img20]
                AND     #$00FF
                CMP     #48
                BEQ     _pffast_L164
                LDA     _fcc_img21
                STA     _fcc_ptr+2
                LDA     _fcc_img20
                DEC
                STA     _fcc_img20
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #48
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
_pffast_L164
_pffast_L159
                BRL     _pffast_L165
_pffast_L158
                LDA     _fcc_img27
                STA     _fcc_long_hi
                LDA     _fcc_img26
                LDX     #0
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _pffast_L167
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _pffast_L167
                LDA     57,S   ; fccstk d=0 b=57
                BNE     *+5
                BRL     _pffast_L166
_pffast_L167
                LDA     47,S   ; fccstk d=0 b=47
                CMP     #8
                BEQ     _pffast_L169
                CMP     #10
                BEQ     _pffast_L170
                BRL     _pffast_L171
_pffast_L169
_pffast_L172
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img21
                STA     _fcc_ptr+2
                LDA     _fcc_img20
                DEC
                STA     _fcc_img20
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     71,S   ; fccstk d=0 b=71
                STA     _fcc_ptr+2
                LDA     69,S   ; fccstk d=0 b=69
                PHA
                LDA     _fcc_img26
                AND     #7
                STZ     _fcc_long_hi
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                LDA     _fcc_img27
                STA     _fcc_long_hi
                LDA     _fcc_img26
                LDX     #3
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_shru
                STA     _fcc_img26
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img27
                TYA
_pffast_L173
                LDA     _fcc_img27
                STA     _fcc_long_hi
                LDA     _fcc_img26
                ORA     _fcc_long_hi
                BEQ     _pffast_L174
                BRA     _pffast_L172
_pffast_L174
                BRL     _pffast_L168
_pffast_L170
_pffast_L175
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img27
                STA     _fcc_long_hi
                LDA     _fcc_img26
                LDX     #65535
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                STA     _fcc_long_gts_tmp_lo
                LDA     _fcc_long_b_lo
                CMP     _fcc_long_gts_tmp_lo
                LDA     _fcc_long_b_hi
                SBC     _fcc_long_hi
                BCC     *+5
                BRL     _pffast_L176
                LDA     _fcc_img27
                STA     _fcc_long_hi
                LDA     _fcc_img26
                LDX     #10
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_divu
                STA     _fcc_img28
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img29
                TYA
                LDA     _fcc_img21
                STA     _fcc_ptr+2
                LDA     _fcc_img20
                DEC
                STA     _fcc_img20
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_img27
                STA     _fcc_long_hi
                LDA     _fcc_img26
                PEI     _fcc_long_hi
                PHA
                LDA     _fcc_img29
                STA     _fcc_long_hi
                LDA     _fcc_img28
                ASL
                ROL     _fcc_long_hi
                ASL
                ROL     _fcc_long_hi
                ASL
                ROL     _fcc_long_hi
                PEI     _fcc_long_hi
                PHA
                LDA     _fcc_img29
                STA     _fcc_long_hi
                LDA     _fcc_img28
                ASL
                ROL     _fcc_long_hi
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_sub
                TAX
                CLC
                ADC     #48
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                LDA     _fcc_img29
                STA     _fcc_long_hi
                LDA     _fcc_img28
                STA     _fcc_img26
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img27
                TYA
                BRL     _pffast_L175
_pffast_L176
                LDA     _fcc_img27
                STA     _fcc_long_hi
                LDA     _fcc_img26
                STA     31,S   ; fccstk d=0 b=31
                STA     _fcc_img1
                LDA     37,S   ; fccstk d=0 b=37
                STA     _fcc_img2
_pffast_L177
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img1
                TAX
                CMP     #10
                BCC     _pffast_L178
                LDA     _fcc_img1
                LDX     #10
                STX     _fcc_tmp_b
                JSR     _fcc_divu16
                STA     _fcc_img2
                LDA     _fcc_img21
                STA     _fcc_ptr+2
                LDA     _fcc_img20
                DEC
                STA     _fcc_img20
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDX     _fcc_img1
                LDA     _fcc_img2
                ASL
                ASL
                ASL
                TAY
                LDA     _fcc_img2
                ASL
                STA     _fcc_tmp_b
                TYA
                CLC
                ADC     _fcc_tmp_b
                STA     _fcc_tmp_b
                TXA
                SEC
                SBC     _fcc_tmp_b
                TAX
                CLC
                ADC     #48
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                LDA     _fcc_img2
                STA     _fcc_img1
                BRA     _pffast_L177
_pffast_L178
                LDA     _fcc_img1
                STA     31,S   ; fccstk d=0 b=31
                LDA     _fcc_img2
                STA     37,S   ; fccstk d=0 b=37
                LDA     _fcc_img21
                STA     _fcc_ptr+2
                LDA     _fcc_img20
                DEC
                STA     _fcc_img20
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     31,S   ; fccstk d=0 b=31
                CLC
                ADC     #48
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                BRA     _pffast_L168
_pffast_L171
_pffast_L179
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img21
                STA     _fcc_ptr+2
                LDA     _fcc_img20
                DEC
                STA     _fcc_img20
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     71,S   ; fccstk d=0 b=71
                STA     _fcc_ptr+2
                LDA     69,S   ; fccstk d=0 b=69
                PHA
                LDA     _fcc_img26
                AND     #15
                STZ     _fcc_long_hi
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                LDA     _fcc_img27
                STA     _fcc_long_hi
                LDA     _fcc_img26
                LDX     #4
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_shru
                STA     _fcc_img26
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img27
                TYA
_pffast_L180
                LDA     _fcc_img27
                STA     _fcc_long_hi
                LDA     _fcc_img26
                ORA     _fcc_long_hi
                BEQ     _pffast_L181
                BRA     _pffast_L179
_pffast_L181
_pffast_L168
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     71,S   ; fccstk d=0 b=71
                LDA     _fcc_fpr0
                STA     69,S   ; fccstk d=0 b=69
                LDA     _fcc_img31
                AND     #8
                BEQ     _pffast_L182
                LDA     47,S   ; fccstk d=0 b=47
                CMP     #8
                BNE     _pffast_L182
                LDA     [_fcc_img20]
                AND     #$00FF
                CMP     #48
                BEQ     _pffast_L182
                LDA     _fcc_img21
                STA     _fcc_ptr+2
                LDA     _fcc_img20
                DEC
                STA     _fcc_img20
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #48
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
_pffast_L182
_pffast_L166
_pffast_L165
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #76
                STA     _fcc_fpr0
                LDA     #308
                CLC
                ADC     #39
                INC
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_img21
                STA     _fcc_fpr1+2
                LDA     _fcc_img20
                STA     _fcc_fpr1
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                STA     61,S   ; fccstk d=0 b=61
ref_doprnt_uL_pforw
                LDA     61,S   ; fccstk d=0 b=61
                CLC
                ADC     55,S   ; fccstk d=0 b=55
                STA     51,S   ; fccstk d=0 b=51
                LDA     65,S   ; fccstk d=0 b=65
                AND     #$00FF
                BEQ     _pffast_L183
                LDA     51,S   ; fccstk d=0 b=51
                INC
                STA     51,S   ; fccstk d=0 b=51
_pffast_L183
                LDA     _fcc_img31
                AND     #64
                BEQ     _pffast_L184
                LDA     51,S   ; fccstk d=0 b=51
                INC
                INC
                STA     51,S   ; fccstk d=0 b=51
_pffast_L184
                LDA     49,S   ; fccstk d=0 b=49
                STA     _fcc_tmp_b
                LDA     61,S   ; fccstk d=0 b=61
                SEC
                SBC     _fcc_tmp_b
                BVC     _pffast_L187
                EOR     #$8000
_pffast_L187
                BPL     _pffast_L185
                LDA     49,S   ; fccstk d=0 b=49
                SEC
                SBC     61,S   ; fccstk d=0 b=61
                BRA     _pffast_L186
_pffast_L185
                LDA     #0
_pffast_L186
                STA     49,S   ; fccstk d=0 b=49
                LDA     51,S   ; fccstk d=0 b=51
                CLC
                ADC     49,S   ; fccstk d=0 b=49
                STA     59,S   ; fccstk d=0 b=59
                LDA     _fcc_img31
                PHA
                LDA     #16
                ORA     #32
                STA     _fcc_tmp_b
                PLA
                AND     _fcc_tmp_b
                BEQ     *+5
                BRL     _pffast_L188
                LDA     63,S   ; fccstk d=0 b=63
                SEC
                SBC     59,S   ; fccstk d=0 b=59
                STA     _fcc_img30
                STA     _fcc_tmp_b
                LDA     #0
                SEC
                SBC     _fcc_tmp_b
                BVC     _pffast_L190
                EOR     #$8000
_pffast_L190
                BMI     *+5
                BRL     _pffast_L189
                LDY     #12
                LDA     [_fcc_img16],Y
                TAX
                AND     #128
                BEQ     _pffast_L192
                LDA     [_fcc_img16]
                SEC
                SBC     _fcc_img30
                EOR     #$FFFF
                INC
                PHA
                LDA     _fcc_img17
                STA     _fcc_fpr0+2
                LDA     _fcc_img16
                STA     _fcc_fpr0
                LDY     #10
                LDA     [_fcc_fpr0],Y
                STA     _fcc_tmp_b
                PLA
                JSR     _fcc_lts16
                BRA     _pffast_L193
_pffast_L192
                LDA     _fcc_img17
                STA     _fcc_fpr0+2
                LDA     _fcc_img16
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                SEC
                SBC     _fcc_img30
                TAX
                STZ     _fcc_tmp_b
                TXA
                JSR     _fcc_ges16
_pffast_L193
                CMP     #0
                BEQ     _pffast_L191
                LDA     [_fcc_img16]
                SEC
                SBC     _fcc_img30
                STA     [_fcc_img16]
                LDA     _fcc_img30
                PHA
                PEA     32
                LDY     #2
                LDA     [_fcc_img16],Y
                PHA
                INY
                INY
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                PLA
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL memset
                PLY
                PLY
                PLY
                PLY
                LDA     _fcc_img17
                STA     _fcc_fpr0+2
                LDA     _fcc_img16
                STA     _fcc_fpr0
                LDY     #2
                LDA     [_fcc_fpr0],Y
                CLC
                ADC     _fcc_img30
                LDY     #2
                STA     [_fcc_fpr0],Y
                BRL     _pffast_L194
_pffast_L191
_pffast_L195
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img30
                DEC
                STA     _fcc_img30
                BPL     *+5
                BRL     _pffast_L196
                LDA     [_fcc_img16]
                DEC
                STA     [_fcc_img16]
                BMI     _pffast_L197
                LDY     #2
                LDA     [_fcc_img16],Y
                STA     _fcc_tmp_b
                CLC
                ADC     #1
                STA     [_fcc_img16],Y
                LDY     #4
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                LDA     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     #32
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                AND     #$00FF
                BRL     _pffast_L198
_pffast_L197
                LDY     #12
                LDA     [_fcc_img16],Y
                AND     #128
                CMP     #0
                BNE     *+5
                BRL     _pffast_L199
                LDA     [_fcc_img16]
                EOR     #$FFFF
                INC
                PHA
                LDY     #10
                LDA     [_fcc_img16],Y
                STA     _fcc_tmp_b
                PLA
                SEC
                SBC     _fcc_tmp_b
                BVC     _pffast_L201
                EOR     #$8000
_pffast_L201
                BPL     _pffast_L199
                LDY     #2
                LDA     [_fcc_img16],Y
                PHA
                INY
                INY
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     #32
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                AND     #$00FF
                TAX
                CMP     #10
                BEQ     _pffast_L202
                LDY     #2
                LDA     [_fcc_img16],Y
                STA     _fcc_tmp_b
                CLC
                ADC     #1
                STA     [_fcc_img16],Y
                LDY     #4
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                LDA     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                BRA     _pffast_L203
_pffast_L202
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                LDY     #2
                LDA     [_fcc_img16],Y
                PHA
                INY
                INY
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                PHA
                FGX2_FARCALL _flsbuf
                PLY
                PLY
                PLY
_pffast_L203
                BRA     _pffast_L200
_pffast_L199
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                LDA     #32
                PHA
                FGX2_FARCALL _flsbuf
                PLY
                PLY
                PLY
_pffast_L200
_pffast_L198
                BRL     _pffast_L195
_pffast_L196
_pffast_L194
_pffast_L189
_pffast_L188
                LDA     65,S   ; fccstk d=0 b=65
                AND     #$00FF
                BNE     *+5
                BRL     _pffast_L204
                LDA     [_fcc_img16]
                DEC
                STA     [_fcc_img16]
                BMI     _pffast_L205
                LDY     #2
                LDA     [_fcc_img16],Y
                STA     _fcc_tmp_b
                INC
                STA     [_fcc_img16],Y
                LDY     #4
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                LDA     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     65,S   ; fccstk d=0 b=65
                AND     #$00FF
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                AND     #$00FF
                BRL     _pffast_L206
_pffast_L205
                LDY     #12
                LDA     [_fcc_img16],Y
                AND     #128
                BNE     *+5
                BRL     _pffast_L207
                LDA     [_fcc_img16]
                EOR     #$FFFF
                INC
                PHA
                LDY     #10
                LDA     [_fcc_img16],Y
                STA     _fcc_tmp_b
                PLA
                SEC
                SBC     _fcc_tmp_b
                BVC     _pffast_L209
                EOR     #$8000
_pffast_L209
                BPL     _pffast_L207
                LDY     #2
                LDA     [_fcc_img16],Y
                PHA
                INY
                INY
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     65,S   ; fccstk d=0 b=65
                AND     #$00FF
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                AND     #$00FF
                CMP     #10
                BEQ     _pffast_L210
                LDY     #2
                LDA     [_fcc_img16],Y
                STA     _fcc_tmp_b
                INC
                STA     [_fcc_img16],Y
                LDY     #4
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                LDA     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                BRA     _pffast_L211
_pffast_L210
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                LDY     #2
                LDA     [_fcc_img16],Y
                PHA
                INY
                INY
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                PHA
                FGX2_FARCALL _flsbuf
                PLY
                PLY
                PLY
_pffast_L211
                BRA     _pffast_L208
_pffast_L207
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                LDA     69,S   ; fccstk d=4 b=65
                AND     #$00FF
                PHA
                FGX2_FARCALL _flsbuf
                PLY
                PLY
                PLY
_pffast_L208
_pffast_L206
_pffast_L204
                LDA     _fcc_img31
                AND     #64
                BNE     *+5
                BRL     _pffast_L212
                LDA     [_fcc_img16]
                DEC
                STA     [_fcc_img16]
                BMI     _pffast_L213
                LDY     #2
                LDA     [_fcc_img16],Y
                STA     _fcc_tmp_b
                INC
                STA     [_fcc_img16],Y
                LDY     #4
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                LDA     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     #48
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                AND     #$00FF
                BRL     _pffast_L214
_pffast_L213
                LDY     #12
                LDA     [_fcc_img16],Y
                AND     #128
                BNE     *+5
                BRL     _pffast_L215
                LDA     [_fcc_img16]
                EOR     #$FFFF
                INC
                PHA
                LDY     #10
                LDA     [_fcc_img16],Y
                STA     _fcc_tmp_b
                PLA
                SEC
                SBC     _fcc_tmp_b
                BVC     _pffast_L217
                EOR     #$8000
_pffast_L217
                BPL     _pffast_L215
                LDY     #2
                LDA     [_fcc_img16],Y
                PHA
                INY
                INY
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     #48
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                AND     #$00FF
                CMP     #10
                BEQ     _pffast_L218
                LDY     #2
                LDA     [_fcc_img16],Y
                STA     _fcc_tmp_b
                INC
                STA     [_fcc_img16],Y
                LDY     #4
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                LDA     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                BRA     _pffast_L219
_pffast_L218
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                LDY     #2
                LDA     [_fcc_img16],Y
                PHA
                INY
                INY
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                PHA
                FGX2_FARCALL _flsbuf
                PLY
                PLY
                PLY
_pffast_L219
                BRA     _pffast_L216
_pffast_L215
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                LDA     #48
                PHA
                FGX2_FARCALL _flsbuf
                PLY
                PLY
                PLY
_pffast_L216
_pffast_L214
                LDA     [_fcc_img16]
                DEC
                STA     [_fcc_img16]
                BMI     _pffast_L220
                LDY     #2
                LDA     [_fcc_img16],Y
                STA     _fcc_tmp_b
                INC
                STA     [_fcc_img16],Y
                LDY     #4
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                LDA     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     [_fcc_img22]
                AND     #$00FF
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                AND     #$00FF
                BRL     _pffast_L221
_pffast_L220
                LDY     #12
                LDA     [_fcc_img16],Y
                AND     #128
                BNE     *+5
                BRL     _pffast_L222
                LDA     [_fcc_img16]
                EOR     #$FFFF
                INC
                PHA
                LDY     #10
                LDA     [_fcc_img16],Y
                STA     _fcc_tmp_b
                PLA
                SEC
                SBC     _fcc_tmp_b
                BVC     _pffast_L224
                EOR     #$8000
_pffast_L224
                BPL     _pffast_L222
                LDY     #2
                LDA     [_fcc_img16],Y
                PHA
                INY
                INY
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     [_fcc_img22]
                AND     #$00FF
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                AND     #$00FF
                CMP     #10
                BEQ     _pffast_L225
                LDY     #2
                LDA     [_fcc_img16],Y
                STA     _fcc_tmp_b
                INC
                STA     [_fcc_img16],Y
                LDY     #4
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                LDA     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                BRA     _pffast_L226
_pffast_L225
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                LDY     #2
                LDA     [_fcc_img16],Y
                PHA
                INY
                INY
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                PHA
                FGX2_FARCALL _flsbuf
                PLY
                PLY
                PLY
_pffast_L226
                BRA     _pffast_L223
_pffast_L222
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                LDA     [_fcc_img22]
                AND     #$00FF
                AND     #$00FF
                PHA
                FGX2_FARCALL _flsbuf
                PLY
                PLY
                PLY
_pffast_L223
_pffast_L221
_pffast_L212
                LDX     _fcc_img31
                LDA     #16
                TAY
                TYA
                ORA     #32
                STA     _fcc_tmp_b
                TXA
                AND     _fcc_tmp_b
                CMP     #32
                BEQ     *+5
                BRL     _pffast_L227
                LDA     63,S   ; fccstk d=0 b=63
                SEC
                SBC     59,S   ; fccstk d=0 b=59
                STA     _fcc_img30
                STA     _fcc_tmp_b
                LDA     #0
                SEC
                SBC     _fcc_tmp_b
                BVC     _pffast_L229
                EOR     #$8000
_pffast_L229
                BMI     *+5
                BRL     _pffast_L228
                LDY     #12
                LDA     [_fcc_img16],Y
                TAX
                AND     #128
                BEQ     _pffast_L231
                LDA     [_fcc_img16]
                SEC
                SBC     _fcc_img30
                EOR     #$FFFF
                INC
                PHA
                LDA     _fcc_img17
                STA     _fcc_fpr0+2
                LDA     _fcc_img16
                STA     _fcc_fpr0
                LDY     #10
                LDA     [_fcc_fpr0],Y
                STA     _fcc_tmp_b
                PLA
                JSR     _fcc_lts16
                BRA     _pffast_L232
_pffast_L231
                LDA     _fcc_img17
                STA     _fcc_fpr0+2
                LDA     _fcc_img16
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                SEC
                SBC     _fcc_img30
                TAX
                STZ     _fcc_tmp_b
                TXA
                JSR     _fcc_ges16
_pffast_L232
                CMP     #0
                BEQ     _pffast_L230
                LDA     [_fcc_img16]
                SEC
                SBC     _fcc_img30
                STA     [_fcc_img16]
                LDA     _fcc_img30
                PHA
                PEA     48
                LDY     #2
                LDA     [_fcc_img16],Y
                PHA
                INY
                INY
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                PLA
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL memset
                PLY
                PLY
                PLY
                PLY
                LDY     #2
                LDA     [_fcc_img16],Y
                CLC
                ADC     _fcc_img30
                LDY     #2
                STA     [_fcc_img16],Y
                BRL     _pffast_L233
_pffast_L230
_pffast_L234
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img30
                DEC
                STA     _fcc_img30
                BPL     *+5
                BRL     _pffast_L235
                LDA     [_fcc_img16]
                DEC
                STA     [_fcc_img16]
                BMI     _pffast_L236
                LDY     #2
                LDA     [_fcc_img16],Y
                STA     _fcc_tmp_b
                CLC
                ADC     #1
                STA     [_fcc_img16],Y
                LDY     #4
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                LDA     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     #48
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                AND     #$00FF
                BRL     _pffast_L237
_pffast_L236
                LDY     #12
                LDA     [_fcc_img16],Y
                AND     #128
                CMP     #0
                BNE     *+5
                BRL     _pffast_L238
                LDA     [_fcc_img16]
                EOR     #$FFFF
                INC
                PHA
                LDY     #10
                LDA     [_fcc_img16],Y
                STA     _fcc_tmp_b
                PLA
                SEC
                SBC     _fcc_tmp_b
                BVC     _pffast_L240
                EOR     #$8000
_pffast_L240
                BPL     _pffast_L238
                LDY     #2
                LDA     [_fcc_img16],Y
                PHA
                INY
                INY
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     #48
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                AND     #$00FF
                TAX
                CMP     #10
                BEQ     _pffast_L241
                LDY     #2
                LDA     [_fcc_img16],Y
                STA     _fcc_tmp_b
                CLC
                ADC     #1
                STA     [_fcc_img16],Y
                LDY     #4
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                LDA     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                BRA     _pffast_L242
_pffast_L241
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                LDY     #2
                LDA     [_fcc_img16],Y
                PHA
                INY
                INY
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                PHA
                FGX2_FARCALL _flsbuf
                PLY
                PLY
                PLY
_pffast_L242
                BRA     _pffast_L239
_pffast_L238
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                LDA     #48
                PHA
                FGX2_FARCALL _flsbuf
                PLY
                PLY
                PLY
_pffast_L239
_pffast_L237
                BRL     _pffast_L234
_pffast_L235
_pffast_L233
_pffast_L228
_pffast_L227
                LDA     49,S   ; fccstk d=0 b=49
                STA     _fcc_img30
                STA     _fcc_tmp_b
                LDA     #0
                SEC
                SBC     _fcc_tmp_b
                BVC     _pffast_L244
                EOR     #$8000
_pffast_L244
                BMI     *+5
                BRL     _pffast_L243
                LDY     #12
                LDA     [_fcc_img16],Y
                TAX
                AND     #128
                BEQ     _pffast_L246
                LDA     [_fcc_img16]
                SEC
                SBC     _fcc_img30
                EOR     #$FFFF
                INC
                PHA
                LDA     _fcc_img17
                STA     _fcc_fpr0+2
                LDA     _fcc_img16
                STA     _fcc_fpr0
                LDY     #10
                LDA     [_fcc_fpr0],Y
                STA     _fcc_tmp_b
                PLA
                JSR     _fcc_lts16
                BRA     _pffast_L247
_pffast_L246
                LDA     _fcc_img17
                STA     _fcc_fpr0+2
                LDA     _fcc_img16
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                SEC
                SBC     _fcc_img30
                TAX
                STZ     _fcc_tmp_b
                TXA
                JSR     _fcc_ges16
_pffast_L247
                CMP     #0
                BEQ     _pffast_L245
                LDA     [_fcc_img16]
                SEC
                SBC     _fcc_img30
                STA     [_fcc_img16]
                LDA     _fcc_img30
                PHA
                PEA     48
                LDY     #2
                LDA     [_fcc_img16],Y
                PHA
                INY
                INY
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                PLA
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL memset
                PLY
                PLY
                PLY
                PLY
                LDY     #2
                LDA     [_fcc_img16],Y
                CLC
                ADC     _fcc_img30
                LDY     #2
                STA     [_fcc_img16],Y
                BRL     _pffast_L248
_pffast_L245
_pffast_L249
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img30
                DEC
                STA     _fcc_img30
                BPL     *+5
                BRL     _pffast_L250
                LDA     [_fcc_img16]
                DEC
                STA     [_fcc_img16]
                BMI     _pffast_L251
                LDY     #2
                LDA     [_fcc_img16],Y
                STA     _fcc_tmp_b
                CLC
                ADC     #1
                STA     [_fcc_img16],Y
                LDY     #4
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                LDA     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     #48
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                AND     #$00FF
                BRL     _pffast_L252
_pffast_L251
                LDY     #12
                LDA     [_fcc_img16],Y
                AND     #128
                CMP     #0
                BNE     *+5
                BRL     _pffast_L253
                LDA     [_fcc_img16]
                EOR     #$FFFF
                INC
                PHA
                LDY     #10
                LDA     [_fcc_img16],Y
                STA     _fcc_tmp_b
                PLA
                SEC
                SBC     _fcc_tmp_b
                BVC     _pffast_L255
                EOR     #$8000
_pffast_L255
                BPL     _pffast_L253
                LDY     #2
                LDA     [_fcc_img16],Y
                PHA
                INY
                INY
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     #48
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                AND     #$00FF
                TAX
                CMP     #10
                BEQ     _pffast_L256
                LDY     #2
                LDA     [_fcc_img16],Y
                STA     _fcc_tmp_b
                CLC
                ADC     #1
                STA     [_fcc_img16],Y
                LDY     #4
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                LDA     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                BRA     _pffast_L257
_pffast_L256
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                LDY     #2
                LDA     [_fcc_img16],Y
                PHA
                INY
                INY
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                PHA
                FGX2_FARCALL _flsbuf
                PLY
                PLY
                PLY
_pffast_L257
                BRA     _pffast_L254
_pffast_L253
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                LDA     #48
                PHA
                FGX2_FARCALL _flsbuf
                PLY
                PLY
                PLY
_pffast_L254
_pffast_L252
                BRL     _pffast_L249
_pffast_L250
_pffast_L248
_pffast_L243
                LDA     61,S   ; fccstk d=0 b=61
                STA     _fcc_img30
                LDY     #12
                LDA     [_fcc_img16],Y
                TAX
                AND     #128
                BEQ     _pffast_L259
                LDA     [_fcc_img16]
                SEC
                SBC     _fcc_img30
                EOR     #$FFFF
                INC
                PHA
                LDA     _fcc_img17
                STA     _fcc_fpr0+2
                LDA     _fcc_img16
                STA     _fcc_fpr0
                LDY     #10
                LDA     [_fcc_fpr0],Y
                STA     _fcc_tmp_b
                PLA
                JSR     _fcc_lts16
                BRA     _pffast_L260
_pffast_L259
                LDA     _fcc_img17
                STA     _fcc_fpr0+2
                LDA     _fcc_img16
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                SEC
                SBC     _fcc_img30
                TAX
                STZ     _fcc_tmp_b
                TXA
                JSR     _fcc_ges16
_pffast_L260
                CMP     #0
                BEQ     _pffast_L258
                LDY     #12
                LDA     [_fcc_img16],Y
                AND     #128
                CMP     #0
                BEQ     _pffast_L261
                LDA     _fcc_img30
                PHA
                PEA     10
                LDA     _fcc_img20
                PEI     _fcc_img21
                PEI     _fcc_img20
                FGX2_FARCALL memchr
                PLY
                PLY
                PLY
                PLY
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BNE     _pffast_L258
_pffast_L261
                LDA     [_fcc_img16]
                SEC
                SBC     _fcc_img30
                STA     [_fcc_img16]
                LDA     _fcc_img30
                PHA
                LDY     #2
                LDA     [_fcc_img16],Y
                PHA
                INY
                INY
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                PLA
                PEI     _fcc_fpr0+2
                PHA
                LDA     _fcc_img20
                PEI     _fcc_img21
                PEI     _fcc_img20
                FGX2_FARCALL bcopy
                TSC
                CLC
                ADC     #10
                TCS
                LDA     _fcc_img17
                STA     _fcc_fpr0+2
                LDA     _fcc_img16
                STA     _fcc_fpr0
                LDY     #2
                LDA     [_fcc_fpr0],Y
                CLC
                ADC     _fcc_img30
                LDY     #2
                STA     [_fcc_fpr0],Y
                BRL     _pffast_L262
_pffast_L258
_pffast_L263
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img30
                DEC
                STA     _fcc_img30
                BPL     *+5
                BRL     _pffast_L264
                LDA     [_fcc_img16]
                DEC
                STA     [_fcc_img16]
                BMI     _pffast_L265
                LDY     #2
                LDA     [_fcc_img16],Y
                STA     _fcc_tmp_b
                CLC
                ADC     #1
                STA     [_fcc_img16],Y
                LDY     #4
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                LDA     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     [_fcc_img20]
                INC     _fcc_img20
                AND     #$00FF
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                AND     #$00FF
                BRL     _pffast_L266
_pffast_L265
                LDY     #12
                LDA     [_fcc_img16],Y
                AND     #128
                CMP     #0
                BNE     *+5
                BRL     _pffast_L267
                LDA     [_fcc_img16]
                EOR     #$FFFF
                INC
                PHA
                LDY     #10
                LDA     [_fcc_img16],Y
                STA     _fcc_tmp_b
                PLA
                SEC
                SBC     _fcc_tmp_b
                BVC     _pffast_L269
                EOR     #$8000
_pffast_L269
                BPL     _pffast_L267
                LDY     #2
                LDA     [_fcc_img16],Y
                PHA
                INY
                INY
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     [_fcc_img20]
                INC     _fcc_img20
                AND     #$00FF
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                AND     #$00FF
                TAX
                CMP     #10
                BEQ     _pffast_L270
                LDY     #2
                LDA     [_fcc_img16],Y
                STA     _fcc_tmp_b
                CLC
                ADC     #1
                STA     [_fcc_img16],Y
                LDY     #4
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                LDA     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                BRA     _pffast_L271
_pffast_L270
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                LDY     #2
                LDA     [_fcc_img16],Y
                PHA
                INY
                INY
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                PHA
                FGX2_FARCALL _flsbuf
                PLY
                PLY
                PLY
_pffast_L271
                BRA     _pffast_L268
_pffast_L267
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                LDA     [_fcc_img20]
                INC     _fcc_img20
                AND     #$00FF
                PHA
                FGX2_FARCALL _flsbuf
                PLY
                PLY
                PLY
_pffast_L268
_pffast_L266
                BRL     _pffast_L263
_pffast_L264
_pffast_L262
                LDA     55,S   ; fccstk d=0 b=55
                STA     _fcc_img30
                STA     _fcc_tmp_b
                LDA     #0
                SEC
                SBC     _fcc_tmp_b
                BVC     _pffast_L273
                EOR     #$8000
_pffast_L273
                BMI     *+5
                BRL     _pffast_L272
                LDY     #12
                LDA     [_fcc_img16],Y
                TAX
                AND     #128
                BEQ     _pffast_L275
                LDA     [_fcc_img16]
                SEC
                SBC     _fcc_img30
                EOR     #$FFFF
                INC
                PHA
                LDA     _fcc_img17
                STA     _fcc_fpr0+2
                LDA     _fcc_img16
                STA     _fcc_fpr0
                LDY     #10
                LDA     [_fcc_fpr0],Y
                STA     _fcc_tmp_b
                PLA
                JSR     _fcc_lts16
                BRA     _pffast_L276
_pffast_L275
                LDA     _fcc_img17
                STA     _fcc_fpr0+2
                LDA     _fcc_img16
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                SEC
                SBC     _fcc_img30
                TAX
                STZ     _fcc_tmp_b
                TXA
                JSR     _fcc_ges16
_pffast_L276
                CMP     #0
                BEQ     _pffast_L274
                LDA     [_fcc_img16]
                SEC
                SBC     _fcc_img30
                STA     [_fcc_img16]
                LDA     _fcc_img30
                PHA
                PEA     48
                LDY     #2
                LDA     [_fcc_img16],Y
                PHA
                INY
                INY
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                PLA
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL memset
                PLY
                PLY
                PLY
                PLY
                LDA     _fcc_img17
                STA     _fcc_fpr0+2
                LDA     _fcc_img16
                STA     _fcc_fpr0
                LDY     #2
                LDA     [_fcc_fpr0],Y
                CLC
                ADC     _fcc_img30
                LDY     #2
                STA     [_fcc_fpr0],Y
                BRL     _pffast_L277
_pffast_L274
_pffast_L278
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img30
                DEC
                STA     _fcc_img30
                BPL     *+5
                BRL     _pffast_L279
                LDA     [_fcc_img16]
                DEC
                STA     [_fcc_img16]
                BMI     _pffast_L280
                LDY     #2
                LDA     [_fcc_img16],Y
                STA     _fcc_tmp_b
                CLC
                ADC     #1
                STA     [_fcc_img16],Y
                LDY     #4
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                LDA     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     #48
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                AND     #$00FF
                BRL     _pffast_L281
_pffast_L280
                LDY     #12
                LDA     [_fcc_img16],Y
                AND     #128
                CMP     #0
                BNE     *+5
                BRL     _pffast_L282
                LDA     [_fcc_img16]
                EOR     #$FFFF
                INC
                PHA
                LDY     #10
                LDA     [_fcc_img16],Y
                STA     _fcc_tmp_b
                PLA
                SEC
                SBC     _fcc_tmp_b
                BVC     _pffast_L284
                EOR     #$8000
_pffast_L284
                BPL     _pffast_L282
                LDY     #2
                LDA     [_fcc_img16],Y
                PHA
                INY
                INY
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     #48
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                AND     #$00FF
                TAX
                CMP     #10
                BEQ     _pffast_L285
                LDY     #2
                LDA     [_fcc_img16],Y
                STA     _fcc_tmp_b
                CLC
                ADC     #1
                STA     [_fcc_img16],Y
                LDY     #4
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                LDA     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                BRA     _pffast_L286
_pffast_L285
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                LDY     #2
                LDA     [_fcc_img16],Y
                PHA
                INY
                INY
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                PHA
                FGX2_FARCALL _flsbuf
                PLY
                PLY
                PLY
_pffast_L286
                BRA     _pffast_L283
_pffast_L282
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                LDA     #48
                PHA
                FGX2_FARCALL _flsbuf
                PLY
                PLY
                PLY
_pffast_L283
_pffast_L281
                BRL     _pffast_L278
_pffast_L279
_pffast_L277
_pffast_L272
                LDA     _fcc_img31
                AND     #16
                BNE     *+5
                BRL     _pffast_L287
                LDA     63,S   ; fccstk d=0 b=63
                SEC
                SBC     59,S   ; fccstk d=0 b=59
                STA     _fcc_img30
                STA     _fcc_tmp_b
                LDA     #0
                SEC
                SBC     _fcc_tmp_b
                BVC     _pffast_L289
                EOR     #$8000
_pffast_L289
                BMI     *+5
                BRL     _pffast_L288
                LDY     #12
                LDA     [_fcc_img16],Y
                TAX
                AND     #128
                BEQ     _pffast_L291
                LDA     [_fcc_img16]
                SEC
                SBC     _fcc_img30
                EOR     #$FFFF
                INC
                PHA
                LDA     _fcc_img17
                STA     _fcc_fpr0+2
                LDA     _fcc_img16
                STA     _fcc_fpr0
                LDY     #10
                LDA     [_fcc_fpr0],Y
                STA     _fcc_tmp_b
                PLA
                JSR     _fcc_lts16
                BRA     _pffast_L292
_pffast_L291
                LDA     _fcc_img17
                STA     _fcc_fpr0+2
                LDA     _fcc_img16
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                SEC
                SBC     _fcc_img30
                TAX
                STZ     _fcc_tmp_b
                TXA
                JSR     _fcc_ges16
_pffast_L292
                CMP     #0
                BEQ     _pffast_L290
                LDA     [_fcc_img16]
                SEC
                SBC     _fcc_img30
                STA     [_fcc_img16]
                LDA     _fcc_img30
                PHA
                PEA     32
                LDY     #2
                LDA     [_fcc_img16],Y
                PHA
                INY
                INY
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                PLA
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL memset
                PLY
                PLY
                PLY
                PLY
                LDY     #2
                LDA     [_fcc_img16],Y
                CLC
                ADC     _fcc_img30
                LDY     #2
                STA     [_fcc_img16],Y
                BRL     _pffast_L293
_pffast_L290
_pffast_L294
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img30
                DEC
                STA     _fcc_img30
                BPL     *+5
                BRL     _pffast_L295
                LDA     [_fcc_img16]
                DEC
                STA     [_fcc_img16]
                BMI     _pffast_L296
                LDY     #2
                LDA     [_fcc_img16],Y
                STA     _fcc_tmp_b
                CLC
                ADC     #1
                STA     [_fcc_img16],Y
                LDY     #4
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                LDA     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     #32
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                AND     #$00FF
                BRL     _pffast_L297
_pffast_L296
                LDY     #12
                LDA     [_fcc_img16],Y
                AND     #128
                CMP     #0
                BNE     *+5
                BRL     _pffast_L298
                LDA     [_fcc_img16]
                EOR     #$FFFF
                INC
                PHA
                LDY     #10
                LDA     [_fcc_img16],Y
                STA     _fcc_tmp_b
                PLA
                SEC
                SBC     _fcc_tmp_b
                BVC     _pffast_L300
                EOR     #$8000
_pffast_L300
                BPL     _pffast_L298
                LDY     #2
                LDA     [_fcc_img16],Y
                PHA
                INY
                INY
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     #32
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                AND     #$00FF
                TAX
                CMP     #10
                BEQ     _pffast_L301
                LDY     #2
                LDA     [_fcc_img16],Y
                STA     _fcc_tmp_b
                CLC
                ADC     #1
                STA     [_fcc_img16],Y
                LDY     #4
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                LDA     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                BRA     _pffast_L302
_pffast_L301
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                LDY     #2
                LDA     [_fcc_img16],Y
                PHA
                INY
                INY
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                PHA
                FGX2_FARCALL _flsbuf
                PLY
                PLY
                PLY
_pffast_L302
                BRA     _pffast_L299
_pffast_L298
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                LDA     #32
                PHA
                FGX2_FARCALL _flsbuf
                PLY
                PLY
                PLY
_pffast_L299
_pffast_L297
                BRL     _pffast_L294
_pffast_L295
_pffast_L293
_pffast_L288
_pffast_L287
                LDA     19,S   ; fccstk d=0 b=19
                PHA
                LDA     65,S   ; fccstk d=2 b=63
                PHA
                LDA     63,S   ; fccstk d=4 b=59
                STA     _fcc_tmp_b
                PLA
                LDX     _fcc_tmp_b
                STA     _fcc_tmp_b
                TXA
                SEC
                SBC     _fcc_tmp_b
                BVC     _pffast_L305
                EOR     #$8000
_pffast_L305
                BPL     _pffast_L303
                LDA     65,S   ; fccstk d=2 b=63
                BRA     _pffast_L304
_pffast_L303
                LDA     61,S   ; fccstk d=2 b=59
_pffast_L304
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     19,S   ; fccstk d=0 b=19
                BRL     _pffast_L27
_pffast_L66
                LDA     19,S   ; fccstk d=0 b=19
                TAY
                BRL     ref_doprnt_bandx
_pffast_L67
                LDA     [_fcc_img16]
                DEC
                STA     [_fcc_img16]
                BMI     _pffast_L306
                LDY     #2
                LDA     [_fcc_img16],Y
                STA     _fcc_tmp_b
                INC
                STA     [_fcc_img16],Y
                LDY     #4
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                LDA     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     [_fcc_img22]
                AND     #$00FF
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                AND     #$00FF
                BRL     _pffast_L307
_pffast_L306
                LDY     #12
                LDA     [_fcc_img16],Y
                AND     #128
                BNE     *+5
                BRL     _pffast_L308
                LDA     [_fcc_img16]
                EOR     #$FFFF
                INC
                PHA
                LDY     #10
                LDA     [_fcc_img16],Y
                STA     _fcc_tmp_b
                PLA
                SEC
                SBC     _fcc_tmp_b
                BVC     _pffast_L310
                EOR     #$8000
_pffast_L310
                BPL     _pffast_L308
                LDY     #2
                LDA     [_fcc_img16],Y
                PHA
                INY
                INY
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     [_fcc_img22]
                AND     #$00FF
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                AND     #$00FF
                TAX
                CMP     #10
                BEQ     _pffast_L311
                LDY     #2
                LDA     [_fcc_img16],Y
                STA     _fcc_tmp_b
                INC
                STA     [_fcc_img16],Y
                LDY     #4
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                LDA     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                BRA     _pffast_L312
_pffast_L311
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                LDY     #2
                LDA     [_fcc_img16],Y
                PHA
                INY
                INY
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                PHA
                FGX2_FARCALL _flsbuf
                PLY
                PLY
                PLY
_pffast_L312
                BRA     _pffast_L309
_pffast_L308
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                LDA     [_fcc_img22]
                AND     #$00FF
                AND     #$00FF
                PHA
                FGX2_FARCALL _flsbuf
                PLY
                PLY
                PLY
_pffast_L309
_pffast_L307
                LDA     19,S   ; fccstk d=0 b=19
                INC
                STA     19,S   ; fccstk d=0 b=19
_pffast_L27
_pffast_L6
                LDA     _fcc_img23
                STA     _fcc_ptr+2
                LDA     _fcc_img22
                CLC
                ADC     #1
                STA     _fcc_img22
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                BRL     _pffast_L5
_pffast_L7
                LDA     #0
                TAY
ref_doprnt_bandx
                TSC
                CLC
                ADC     #ref_doprnt_FRAMESIZE-32
                TCS
                PLA
                STA     _fcc_img31
                PLA
                STA     _fcc_img30
                PLA
                STA     _fcc_img29
                PLA
                STA     _fcc_img28
                PLA
                STA     _fcc_img27
                PLA
                STA     _fcc_img26
                PLA
                STA     _fcc_img25
                PLA
                STA     _fcc_img24
                PLA
                STA     _fcc_img23
                PLA
                STA     _fcc_img22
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
ref_doprnt_FRAMESIZE   EQU     456
ref_doprnt_STKGUARD    EQU     1
                FGX2_EXPORT line
line            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #line_FRAMESIZE
line_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #2
                CLC
                ADC     #64
                CLC
                ADC     #128
                STA     19,S   ; fccstk d=0 b=19
                LDA     8+line_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_fpr0+2
                LDA     6+line_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_ptr+2
                LDA     _fcc_fpr0
                STA     _fcc_tmp_b
                STA     9,S   ; fccstk d=0 b=9
                LDA     _fcc_ptr+2
                STA     11,S   ; fccstk d=0 b=11
                LDA     8+line_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_fpr0+2
                LDA     6+line_FRAMESIZE,S   ; fccstk d=0 b=6 fs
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
                LDA     10+line_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                STA     17,S   ; fccstk d=0 b=17
                STZ     _fcc_ptr+2
                TSC
                CLC
                ADC     #12+line_FRAMESIZE
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #4
                INC
                AND     #65534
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
                LDA     22+line_FRAMESIZE,S   ; fccstk d=8 b=14 fs
                STA     _fcc_fpr0+2
                LDA     20+line_FRAMESIZE,S   ; fccstk d=8 b=12 fs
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
                ADC     #line_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
line_FRAMESIZE   EQU     22
line_STKGUARD    EQU     0
                FGX2_EXPORT ref
ref            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #ref_FRAMESIZE
ref_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #2
                CLC
                ADC     #64
                CLC
                ADC     #128
                STA     19,S   ; fccstk d=0 b=19
                LDA     8+ref_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_fpr0+2
                LDA     6+ref_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_ptr+2
                LDA     _fcc_fpr0
                STA     _fcc_tmp_b
                STA     9,S   ; fccstk d=0 b=9
                LDA     _fcc_ptr+2
                STA     11,S   ; fccstk d=0 b=11
                LDA     8+ref_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_fpr0+2
                LDA     6+ref_FRAMESIZE,S   ; fccstk d=0 b=6 fs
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
                LDA     10+ref_FRAMESIZE,S   ; fccstk d=0 b=10 fs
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
                INC
                AND     #65534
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
                LDA     22+ref_FRAMESIZE,S   ; fccstk d=8 b=14 fs
                STA     _fcc_fpr0+2
                LDA     20+ref_FRAMESIZE,S   ; fccstk d=8 b=12 fs
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL ref_doprnt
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
same_stkok
                LDA     12+same_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                CMP     10+same_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                BNE     _pffast_L314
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
                LDA     #c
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
                BEQ     _pffast_L313
_pffast_L314
                INC     bad
                LDA     10+same_FRAMESIZE,S   ; fccstk d=0 b=10 fs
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
                LDA     18+same_FRAMESIZE,S   ; fccstk d=6 b=12 fs
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #c
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     18+same_FRAMESIZE,S   ; fccstk d=12 b=6 fs
                STA     _fcc_fpr0+2
                LDA     16+same_FRAMESIZE,S   ; fccstk d=12 b=4 fs
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S3
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL printf
                TSC
                CLC
                ADC     #20
                TCS
_pffast_L313
                LDA     8+same_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                CMP     10+same_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                BNE     _pffast_L316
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
                BEQ     _pffast_L315
_pffast_L316
                INC     bad
                LDA     10+same_FRAMESIZE,S   ; fccstk d=0 b=10 fs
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
                LDA     14+same_FRAMESIZE,S   ; fccstk d=6 b=8 fs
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
                LDA     18+same_FRAMESIZE,S   ; fccstk d=12 b=6 fs
                STA     _fcc_fpr0+2
                LDA     16+same_FRAMESIZE,S   ; fccstk d=12 b=4 fs
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S4
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL printf
                TSC
                CLC
                ADC     #20
                TCS
_pffast_L315
                LDA     #0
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
                PEI     _fcc_img22
                TSC
                SEC
                SBC     #main_FRAMESIZE-14
main_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #0
                STA     _fcc_img22
_pffast_L317
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img22
                TAX
                SEC
                SBC     #5
                BVC     _pffast_L320
                EOR     #$8000
_pffast_L320
                BMI     *+5
                BRL     _pffast_L319
                LDA     _fcc_img22
                ASL
                TAX
                LDA:    sizes,X
                STA     _fcc_img17
                LDA     #0
                STA     _fcc_img16
_pffast_L321
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                TAX
                SEC
                SBC     #25
                BVC     _pffast_L324
                EOR     #$8000
_pffast_L324
                BMI     *+5
                BRL     _pffast_L323
                LDA     #0
                STA     _fcc_img18
_pffast_L325
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img18
                TAX
                SEC
                SBC     #15
                BVC     _pffast_L328
                EOR     #$8000
_pffast_L328
                BMI     *+5
                BRL     _pffast_L327
                LDA     _fcc_img16
                SEC
                SBC     #14
                BVC     _pffast_L330
                EOR     #$8000
_pffast_L330
                BMI     _pffast_L329
                LDA     _fcc_img16
                SEC
                SBC     #18
                BVC     _pffast_L331
                EOR     #$8000
_pffast_L331
                BPL     _pffast_L329
                LDA     _fcc_img18
                ASL
                TAX
                LDA:    ival,X
                TAX
                CMP     #10
                BNE     _pffast_L329
                BRL     _pffast_L326
_pffast_L329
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
                STA     _fcc_img21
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
                LDA     #c
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL line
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
                LDA     _fcc_img21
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
                TAY
                TSC
                CLC
                ADC     #10
                TCS
                TYA
_pffast_L326
                INC     _fcc_img18
                BRL     _pffast_L325
_pffast_L327
_pffast_L322
                INC     _fcc_img16
                BRL     _pffast_L321
_pffast_L323
                LDA     #0
                STA     _fcc_img16
_pffast_L332
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                TAX
                SEC
                SBC     #11
                BVC     _pffast_L335
                EOR     #$8000
_pffast_L335
                BMI     *+5
                BRL     _pffast_L334
                LDA     #0
                STA     _fcc_img18
_pffast_L336
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img18
                TAX
                SEC
                SBC     #20
                BVC     _pffast_L339
                EOR     #$8000
_pffast_L339
                BMI     *+5
                BRL     _pffast_L338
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
                STA     _fcc_img21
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
                LDA     #c
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL line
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
                LDA     _fcc_img21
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
                TAY
                TSC
                CLC
                ADC     #10
                TCS
                TYA
_pffast_L337
                INC     _fcc_img18
                BRL     _pffast_L336
_pffast_L338
_pffast_L333
                INC     _fcc_img16
                BRL     _pffast_L332
_pffast_L334
                LDA     #0
                STA     _fcc_img16
_pffast_L340
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                TAX
                SEC
                SBC     #22
                BVC     _pffast_L343
                EOR     #$8000
_pffast_L343
                BMI     *+5
                BRL     _pffast_L342
                LDA     #0
                STA     _fcc_img18
_pffast_L344
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img18
                TAX
                SEC
                SBC     #15
                BVC     _pffast_L347
                EOR     #$8000
_pffast_L347
                BMI     *+5
                BRL     _pffast_L346
                LDA     _fcc_img16
                SEC
                SBC     #20
                BVC     _pffast_L350
                EOR     #$8000
_pffast_L350
                BMI     _pffast_L349
                LDA     _fcc_img18
                ASL
                TAX
                LDA:    ival,X
                TAX
                SEC
                SBC     #32
                BVC     _pffast_L351
                EOR     #$8000
_pffast_L351
                BPL     *+5
                BRL     _pffast_L348
_pffast_L349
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
                LDA:    xfmt+2,X
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA:    xfmt,X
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
                STA     _fcc_img21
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
                LDA:    xfmt+2,X
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA:    xfmt,X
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
                LDA:    xfmt+2,X
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA:    xfmt,X
                PEI     _fcc_fpr0+2
                PHA
                LDA     _fcc_img17
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #c
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL line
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
                LDA     _fcc_img21
                PHA
                LDA     _fcc_img16
                ASL
                ASL
                TAX
                SEP     #$20
                MX      %10
                LDA:    xfmt+2,X
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA:    xfmt,X
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL same
                TAY
                TSC
                CLC
                ADC     #10
                TCS
                TYA
_pffast_L348
_pffast_L345
                INC     _fcc_img18
                BRL     _pffast_L344
_pffast_L346
_pffast_L341
                INC     _fcc_img16
                BRL     _pffast_L340
_pffast_L342
                LDA     #0
                STA     _fcc_img16
_pffast_L352
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                TAX
                SEC
                SBC     #14
                BVC     _pffast_L355
                EOR     #$8000
_pffast_L355
                BMI     *+5
                BRL     _pffast_L354
                LDA     #0
                STA     _fcc_img18
_pffast_L356
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img18
                TAX
                SEC
                SBC     #20
                BVC     _pffast_L359
                EOR     #$8000
_pffast_L359
                BMI     *+5
                BRL     _pffast_L358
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
                LDA:    Xfmt+2,X
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA:    Xfmt,X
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
                STA     _fcc_img21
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
                LDA:    Xfmt+2,X
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA:    Xfmt,X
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
                LDA:    Xfmt+2,X
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA:    Xfmt,X
                PEI     _fcc_fpr0+2
                PHA
                LDA     _fcc_img17
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #c
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL line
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
                LDA     _fcc_img21
                PHA
                LDA     _fcc_img16
                ASL
                ASL
                TAX
                SEP     #$20
                MX      %10
                LDA:    Xfmt+2,X
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA:    Xfmt,X
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL same
                TAY
                TSC
                CLC
                ADC     #10
                TCS
                TYA
_pffast_L357
                INC     _fcc_img18
                BRL     _pffast_L356
_pffast_L358
_pffast_L353
                INC     _fcc_img16
                BRL     _pffast_L352
_pffast_L354
                LDA     #0
                STA     _fcc_img16
_pffast_L360
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                TAX
                SEC
                SBC     #12
                BVC     _pffast_L363
                EOR     #$8000
_pffast_L363
                BMI     *+5
                BRL     _pffast_L362
                LDA     #0
                STA     _fcc_img18
_pffast_L364
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img18
                TAX
                SEC
                SBC     #12
                BVC     _pffast_L367
                EOR     #$8000
_pffast_L367
                BMI     *+5
                BRL     _pffast_L366
                LDA     _fcc_img18
                ASL
                ASL
                ASL
                CLC
                ADC     #qval
                TAX
                LDY     #6
                LDA:    6,X
                STA     _fcc_q3
                LDY     #4
                LDA:    4,X
                STA     _fcc_q2
                LDY     #2
                LDA:    2,X
                STA     _fcc_long_hi
                LDY     #0
                LDA:    0,X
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
                ASL
                ASL
                TAX
                SEP     #$20
                MX      %10
                LDA:    qfmt+2,X
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA:    qfmt,X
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
                ADC     #18
                TCS
                TYA
                STA     _fcc_img21
                LDA     _fcc_img18
                ASL
                ASL
                ASL
                CLC
                ADC     #qval
                TAX
                LDY     #6
                LDA:    6,X
                STA     _fcc_q3
                LDY     #4
                LDA:    4,X
                STA     _fcc_q2
                LDY     #2
                LDA:    2,X
                STA     _fcc_long_hi
                LDY     #0
                LDA:    0,X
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
                ASL
                ASL
                TAX
                SEP     #$20
                MX      %10
                LDA:    qfmt+2,X
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA:    qfmt,X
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
                ADC     #18
                TCS
                TYA
                STA     _fcc_img19
                LDA     _fcc_img18
                ASL
                ASL
                ASL
                CLC
                ADC     #qval
                TAX
                LDY     #6
                LDA:    6,X
                STA     _fcc_q3
                LDY     #4
                LDA:    4,X
                STA     _fcc_q2
                LDY     #2
                LDA:    2,X
                STA     _fcc_long_hi
                LDY     #0
                LDA:    0,X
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
                ASL
                ASL
                TAX
                SEP     #$20
                MX      %10
                LDA:    qfmt+2,X
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA:    qfmt,X
                PEI     _fcc_fpr0+2
                PHA
                LDA     _fcc_img17
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #c
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL line
                TAY
                TSC
                CLC
                ADC     #18
                TCS
                TYA
                STA     _fcc_img20
                PHA
                LDA     _fcc_img19
                PHA
                LDA     _fcc_img21
                PHA
                LDA     _fcc_img16
                ASL
                ASL
                TAX
                SEP     #$20
                MX      %10
                LDA:    qfmt+2,X
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA:    qfmt,X
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL same
                TAY
                TSC
                CLC
                ADC     #10
                TCS
                TYA
_pffast_L365
                INC     _fcc_img18
                BRL     _pffast_L364
_pffast_L366
_pffast_L361
                INC     _fcc_img16
                BRL     _pffast_L360
_pffast_L362
                LDA     #0
                STA     _fcc_img16
_pffast_L368
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                TAX
                SEC
                SBC     #12
                BVC     _pffast_L371
                EOR     #$8000
_pffast_L371
                BMI     *+5
                BRL     _pffast_L370
                LDA     #0
                STA     _fcc_img18
_pffast_L372
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img18
                TAX
                SEC
                SBC     #4
                BVC     _pffast_L375
                EOR     #$8000
_pffast_L375
                BMI     *+5
                BRL     _pffast_L374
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
                STA     _fcc_img21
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
                LDA     #c
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL line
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
                LDA     _fcc_img21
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
                TAY
                TSC
                CLC
                ADC     #10
                TCS
                TYA
_pffast_L373
                INC     _fcc_img18
                BRL     _pffast_L372
_pffast_L374
_pffast_L369
                INC     _fcc_img16
                BRL     _pffast_L368
_pffast_L370
_pffast_L318
                INC     _fcc_img22
                BRL     _pffast_L317
_pffast_L319
                LDA     #79
                STA     _fcc_img17
                LDA     #0
                STA     _fcc_img22
_pffast_L376
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img22
                TAX
                SEC
                SBC     #1
                BVC     _pffast_L379
                EOR     #$8000
_pffast_L379
                BMI     *+5
                BRL     _pffast_L378
                LDA     #0
                STA     _fcc_img16
_pffast_L380
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                TAX
                SEC
                SBC     #14
                BVC     _pffast_L383
                EOR     #$8000
_pffast_L383
                BMI     *+5
                BRL     _pffast_L382
                LDA     #0
                STA     _fcc_img18
_pffast_L384
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img18
                TAX
                SEC
                SBC     #4
                BVC     _pffast_L387
                EOR     #$8000
_pffast_L387
                BMI     *+5
                BRL     _pffast_L386
                LDA     _fcc_img18
                ASL
                ASL
                ASL
                CLC
                ADC     #fval
                TAX
                LDY     #6
                LDA:    6,X
                STA     _fcc_q3
                LDY     #4
                LDA:    4,X
                STA     _fcc_q2
                LDY     #2
                LDA:    2,X
                STA     _fcc_long_hi
                LDY     #0
                LDA:    0,X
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
                ASL
                ASL
                TAX
                SEP     #$20
                MX      %10
                LDA:    ffmt+2,X
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA:    ffmt,X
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
                ADC     #18
                TCS
                TYA
                STA     _fcc_img21
                LDA     _fcc_img18
                ASL
                ASL
                ASL
                CLC
                ADC     #fval
                TAX
                LDY     #6
                LDA:    6,X
                STA     _fcc_q3
                LDY     #4
                LDA:    4,X
                STA     _fcc_q2
                LDY     #2
                LDA:    2,X
                STA     _fcc_long_hi
                LDY     #0
                LDA:    0,X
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
                ASL
                ASL
                TAX
                SEP     #$20
                MX      %10
                LDA:    ffmt+2,X
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA:    ffmt,X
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
                ADC     #18
                TCS
                TYA
                STA     _fcc_img19
                LDA     _fcc_img18
                ASL
                ASL
                ASL
                CLC
                ADC     #fval
                TAX
                LDY     #6
                LDA:    6,X
                STA     _fcc_q3
                LDY     #4
                LDA:    4,X
                STA     _fcc_q2
                LDY     #2
                LDA:    2,X
                STA     _fcc_long_hi
                LDY     #0
                LDA:    0,X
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
                ASL
                ASL
                TAX
                SEP     #$20
                MX      %10
                LDA:    ffmt+2,X
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA:    ffmt,X
                PEI     _fcc_fpr0+2
                PHA
                LDA     _fcc_img17
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #c
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL line
                TAY
                TSC
                CLC
                ADC     #18
                TCS
                TYA
                STA     _fcc_img20
                PHA
                LDA     _fcc_img19
                PHA
                LDA     _fcc_img21
                PHA
                LDA     _fcc_img16
                ASL
                ASL
                TAX
                SEP     #$20
                MX      %10
                LDA:    ffmt+2,X
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA:    ffmt,X
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL same
                TAY
                TSC
                CLC
                ADC     #10
                TCS
                TYA
_pffast_L385
                INC     _fcc_img18
                BRL     _pffast_L384
_pffast_L386
_pffast_L381
                INC     _fcc_img16
                BRL     _pffast_L380
_pffast_L382
_pffast_L377
                INC     _fcc_img22
                BRL     _pffast_L376
_pffast_L378
                LDA     #1
                STA     _fcc_img17
_pffast_L388
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img17
                TAX
                SEC
                SBC     #60
                BVC     _pffast_L391
                EOR     #$8000
_pffast_L391
                BMI     *+5
                BRL     _pffast_L390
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
                LDA     #_pffast_S120
                PEI     _fcc_fpr0+2
                PHA
                PEA     255
                LDA     #5
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S119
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
                STA     _fcc_img21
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
                LDA     #_pffast_S120
                PEI     _fcc_fpr0+2
                PHA
                PEA     255
                LDA     #5
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S119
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
                LDA     #_pffast_S120
                PEI     _fcc_fpr0+2
                PHA
                PEA     255
                LDA     #5
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S119
                PEI     _fcc_fpr0+2
                PHA
                LDA     _fcc_img17
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #c
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL line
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
                LDA     _fcc_img21
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S121
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL same
                TSC
                CLC
                ADC     #10
                TCS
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
                LDA     #_pffast_S124
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S123
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S53
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S54
                PEI     _fcc_fpr0+2
                PHA
                PEA     22
                LDA     #$FFFF
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S122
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
                STA     _fcc_img21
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
                LDA     #_pffast_S124
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S123
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S53
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S54
                PEI     _fcc_fpr0+2
                PHA
                PEA     22
                LDA     #$FFFF
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S122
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
                LDA     #_pffast_S124
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S123
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S53
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S54
                PEI     _fcc_fpr0+2
                PHA
                PEA     22
                LDA     #$FFFF
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S122
                PEI     _fcc_fpr0+2
                PHA
                LDA     _fcc_img17
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #c
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL line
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
                LDA     _fcc_img21
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S125
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL same
                TSC
                CLC
                ADC     #10
                TCS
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
                LDA     #_pffast_S127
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
                LDA     #_pffast_S126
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
                STA     _fcc_img21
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
                LDA     #_pffast_S127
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
                LDA     #_pffast_S126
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
                LDA     #_pffast_S127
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
                LDA     #_pffast_S126
                PEI     _fcc_fpr0+2
                PHA
                LDA     _fcc_img17
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #c
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL line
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
                LDA     _fcc_img21
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S128
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL same
                TSC
                CLC
                ADC     #10
                TCS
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
                LDA     #_pffast_S129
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
                STA     _fcc_img21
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
                LDA     #_pffast_S129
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
                LDA     #_pffast_S129
                PEI     _fcc_fpr0+2
                PHA
                LDA     _fcc_img17
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #c
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL line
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
                LDA     _fcc_img21
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S130
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL same
                TSC
                CLC
                ADC     #10
                TCS
                LDA     #0
                STA     19,S   ; fccstk d=0 b=19
                STA     17,S   ; fccstk d=0 b=17
                STA     15,S   ; fccstk d=0 b=15
                PEA     255
                LDA     #8
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S132
                PEI     _fcc_fpr0+2
                PHA
                PEA     2
                PEA     6
                LDA     #$FFFC
                PHA
                PEA     5
                LDA     #4
                PHA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #14
                PEI     _fcc_fpr0+2
                PHA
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
                LDA     #_pffast_S131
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
                ADC     #42
                TCS
                TYA
                STA     _fcc_img21
                PEA     255
                LDA     #8
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S132
                PEI     _fcc_fpr0+2
                PHA
                PEA     2
                PEA     6
                LDA     #$FFFC
                PHA
                PEA     5
                LDA     #4
                PHA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #16
                PEI     _fcc_fpr0+2
                PHA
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
                LDA     #_pffast_S131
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
                ADC     #42
                TCS
                TYA
                STA     _fcc_img19
                PEA     255
                LDA     #8
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S132
                PEI     _fcc_fpr0+2
                PHA
                PEA     2
                PEA     6
                LDA     #$FFFC
                PHA
                PEA     5
                LDA     #4
                PHA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #18
                PEI     _fcc_fpr0+2
                PHA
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
                LDA     #_pffast_S131
                PEI     _fcc_fpr0+2
                PHA
                LDA     _fcc_img17
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #c
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL line
                TAY
                TSC
                CLC
                ADC     #42
                TCS
                TYA
                STA     _fcc_img20
                PHA
                LDA     _fcc_img19
                PHA
                LDA     _fcc_img21
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S133
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL same
                TSC
                CLC
                ADC     #10
                TCS
                LDA     15,S   ; fccstk d=0 b=15
                CMP     #14
                BNE     _pffast_L393
                LDA     17,S   ; fccstk d=0 b=17
                CMP     #14
                BNE     _pffast_L393
                LDA     19,S   ; fccstk d=0 b=19
                CMP     #14
                BEQ     _pffast_L392
_pffast_L393
                INC     bad
_pffast_L392
_pffast_L389
                LDA     _fcc_img17
                TAX
                CLC
                ADC     #3
                STA     _fcc_img17
                BRL     _pffast_L388
_pffast_L390
                LDA     #1
                STA     _fcc_img17
_pffast_L394
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img17
                TAX
                SEC
                SBC     #70
                BVC     _pffast_L397
                EOR     #$8000
_pffast_L397
                BMI     *+5
                BRL     _pffast_L396
                LDA     #10
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S136
                PEI     _fcc_fpr0+2
                PHA
                LDA     #7001
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S135
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S134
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
                ADC     #22
                TCS
                TYA
                STA     _fcc_img19
                LDA     #10
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S136
                PEI     _fcc_fpr0+2
                PHA
                LDA     #7001
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S135
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S134
                PEI     _fcc_fpr0+2
                PHA
                LDA     _fcc_img17
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #c
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL line
                TAY
                TSC
                CLC
                ADC     #22
                TCS
                TYA
                STA     _fcc_img20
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
                FGX2_FARCALL strcpy
                PLY
                PLY
                PLY
                PLY
                LDA     _fcc_img20
                PHA
                LDA     _fcc_img19
                PHA
                LDA     _fcc_img19
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S137
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL same
                TSC
                CLC
                ADC     #10
                TCS
_pffast_L395
                LDA     _fcc_img17
                TAX
                CLC
                ADC     #4
                STA     _fcc_img17
                BRL     _pffast_L394
_pffast_L396
                LDA     bad
                BEQ     _pffast_L398
                LDA     bad
                STA     _fcc_tmp_b
                LDA     #40
                SEC
                SBC     _fcc_tmp_b
                BVC     _pffast_L402
                EOR     #$8000
_pffast_L402
                BPL     _pffast_L400
                LDA     #41
                BRA     _pffast_L401
_pffast_L400
                LDA     bad
_pffast_L401
                BRA     _pffast_L399
_pffast_L398
                LDA     #42
_pffast_L399
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-14
                TCS
                PLA
                STA     _fcc_img22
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
main_FRAMESIZE   EQU     34
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 100
]__lc_fltused   =       1
