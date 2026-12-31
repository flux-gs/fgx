                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from pffast.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT _pffast_out
_pffast_out            ENT
                PEI     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img18
                PEI     _fcc_img19
                PEI     _fcc_img20
_pffast_out_stkok
                LDA     4+_pffast_out_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_img16
                LDA     6+_pffast_out_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_img17
                LDA     8+_pffast_out_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_img18
                LDA     10+_pffast_out_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                STA     _fcc_img19
                LDA     12+_pffast_out_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                STA     _fcc_img20
_pffast_L0
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img20
                DEC
                STA     _fcc_img20
                BPL     *+5
                BRL     _pffast_L1
                LDA     [_fcc_img16]
                DEC
                STA     [_fcc_img16]
                BMI     _pffast_L2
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
                LDA     [_fcc_img18]
                AND     #$00FF
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                AND     #$00FF
                BRL     _pffast_L3
_pffast_L2
                LDY     #12
                LDA     [_fcc_img16],Y
                AND     #128
                BNE     *+5
                BRL     _pffast_L4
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
                BVC     _pffast_L6
                EOR     #$8000
_pffast_L6
                BPL     _pffast_L4
                LDY     #2
                LDA     [_fcc_img16],Y
                PHA
                INY
                INY
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     [_fcc_img18]
                AND     #$00FF
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                AND     #$00FF
                TAX
                CMP     #10
                BEQ     _pffast_L7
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
                BRA     _pffast_L8
_pffast_L7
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
_pffast_L8
                BRA     _pffast_L5
_pffast_L4
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                LDA     [_fcc_img18]
                AND     #$00FF
                PHA
                FGX2_FARCALL _flsbuf
                PLY
                PLY
                PLY
_pffast_L5
_pffast_L3
                LDA     _fcc_img19
                STA     _fcc_fpr0+2
                LDA     _fcc_img18
                STA     _fcc_fpr0
                LDA     14+_pffast_out_FRAMESIZE,S   ; fccstk d=0 b=14 fs
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img19
                LDA     _fcc_fpr0
                STA     _fcc_img18
                BRL     _pffast_L0
_pffast_L1
                PLX
                STX     _fcc_img20
                PLX
                STX     _fcc_img19
                PLX
                STX     _fcc_img18
                PLX
                STX     _fcc_img17
                PLX
                STX     _fcc_img16
                RTL
_pffast_out_FRAMESIZE   EQU     10
_pffast_out_STKGUARD    EQU     0
                FGX2_EXPORT small_doprnt
small_doprnt            ENT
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
                SBC     #small_doprnt_FRAMESIZE-32
small_doprnt_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     6+small_doprnt_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_img16
                LDA     8+small_doprnt_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_img17
                LDA     10+small_doprnt_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                STA     _fcc_img20
                LDA     12+small_doprnt_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                STA     _fcc_img21
                LDA     14+small_doprnt_FRAMESIZE,S   ; fccstk d=0 b=14 fs
                STA     _fcc_img22
                LDA     16+small_doprnt_FRAMESIZE,S   ; fccstk d=0 b=16 fs
                STA     _fcc_img23
                LDY     #12
                LDA     [_fcc_img22],Y
                AND     #256
                BEQ     _pffast_L9
                LDY     #12
                LDA     [_fcc_img22],Y
                ORA     #2
                LDY     #12
                STA     [_fcc_img22],Y
                LDY     #12
                LDA     [_fcc_img22],Y
                PHA
                LDA     #16
                ORA     #1
                EOR     #$FFFF
                STA     _fcc_tmp_b
                PLA
                AND     _fcc_tmp_b
                LDY     #12
                STA     [_fcc_img22],Y
_pffast_L9
                LDA     _fcc_img23
                STA     _fcc_fpr0+2
                LDA     _fcc_img22
                STA     _fcc_fpr0
                LDY     #12
                LDA     [_fcc_fpr0],Y
                TAX
                AND     #2
                CMP     #0
                BNE     _pffast_L10
                LDA     #$FFFF
                TAY
                BRL     small_doprnt_bandx
_pffast_L10
                LDA     #0
                STA     _fcc_img30
_pffast_L11
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img17
                STA     _fcc_fpr0+2
                LDA     _fcc_img16
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img19
                LDA     _fcc_fpr0
                STA     _fcc_img18
_pffast_L14
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     [_fcc_img16]
                AND     #$00FF
                STA     _fcc_img31
                BEQ     _pffast_L16
                LDA     _fcc_img31
                TAX
                CMP     #37
                BEQ     _pffast_L16
_pffast_L15
                LDA     _fcc_img17
                STA     _fcc_ptr+2
                LDA     _fcc_img16
                CLC
                ADC     #1
                STA     _fcc_img16
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                BRA     _pffast_L14
_pffast_L16
                LDA     _fcc_img16
                SEC
                SBC     _fcc_img18
                STA     _fcc_img25
                PEA     1
                LDA     _fcc_img25
                PHA
                LDA     _fcc_img18
                PEI     _fcc_img19
                PEI     _fcc_img18
                LDA     _fcc_img22
                PEI     _fcc_img23
                PEI     _fcc_img22
                FGX2_FARCALL _pffast_out
                TSC
                CLC
                ADC     #12
                TCS
                LDA     _fcc_img30
                CLC
                ADC     _fcc_img25
                STA     _fcc_img30
                LDA     _fcc_img31
                BNE     _pffast_L17
                LDA     _fcc_img30
                TAY
                BRL     small_doprnt_bandx
_pffast_L17
                LDA     #0
                STA     _fcc_img26
                STA     13,S   ; fccstk d=0 b=13
                STA     _fcc_img28
                STA     _fcc_img24
                LDA     #$FFFF
                STA     17,S   ; fccstk d=0 b=17
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #34
                PHA
                LDA     #0
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #34
                INC
                STA     _fcc_fpr0
                LDA     #0
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                AND     #$00FF
                TAY
                LDA     1,S
                STA     _fcc_ptr
                STZ     _fcc_ptr+2
                TYA
                SEP     #$20
                MX      %10
                STA     [_fcc_ptr]
                REP     #$20
                MX      %00
                PLA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #36
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img19
                LDA     _fcc_fpr0
                STA     _fcc_img18
                LDA     #1
                STA     _fcc_img29
small_doprnt_uL_rflag
                LDA     _fcc_img17
                STA     _fcc_ptr+2
                LDA     _fcc_img16
                INC
                STA     _fcc_img16
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     [_fcc_fpr0]
                AND     #$00FF
                STA     _fcc_img31
                BNE     *+5
                BRL     _pffast_L19
                CMP     #32
                BNE     *+5
                BRL     _pffast_L20
                CMP     #43
                BNE     *+5
                BRL     _pffast_L21
                CMP     #35
                BNE     *+5
                BRL     _pffast_L22
                CMP     #48
                BNE     *+5
                BRL     _pffast_L23
                CMP     #42
                BNE     *+5
                BRL     _pffast_L24
                CMP     #45
                BNE     *+5
                BRL     _pffast_L25
                CMP     #46
                BNE     *+5
                BRL     _pffast_L26
                CMP     #49
                BNE     *+5
                BRL     _pffast_L27
                CMP     #50
                BNE     *+5
                BRL     _pffast_L28
                CMP     #51
                BNE     *+5
                BRL     _pffast_L29
                CMP     #52
                BNE     *+5
                BRL     _pffast_L30
                CMP     #53
                BNE     *+5
                BRL     _pffast_L31
                CMP     #54
                BNE     *+5
                BRL     _pffast_L32
                CMP     #55
                BNE     *+5
                BRL     _pffast_L33
                CMP     #56
                BNE     *+5
                BRL     _pffast_L34
                CMP     #57
                BNE     *+5
                BRL     _pffast_L35
                CMP     #108
                BNE     *+5
                BRL     _pffast_L36
                CMP     #104
                BNE     *+5
                BRL     _pffast_L37
                CMP     #76
                BNE     *+5
                BRL     _pffast_L38
                CMP     #113
                BNE     *+5
                BRL     _pffast_L39
                CMP     #99
                BNE     *+5
                BRL     _pffast_L40
                CMP     #115
                BNE     *+5
                BRL     _pffast_L41
                CMP     #101
                BNE     *+5
                BRL     _pffast_L42
                CMP     #69
                BNE     *+5
                BRL     _pffast_L43
                CMP     #102
                BNE     *+5
                BRL     _pffast_L44
                CMP     #103
                BNE     *+5
                BRL     _pffast_L45
                CMP     #71
                BNE     *+5
                BRL     _pffast_L46
                CMP     #110
                BNE     *+5
                BRL     _pffast_L47
                CMP     #68
                BNE     *+5
                BRL     _pffast_L48
                CMP     #100
                BNE     *+5
                BRL     _pffast_L49
                CMP     #105
                BNE     *+5
                BRL     _pffast_L50
                CMP     #85
                BNE     *+5
                BRL     _pffast_L51
                CMP     #117
                BNE     *+5
                BRL     _pffast_L52
                CMP     #79
                BNE     *+5
                BRL     _pffast_L53
                CMP     #111
                BNE     *+5
                BRL     _pffast_L54
                CMP     #112
                BNE     *+5
                BRL     _pffast_L55
                CMP     #120
                BNE     *+5
                BRL     _pffast_L56
                CMP     #88
                BNE     *+5
                BRL     _pffast_L57
                BRL     _pffast_L58
_pffast_L19
                LDA     _fcc_img30
                TAY
                BRL     small_doprnt_bandx
_pffast_L20
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #34
                PHA
                LDA     #0
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                CMP     #0
                BNE     _pffast_L59
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #34
                PHA
                LDA     #0
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #32
                TAY
                LDA     1,S
                STA     _fcc_ptr
                STZ     _fcc_ptr+2
                TYA
                SEP     #$20
                MX      %10
                STA     [_fcc_ptr]
                REP     #$20
                MX      %00
                PLA
_pffast_L59
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                BRL     small_doprnt_uL_rflag
_pffast_L21
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #34
                PHA
                LDA     #0
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #43
                TAY
                LDA     1,S
                STA     _fcc_ptr
                STZ     _fcc_ptr+2
                TYA
                SEP     #$20
                MX      %10
                STA     [_fcc_ptr]
                REP     #$20
                MX      %00
                PLA
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                BRL     small_doprnt_uL_rflag
_pffast_L22
                LDA     _fcc_img24
                TAX
                ORA     #8
                STA     _fcc_img24
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                BRL     small_doprnt_uL_rflag
_pffast_L23
                LDA     _fcc_img24
                TAX
                ORA     #32
                STA     _fcc_img24
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                BRL     small_doprnt_uL_rflag
_pffast_L24
                LDA     _fcc_img21
                STA     _fcc_fpr0+2
                LDA     _fcc_img20
                STA     _fcc_fpr0
                LDA     #2
                INC
                AND     #65534
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img21
                LDA     _fcc_fpr0
                STA     _fcc_img20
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
                STA     _fcc_img26
                CMP     #0
                BMI     _pffast_L60
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                BRL     small_doprnt_uL_rflag
_pffast_L60
                LDA     _fcc_img26
                EOR     #$FFFF
                INC
                STA     _fcc_img26
_pffast_L25
                LDA     _fcc_img24
                TAX
                ORA     #16
                STA     _fcc_img24
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                BRL     small_doprnt_uL_rflag
_pffast_L26
                LDA     _fcc_img17
                STA     _fcc_ptr+2
                LDA     _fcc_img16
                PHA
                LDA     #1
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                TAX
                CMP     #42
                BNE     _pffast_L61
                LDA     _fcc_img17
                STA     _fcc_ptr+2
                INC     _fcc_img16
                LDA     _fcc_img21
                STA     _fcc_fpr0+2
                LDA     _fcc_img20
                STA     _fcc_fpr0
                LDA     #2
                INC
                AND     #65534
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img21
                LDA     _fcc_fpr0
                STA     _fcc_img20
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
                STA     _fcc_img25
                CMP     #0
                BPL     _pffast_L62
                LDA     #$FFFF
                BRA     _pffast_L63
_pffast_L62
                LDA     _fcc_img25
_pffast_L63
                STA     17,S   ; fccstk d=0 b=17
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                BRL     small_doprnt_uL_rflag
_pffast_L61
                LDA     #0
                STA     17,S   ; fccstk d=0 b=17
                LDA     17,S   ; fccstk d=0 b=17
                STA     _fcc_img0
_pffast_L64
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img17
                STA     _fcc_ptr+2
                LDA     _fcc_img16
                PHA
                LDA     #1
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                SEC
                SBC     #48
                LDX     #9
                STA     _fcc_tmp_b
                TXA
                CMP     _fcc_tmp_b
                BCC     _pffast_L65
                LDA     _fcc_img0
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                PHA
                LDA     _fcc_img17
                STA     _fcc_ptr+2
                LDA     _fcc_img16
                INC
                STA     _fcc_img16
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
                SEC
                SBC     #48
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     _fcc_img0
                BRA     _pffast_L64
_pffast_L65
                LDA     _fcc_img0
                STA     17,S   ; fccstk d=0 b=17
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                BRL     small_doprnt_uL_rflag
_pffast_L27
_pffast_L28
_pffast_L29
_pffast_L30
_pffast_L31
_pffast_L32
_pffast_L33
_pffast_L34
_pffast_L35
                LDA     _fcc_img31
                TAX
                SEC
                SBC     #48
                STA     _fcc_img26
_pffast_L66
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img17
                STA     _fcc_ptr+2
                LDA     _fcc_img16
                PHA
                LDA     #1
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                SEC
                SBC     #48
                LDX     #9
                STA     _fcc_tmp_b
                TXA
                CMP     _fcc_tmp_b
                BCC     _pffast_L67
                LDA     _fcc_img26
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                PHA
                LDA     _fcc_img17
                STA     _fcc_ptr+2
                LDA     _fcc_img16
                INC
                STA     _fcc_img16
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
                SEC
                SBC     #48
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     _fcc_img26
                BRA     _pffast_L66
_pffast_L67
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                BRL     small_doprnt_uL_rflag
_pffast_L36
                LDA     _fcc_img24
                AND     #1
                CMP     #0
                BEQ     _pffast_L68
                LDA     _fcc_img24
                ORA     #128
                STA     _fcc_img24
_pffast_L68
                LDA     _fcc_img24
                TAX
                ORA     #1
                STA     _fcc_img24
_pffast_L37
_pffast_L38
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                BRL     small_doprnt_uL_rflag
_pffast_L39
                LDA     _fcc_img24
                TAX
                ORA     #128
                STA     _fcc_img24
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                BRL     small_doprnt_uL_rflag
_pffast_L40
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #36
                PHA
                LDA     #0
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     _fcc_img21
                STA     _fcc_fpr0+2
                LDA     _fcc_img20
                STA     _fcc_fpr0
                LDA     #2
                INC
                AND     #65534
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img21
                LDA     _fcc_fpr0
                STA     _fcc_img20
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
                SEP     #$20
                MX      %10
                STA     [_fcc_ptr]
                REP     #$20
                MX      %00
                PLA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #34
                PHA
                LDA     #0
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #0
                TAY
                LDA     1,S
                STA     _fcc_ptr
                STZ     _fcc_ptr+2
                TYA
                SEP     #$20
                MX      %10
                STA     [_fcc_ptr]
                REP     #$20
                MX      %00
                PLA
                BRL     _pffast_L18
_pffast_L41
                LDA     _fcc_img21
                STA     _fcc_fpr0+2
                LDA     _fcc_img20
                STA     _fcc_fpr0
                LDA     #4
                INC
                AND     #65534
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img21
                LDA     _fcc_fpr0
                STA     _fcc_img20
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
                LDA     _fcc_fpr0+2
                STA     _fcc_img19
                LDA     _fcc_fpr0
                STA     _fcc_img18
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BNE     _pffast_L69
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img19
                LDA     _fcc_fpr0
                STA     _fcc_img18
_pffast_L69
                LDA     #0
                STA     _fcc_img29
_pffast_L70
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDX     _fcc_img29
                LDA     17,S   ; fccstk d=0 b=17
                STA     _fcc_tmp_b
                TXA
                CMP     _fcc_tmp_b
                BEQ     _pffast_L72
                LDA     _fcc_img19
                STA     _fcc_ptr+2
                LDA     _fcc_img18
                PHA
                LDA     _fcc_img29
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                BEQ     _pffast_L72
_pffast_L71
                LDA     _fcc_img29
                CLC
                ADC     #1
                STA     _fcc_img29
                BRA     _pffast_L70
_pffast_L72
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #34
                PHA
                LDA     #0
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #0
                TAY
                LDA     1,S
                STA     _fcc_ptr
                STZ     _fcc_ptr+2
                TYA
                SEP     #$20
                MX      %10
                STA     [_fcc_ptr]
                REP     #$20
                MX      %00
                PLA
                BRL     _pffast_L18
_pffast_L42
_pffast_L43
_pffast_L44
_pffast_L45
_pffast_L46
                LDA     #0
                STA     _fcc_img25
_pffast_L73
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img25
                TAX
                SEC
                SBC     #4
                BVC     _pffast_L76
                EOR     #$8000
_pffast_L76
                BPL     _pffast_L75
                LDA     _fcc_img21
                STA     _fcc_fpr0+2
                LDA     _fcc_img20
                STA     _fcc_fpr0
                LDA     #2
                INC
                AND     #65534
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img21
                LDA     _fcc_fpr0
                STA     _fcc_img20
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
_pffast_L74
                INC     _fcc_img25
                BRA     _pffast_L73
_pffast_L75
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #36
                PHA
                LDA     #0
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #63
                TAY
                LDA     1,S
                STA     _fcc_ptr
                STZ     _fcc_ptr+2
                TYA
                SEP     #$20
                MX      %10
                STA     [_fcc_ptr]
                REP     #$20
                MX      %00
                PLA
                BRL     _pffast_L18
_pffast_L47
                LDA     _fcc_img24
                AND     #1
                BEQ     _pffast_L77
                LDA     _fcc_img21
                STA     _fcc_fpr0+2
                LDA     _fcc_img20
                STA     _fcc_fpr0
                LDA     #4
                INC
                AND     #65534
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img21
                LDA     _fcc_fpr0
                STA     _fcc_img20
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
                LDA     _fcc_img30
                JSR     _fcc_long_from_int
                STA     [_fcc_fpr0]
                TAX
                LDA     _fcc_long_hi
                LDY     #2
                STA     [_fcc_fpr0],Y
                TXA
                BRA     _pffast_L78
_pffast_L77
                LDA     _fcc_img21
                STA     _fcc_fpr0+2
                LDA     _fcc_img20
                STA     _fcc_fpr0
                LDA     #4
                INC
                AND     #65534
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img21
                LDA     _fcc_fpr0
                STA     _fcc_img20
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
                LDA     _fcc_img30
                STA     [_fcc_fpr0]
_pffast_L78
                BRL     _pffast_L12
_pffast_L48
                LDA     _fcc_img24
                TAX
                ORA     #1
                STA     _fcc_img24
_pffast_L49
_pffast_L50
                LDA     #$FFF6
                STA     _fcc_img28
                BRL     _pffast_L18
_pffast_L51
                LDA     _fcc_img24
                TAX
                ORA     #1
                STA     _fcc_img24
_pffast_L52
                LDA     #10
                STA     _fcc_img28
                BRL     _pffast_L18
_pffast_L53
                LDA     _fcc_img24
                TAX
                ORA     #1
                STA     _fcc_img24
_pffast_L54
                LDA     #8
                STA     _fcc_img28
                BRA     _pffast_L18
_pffast_L55
                LDA     _fcc_img24
                PHA
                LDA     #8
                ORA     #128
                EOR     #$FFFF
                STA     _fcc_tmp_b
                PLA
                AND     _fcc_tmp_b
                TAX
                ORA     #1
                STA     _fcc_img24
_pffast_L56
_pffast_L57
                LDA     #16
                STA     _fcc_img28
                BRA     _pffast_L18
_pffast_L58
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #36
                PHA
                LDA     #0
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     _fcc_img31
                TAY
                LDA     1,S
                STA     _fcc_ptr
                STZ     _fcc_ptr+2
                TYA
                SEP     #$20
                MX      %10
                STA     [_fcc_ptr]
                REP     #$20
                MX      %00
                PLA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #34
                PHA
                LDA     #0
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #0
                TAY
                LDA     1,S
                STA     _fcc_ptr
                STZ     _fcc_ptr+2
                TYA
                SEP     #$20
                MX      %10
                STA     [_fcc_ptr]
                REP     #$20
                MX      %00
                PLA
                LDA     #0
                STA     _fcc_img26
_pffast_L18
                LDA     _fcc_img28
                BNE     *+5
                BRL     _pffast_L79
                LDA     _fcc_img24
                TAX
                AND     #128
                CMP     #0
                BEQ     _pffast_L80
                LDA     #3
                BRA     _pffast_L81
_pffast_L80
                LDA     _fcc_img24
                TAX
                AND     #1
                CMP     #0
                BEQ     _pffast_L82
                LDA     #1
                BRA     _pffast_L83
_pffast_L82
                LDA     #0
_pffast_L83
_pffast_L81
                STA     _fcc_img27
                LDA     #0
                STA     _fcc_img25
_pffast_L84
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img25
                STA     _fcc_tmp_b
                LDA     _fcc_img27
                SEC
                SBC     _fcc_tmp_b
                BVC     _pffast_L87
                EOR     #$8000
_pffast_L87
                BMI     _pffast_L86
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #26
                PHA
                LDA     _fcc_img25
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     _fcc_img21
                STA     _fcc_fpr0+2
                LDA     _fcc_img20
                STA     _fcc_fpr0
                LDA     #2
                INC
                AND     #65534
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img21
                LDA     _fcc_fpr0
                STA     _fcc_img20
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
_pffast_L85
                INC     _fcc_img25
                BRA     _pffast_L84
_pffast_L86
                LDA     _fcc_img31
                CMP     #112
                BNE     _pffast_L88
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #26
                PHA
                LDA     #2
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                STA     _fcc_ptr
                LDA     [_fcc_ptr]
                AND     #255
                TAY
                LDA     1,S
                STA     _fcc_ptr
                STZ     _fcc_ptr+2
                TYA
                STA     [_fcc_ptr]
                PLA
_pffast_L88
                LDA     _fcc_img28
                TAX
                STZ     _fcc_tmp_b
                TXA
                LDX     _fcc_tmp_b
                STA     _fcc_tmp_b
                TXA
                SEC
                SBC     _fcc_tmp_b
                BVC     _pffast_L90
                EOR     #$8000
_pffast_L90
                BPL     _pffast_L89
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #34
                PHA
                LDA     #0
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #0
                TAY
                LDA     1,S
                STA     _fcc_ptr
                STZ     _fcc_ptr+2
                TYA
                SEP     #$20
                MX      %10
                STA     [_fcc_ptr]
                REP     #$20
                MX      %00
                PLA
                BRL     _pffast_L91
_pffast_L89
                LDA     #10
                STA     _fcc_img28
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #26
                PHA
                LDA     _fcc_img27
                ASL
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                TAX
                AND     #32768
                CMP     #0
                BNE     *+5
                BRL     _pffast_L92
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #34
                PHA
                LDA     #0
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #45
                TAY
                LDA     1,S
                STA     _fcc_ptr
                STZ     _fcc_ptr+2
                TYA
                SEP     #$20
                MX      %10
                STA     [_fcc_ptr]
                REP     #$20
                MX      %00
                PLA
                LDA     #1
                STA     25,S   ; fccstk d=0 b=25
                STZ     _fcc_img25
                LDA     25,S   ; fccstk d=0 b=25
                STA     _fcc_img1
_pffast_L93
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDX     _fcc_img25
                LDA     _fcc_img27
                STA     _fcc_tmp_b
                TXA
                LDX     _fcc_tmp_b
                STA     _fcc_tmp_b
                TXA
                SEC
                SBC     _fcc_tmp_b
                BVC     _pffast_L96
                EOR     #$8000
_pffast_L96
                BMI     _pffast_L95
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #26
                STA     _fcc_fpr0
                LDA     _fcc_img25
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #26
                PHA
                LDA     _fcc_img25
                ASL
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                EOR     #$FFFF
                CLC
                ADC     _fcc_img1
                STA     [_fcc_fpr0]
                CMP     #0
                BEQ     _pffast_L97
                LDA     #0
                STA     _fcc_img1
_pffast_L97
_pffast_L94
                INC     _fcc_img25
                BRA     _pffast_L93
_pffast_L95
                LDA     _fcc_img1
                STA     25,S   ; fccstk d=0 b=25
_pffast_L92
_pffast_L91
_pffast_L98
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img27
                BEQ     _pffast_L99
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #26
                PHA
                LDA     _fcc_img27
                ASL
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                CMP     #0
                BNE     _pffast_L99
                DEC     _fcc_img27
                BRA     _pffast_L98
_pffast_L99
                LDA     17,S   ; fccstk d=0 b=17
                BMI     _pffast_L100
                LDA     _fcc_img24
                AND     #65503
                STA     _fcc_img24
_pffast_L100
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #36
                CLC
                ADC     #24
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img19
                LDA     _fcc_fpr0
                STA     _fcc_img18
                LDA     _fcc_img27
                BNE     _pffast_L102
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #26
                PHA
                LDA     #0
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                BNE     _pffast_L102
                LDA     17,S   ; fccstk d=0 b=17
                BNE     *+5
                BRL     _pffast_L101
_pffast_L102
                LDA     _fcc_img28
                TAX
                CMP     #16
                BNE     _pffast_L103
                LDA     _fcc_img24
                TAX
                AND     #8
                CMP     #0
                BEQ     _pffast_L103
                LDA     _fcc_img27
                BNE     _pffast_L104
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #26
                PHA
                LDA     #0
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                CMP     #0
                BEQ     _pffast_L103
_pffast_L104
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #34
                PHA
                LDA     #0
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #48
                TAY
                LDA     1,S
                STA     _fcc_ptr
                STZ     _fcc_ptr+2
                TYA
                SEP     #$20
                MX      %10
                STA     [_fcc_ptr]
                REP     #$20
                MX      %00
                PLA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #34
                PHA
                LDA     #1
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     _fcc_img31
                TAY
                LDA     1,S
                STA     _fcc_ptr
                STZ     _fcc_ptr+2
                TYA
                SEP     #$20
                MX      %10
                STA     [_fcc_ptr]
                REP     #$20
                MX      %00
                PLA
_pffast_L103
_pffast_L105
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     #0
                STA     25,S   ; fccstk d=0 b=25
                LDA     _fcc_img27
                STA     _fcc_img25
_pffast_L108
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img25
                BMI     _pffast_L110
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #26
                PHA
                LDA     _fcc_img25
                ASL
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                STA     __asm_w0
                LDA     25,S   ; fccstk d=0 b=25
                STA     __asm_w1
                LDA     _fcc_img28
                STA     __asm_w2
;__ASM
                LDA __asm_w1
                LDX #16
@sd_div
                ASL __asm_w0
                ROL
                CMP __asm_w2
                BCC @sd_bit
                SBC __asm_w2
                INC __asm_w0
@sd_bit
                DEX
                BNE @sd_div
                STA __asm_w1
;__ASM_END
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #26
                PHA
                LDA     _fcc_img25
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     __asm_w0
                TAY
                LDA     1,S
                STA     _fcc_ptr
                STZ     _fcc_ptr+2
                TYA
                STA     [_fcc_ptr]
                PLA
                LDA     __asm_w1
                STA     25,S   ; fccstk d=0 b=25
_pffast_L109
                DEC     _fcc_img25
                BRA     _pffast_L108
_pffast_L110
                LDA     _fcc_img27
                BEQ     _pffast_L111
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #26
                PHA
                LDA     _fcc_img27
                ASL
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                BNE     _pffast_L111
                DEC     _fcc_img27
_pffast_L111
                LDA     _fcc_img19
                STA     _fcc_ptr+2
                LDA     _fcc_img18
                DEC
                STA     _fcc_img18
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     25,S   ; fccstk d=0 b=25
                TAX
                CMP     #10
                BCS     _pffast_L112
                LDA     25,S   ; fccstk d=0 b=25
                TAX
                CLC
                ADC     #48
                BRA     _pffast_L113
_pffast_L112
                LDA     25,S   ; fccstk d=0 b=25
                SEC
                SBC     #10
                PHA
                LDA     _fcc_img31
                TAX
                CMP     #88
                BNE     _pffast_L114
                LDA     #65
                BRA     _pffast_L115
_pffast_L114
                LDA     #97
_pffast_L115
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
_pffast_L113
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
_pffast_L106
                LDA     _fcc_img27
                CMP     #0
                BNE     _pffast_L116
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #26
                PHA
                LDA     #0
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                CMP     #0
                BEQ     _pffast_L107
_pffast_L116
                BRL     _pffast_L105
_pffast_L107
                LDA     _fcc_img28
                TAX
                CMP     #8
                BNE     _pffast_L117
                LDA     _fcc_img24
                TAX
                AND     #8
                BEQ     _pffast_L117
                LDA     [_fcc_img18]
                AND     #$00FF
                TAX
                CMP     #48
                BEQ     _pffast_L117
                LDA     _fcc_img19
                STA     _fcc_ptr+2
                LDA     _fcc_img18
                DEC
                STA     _fcc_img18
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
_pffast_L117
_pffast_L101
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #36
                CLC
                ADC     #24
                STA     _fcc_fpr0
                LDA     _fcc_img19
                STA     _fcc_fpr1+2
                LDA     _fcc_img18
                STA     _fcc_fpr1
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                STA     _fcc_img29
                LDA     17,S   ; fccstk d=0 b=17
                SEC
                SBC     _fcc_img29
                STA     13,S   ; fccstk d=0 b=13
                BPL     _pffast_L118
                LDA     #0
                STA     13,S   ; fccstk d=0 b=13
_pffast_L118
_pffast_L79
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #34
                PHA
                LDA     #0
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                BNE     _pffast_L119
                LDA     #0
                BRA     _pffast_L120
_pffast_L119
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #34
                PHA
                LDA     #1
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                BNE     _pffast_L121
                LDA     #1
                BRA     _pffast_L122
_pffast_L121
                LDA     #2
_pffast_L122
_pffast_L120
                STA     _fcc_img25
                LDA     _fcc_img26
                PHA
                LDA     _fcc_img25
                CLC
                ADC     15,S   ; fccstk d=2 b=13
                CLC
                ADC     _fcc_img29
                STA     _fcc_tmp_b
                PLA
                SEC
                SBC     _fcc_tmp_b
                STA     _fcc_img26
                BPL     _pffast_L123
                LDA     #0
                STA     _fcc_img26
_pffast_L123
                LDX     _fcc_img30
                LDA     _fcc_img25
                CLC
                ADC     13,S   ; fccstk d=0 b=13
                CLC
                ADC     _fcc_img29
                CLC
                ADC     _fcc_img26
                STA     _fcc_tmp_b
                TXA
                CLC
                ADC     _fcc_tmp_b
                STA     _fcc_img30
                LDA     _fcc_img26
                BEQ     _pffast_L124
                LDX     _fcc_img24
                LDA     #16
                TAY
                TYA
                ORA     #32
                STA     _fcc_tmp_b
                TXA
                AND     _fcc_tmp_b
                BNE     _pffast_L124
                LDA     #0
                PHA
                LDA     _fcc_img26
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S1
                PEI     _fcc_fpr0+2
                PHA
                LDA     _fcc_img22
                PEI     _fcc_img23
                PEI     _fcc_img22
                FGX2_FARCALL _pffast_out
                TSC
                CLC
                ADC     #12
                TCS
_pffast_L124
                LDA     _fcc_img25
                BEQ     _pffast_L125
                PEA     1
                LDA     _fcc_img25
                PHA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #34
                PEI     _fcc_fpr0+2
                PHA
                LDA     _fcc_img22
                PEI     _fcc_img23
                PEI     _fcc_img22
                FGX2_FARCALL _pffast_out
                TSC
                CLC
                ADC     #12
                TCS
_pffast_L125
                LDA     _fcc_img26
                BEQ     _pffast_L126
                LDX     _fcc_img24
                LDA     #16
                TAY
                TYA
                ORA     #32
                STA     _fcc_tmp_b
                TXA
                AND     _fcc_tmp_b
                CMP     #32
                BNE     _pffast_L126
                LDA     #0
                PHA
                LDA     _fcc_img26
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S2
                PEI     _fcc_fpr0+2
                PHA
                LDA     _fcc_img22
                PEI     _fcc_img23
                PEI     _fcc_img22
                FGX2_FARCALL _pffast_out
                TSC
                CLC
                ADC     #12
                TCS
_pffast_L126
                LDA     13,S   ; fccstk d=0 b=13
                BEQ     _pffast_L127
                LDA     #0
                PHA
                LDA     15,S   ; fccstk d=2 b=13
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S2
                PEI     _fcc_fpr0+2
                PHA
                LDA     _fcc_img22
                PEI     _fcc_img23
                PEI     _fcc_img22
                FGX2_FARCALL _pffast_out
                TSC
                CLC
                ADC     #12
                TCS
_pffast_L127
                PEA     1
                LDA     _fcc_img29
                PHA
                LDA     _fcc_img18
                PEI     _fcc_img19
                PEI     _fcc_img18
                LDA     _fcc_img22
                PEI     _fcc_img23
                PEI     _fcc_img22
                FGX2_FARCALL _pffast_out
                TSC
                CLC
                ADC     #12
                TCS
                LDA     _fcc_img26
                BEQ     _pffast_L128
                LDA     _fcc_img24
                TAX
                AND     #16
                BEQ     _pffast_L128
                LDA     #0
                PHA
                LDA     _fcc_img26
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S1
                PEI     _fcc_fpr0+2
                PHA
                LDA     _fcc_img22
                PEI     _fcc_img23
                PEI     _fcc_img22
                FGX2_FARCALL _pffast_out
                TSC
                CLC
                ADC     #12
                TCS
_pffast_L128
_pffast_L12
                LDA     _fcc_img17
                STA     _fcc_ptr+2
                LDA     _fcc_img16
                CLC
                ADC     #1
                STA     _fcc_img16
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                BRL     _pffast_L11
_pffast_L13
                LDA     #0
                TAY
small_doprnt_bandx
                TSC
                CLC
                ADC     #small_doprnt_FRAMESIZE-32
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
small_doprnt_FRAMESIZE   EQU     92
small_doprnt_STKGUARD    EQU     0
                FGX2_EXPORT small
small            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #small_FRAMESIZE
small_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #2
                CLC
                ADC     #64
                STA     19,S   ; fccstk d=0 b=19
                LDA     8+small_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_fpr0+2
                LDA     6+small_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_ptr+2
                LDA     _fcc_fpr0
                STA     _fcc_tmp_b
                STA     9,S   ; fccstk d=0 b=9
                LDA     _fcc_ptr+2
                STA     11,S   ; fccstk d=0 b=11
                LDA     10+small_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                DEC
                STA     7,S   ; fccstk d=0 b=7
                STZ     _fcc_ptr+2
                TSC
                CLC
                ADC     #12+small_FRAMESIZE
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
                LDA     22+small_FRAMESIZE,S   ; fccstk d=8 b=14 fs
                STA     _fcc_fpr0+2
                LDA     20+small_FRAMESIZE,S   ; fccstk d=8 b=12 fs
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL small_doprnt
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
                ADC     #small_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
small_FRAMESIZE   EQU     22
small_STKGUARD    EQU     0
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
same_stkok
                LDA     12+same_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                CMP     10+same_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                BNE     _pffast_L130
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
                BEQ     _pffast_L129
_pffast_L130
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
_pffast_L129
                LDA     8+same_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                CMP     10+same_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                BNE     _pffast_L132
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
                BEQ     _pffast_L131
_pffast_L132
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
_pffast_L131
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
_pffast_L133
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img22
                TAX
                SEC
                SBC     #5
                BVC     _pffast_L136
                EOR     #$8000
_pffast_L136
                BMI     *+5
                BRL     _pffast_L135
                LDA     _fcc_img22
                ASL
                TAX
                LDA:    sizes,X
                STA     _fcc_img18
                LDA     #0
                STA     _fcc_img16
_pffast_L137
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                TAX
                SEC
                SBC     #25
                BVC     _pffast_L140
                EOR     #$8000
_pffast_L140
                BMI     *+5
                BRL     _pffast_L139
                LDA     #0
                STA     _fcc_img17
_pffast_L141
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img17
                TAX
                SEC
                SBC     #15
                BVC     _pffast_L144
                EOR     #$8000
_pffast_L144
                BMI     *+5
                BRL     _pffast_L143
                LDA     _fcc_img16
                SEC
                SBC     #14
                BVC     _pffast_L146
                EOR     #$8000
_pffast_L146
                BMI     _pffast_L145
                LDA     _fcc_img16
                SEC
                SBC     #18
                BVC     _pffast_L147
                EOR     #$8000
_pffast_L147
                BPL     _pffast_L145
                LDA     _fcc_img17
                ASL
                TAX
                LDA:    ival,X
                TAX
                CMP     #10
                BNE     _pffast_L145
                BRL     _pffast_L142
_pffast_L145
                LDA     _fcc_img17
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
                LDA     _fcc_img18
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
                STA     _fcc_img20
                LDA     _fcc_img17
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
                LDA     _fcc_img18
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
                LDA     _fcc_img17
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
                LDA     _fcc_img18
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
                FGX2_FARCALL small
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                STA     _fcc_img21
                PHA
                LDA     _fcc_img19
                PHA
                LDA     _fcc_img20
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
_pffast_L142
                INC     _fcc_img17
                BRL     _pffast_L141
_pffast_L143
_pffast_L138
                INC     _fcc_img16
                BRL     _pffast_L137
_pffast_L139
                LDA     #0
                STA     _fcc_img16
_pffast_L148
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                TAX
                SEC
                SBC     #11
                BVC     _pffast_L151
                EOR     #$8000
_pffast_L151
                BMI     *+5
                BRL     _pffast_L150
                LDA     #0
                STA     _fcc_img17
_pffast_L152
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img17
                TAX
                SEC
                SBC     #20
                BVC     _pffast_L155
                EOR     #$8000
_pffast_L155
                BMI     *+5
                BRL     _pffast_L154
                LDA     _fcc_img17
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
                LDA     _fcc_img18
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
                STA     _fcc_img20
                LDA     _fcc_img17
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
                LDA     _fcc_img18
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
                LDA     _fcc_img17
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
                LDA     _fcc_img18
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
                FGX2_FARCALL small
                TAY
                TSC
                CLC
                ADC     #14
                TCS
                TYA
                STA     _fcc_img21
                PHA
                LDA     _fcc_img19
                PHA
                LDA     _fcc_img20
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
_pffast_L153
                INC     _fcc_img17
                BRL     _pffast_L152
_pffast_L154
_pffast_L149
                INC     _fcc_img16
                BRL     _pffast_L148
_pffast_L150
                LDA     #0
                STA     _fcc_img16
_pffast_L156
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                TAX
                SEC
                SBC     #22
                BVC     _pffast_L159
                EOR     #$8000
_pffast_L159
                BMI     *+5
                BRL     _pffast_L158
                LDA     #0
                STA     _fcc_img17
_pffast_L160
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img17
                TAX
                SEC
                SBC     #15
                BVC     _pffast_L163
                EOR     #$8000
_pffast_L163
                BMI     *+5
                BRL     _pffast_L162
                LDA     _fcc_img16
                SEC
                SBC     #20
                BVC     _pffast_L166
                EOR     #$8000
_pffast_L166
                BMI     _pffast_L165
                LDA     _fcc_img17
                ASL
                TAX
                LDA:    ival,X
                TAX
                SEC
                SBC     #32
                BVC     _pffast_L167
                EOR     #$8000
_pffast_L167
                BPL     *+5
                BRL     _pffast_L164
_pffast_L165
                LDA     _fcc_img17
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
                LDA     _fcc_img18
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
                STA     _fcc_img20
                LDA     _fcc_img17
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
                LDA     _fcc_img18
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
                LDA     _fcc_img17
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
                LDA     _fcc_img18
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
                FGX2_FARCALL small
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                STA     _fcc_img21
                PHA
                LDA     _fcc_img19
                PHA
                LDA     _fcc_img20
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
_pffast_L164
_pffast_L161
                INC     _fcc_img17
                BRL     _pffast_L160
_pffast_L162
_pffast_L157
                INC     _fcc_img16
                BRL     _pffast_L156
_pffast_L158
                LDA     #0
                STA     _fcc_img16
_pffast_L168
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                TAX
                SEC
                SBC     #14
                BVC     _pffast_L171
                EOR     #$8000
_pffast_L171
                BMI     *+5
                BRL     _pffast_L170
                LDA     #0
                STA     _fcc_img17
_pffast_L172
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img17
                TAX
                SEC
                SBC     #20
                BVC     _pffast_L175
                EOR     #$8000
_pffast_L175
                BMI     *+5
                BRL     _pffast_L174
                LDA     _fcc_img17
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
                LDA     _fcc_img18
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
                STA     _fcc_img20
                LDA     _fcc_img17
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
                LDA     _fcc_img18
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
                LDA     _fcc_img17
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
                LDA     _fcc_img18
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
                FGX2_FARCALL small
                TAY
                TSC
                CLC
                ADC     #14
                TCS
                TYA
                STA     _fcc_img21
                PHA
                LDA     _fcc_img19
                PHA
                LDA     _fcc_img20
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
_pffast_L173
                INC     _fcc_img17
                BRL     _pffast_L172
_pffast_L174
_pffast_L169
                INC     _fcc_img16
                BRL     _pffast_L168
_pffast_L170
                LDA     #0
                STA     _fcc_img16
_pffast_L176
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                TAX
                SEC
                SBC     #12
                BVC     _pffast_L179
                EOR     #$8000
_pffast_L179
                BMI     *+5
                BRL     _pffast_L178
                LDA     #0
                STA     _fcc_img17
_pffast_L180
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img17
                TAX
                SEC
                SBC     #12
                BVC     _pffast_L183
                EOR     #$8000
_pffast_L183
                BMI     *+5
                BRL     _pffast_L182
                LDA     _fcc_img17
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
                LDA     _fcc_img18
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
                STA     _fcc_img20
                LDA     _fcc_img17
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
                LDA     _fcc_img18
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
                LDA     _fcc_img17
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
                LDA     _fcc_img18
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
                FGX2_FARCALL small
                TAY
                TSC
                CLC
                ADC     #18
                TCS
                TYA
                STA     _fcc_img21
                PHA
                LDA     _fcc_img19
                PHA
                LDA     _fcc_img20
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
_pffast_L181
                INC     _fcc_img17
                BRL     _pffast_L180
_pffast_L182
_pffast_L177
                INC     _fcc_img16
                BRL     _pffast_L176
_pffast_L178
                LDA     #0
                STA     _fcc_img16
_pffast_L184
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                TAX
                SEC
                SBC     #12
                BVC     _pffast_L187
                EOR     #$8000
_pffast_L187
                BMI     *+5
                BRL     _pffast_L186
                LDA     #0
                STA     _fcc_img17
_pffast_L188
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img17
                TAX
                SEC
                SBC     #4
                BVC     _pffast_L191
                EOR     #$8000
_pffast_L191
                BMI     *+5
                BRL     _pffast_L190
                LDA     _fcc_img17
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
                LDA     _fcc_img18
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
                STA     _fcc_img20
                LDA     _fcc_img17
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
                LDA     _fcc_img18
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
                LDA     _fcc_img17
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
                LDA     _fcc_img18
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
                FGX2_FARCALL small
                TAY
                TSC
                CLC
                ADC     #14
                TCS
                TYA
                STA     _fcc_img21
                PHA
                LDA     _fcc_img19
                PHA
                LDA     _fcc_img20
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
_pffast_L189
                INC     _fcc_img17
                BRL     _pffast_L188
_pffast_L190
_pffast_L185
                INC     _fcc_img16
                BRL     _pffast_L184
_pffast_L186
_pffast_L134
                INC     _fcc_img22
                BRL     _pffast_L133
_pffast_L135
                LDA     #1
                STA     _fcc_img18
_pffast_L192
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img18
                SEC
                SBC     #60
                BVC     _pffast_L195
                EOR     #$8000
_pffast_L195
                BMI     *+5
                BRL     _pffast_L194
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
                LDA     #_pffast_S106
                PEI     _fcc_fpr0+2
                PHA
                PEA     255
                LDA     #5
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S105
                PEI     _fcc_fpr0+2
                PHA
                LDA     _fcc_img18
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
                STA     _fcc_img20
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
                LDA     #_pffast_S106
                PEI     _fcc_fpr0+2
                PHA
                PEA     255
                LDA     #5
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S105
                PEI     _fcc_fpr0+2
                PHA
                LDA     _fcc_img18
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
                LDA     #_pffast_S106
                PEI     _fcc_fpr0+2
                PHA
                PEA     255
                LDA     #5
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S105
                PEI     _fcc_fpr0+2
                PHA
                LDA     _fcc_img18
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
                FGX2_FARCALL small
                TAY
                TSC
                CLC
                ADC     #28
                TCS
                TYA
                STA     _fcc_img21
                PHA
                LDA     _fcc_img19
                PHA
                LDA     _fcc_img20
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S107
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
                LDA     #_pffast_S110
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S109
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
                LDA     #_pffast_S108
                PEI     _fcc_fpr0+2
                PHA
                LDA     _fcc_img18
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
                STA     _fcc_img20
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
                LDA     #_pffast_S110
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S109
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
                LDA     #_pffast_S108
                PEI     _fcc_fpr0+2
                PHA
                LDA     _fcc_img18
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
                LDA     #_pffast_S110
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S109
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
                LDA     #_pffast_S108
                PEI     _fcc_fpr0+2
                PHA
                LDA     _fcc_img18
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
                FGX2_FARCALL small
                TAY
                TSC
                CLC
                ADC     #40
                TCS
                TYA
                STA     _fcc_img21
                PHA
                LDA     _fcc_img19
                PHA
                LDA     _fcc_img20
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S111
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
                LDA     #_pffast_S113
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
                LDA     #_pffast_S112
                PEI     _fcc_fpr0+2
                PHA
                LDA     _fcc_img18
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
                STA     _fcc_img20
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
                LDA     #_pffast_S113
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
                LDA     #_pffast_S112
                PEI     _fcc_fpr0+2
                PHA
                LDA     _fcc_img18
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
                LDA     #_pffast_S113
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
                LDA     #_pffast_S112
                PEI     _fcc_fpr0+2
                PHA
                LDA     _fcc_img18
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
                FGX2_FARCALL small
                TAY
                TSC
                CLC
                ADC     #26
                TCS
                TYA
                STA     _fcc_img21
                PHA
                LDA     _fcc_img19
                PHA
                LDA     _fcc_img20
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S114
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
                LDA     #_pffast_S115
                PEI     _fcc_fpr0+2
                PHA
                LDA     _fcc_img18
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
                STA     _fcc_img20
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
                LDA     #_pffast_S115
                PEI     _fcc_fpr0+2
                PHA
                LDA     _fcc_img18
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
                FGX2_FARCALL strcpy
                PLY
                PLY
                PLY
                PLY
                LDA     _fcc_img19
                PHA
                LDA     _fcc_img19
                PHA
                LDA     _fcc_img20
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S116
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
                LDA     #_pffast_S118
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
                LDA     #_pffast_S117
                PEI     _fcc_fpr0+2
                PHA
                LDA     _fcc_img18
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
                STA     _fcc_img20
                PEA     255
                LDA     #8
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S118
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
                LDA     #_pffast_S117
                PEI     _fcc_fpr0+2
                PHA
                LDA     _fcc_img18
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
                LDA     #_pffast_S118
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
                LDA     #_pffast_S117
                PEI     _fcc_fpr0+2
                PHA
                LDA     _fcc_img18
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
                FGX2_FARCALL small
                TAY
                TSC
                CLC
                ADC     #42
                TCS
                TYA
                STA     _fcc_img21
                PHA
                LDA     _fcc_img19
                PHA
                LDA     _fcc_img20
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S119
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL same
                TSC
                CLC
                ADC     #10
                TCS
                LDA     15,S   ; fccstk d=0 b=15
                CMP     #14
                BNE     _pffast_L197
                LDA     17,S   ; fccstk d=0 b=17
                CMP     #14
                BNE     _pffast_L197
                LDA     19,S   ; fccstk d=0 b=19
                CMP     #14
                BEQ     _pffast_L196
_pffast_L197
                INC     bad
_pffast_L196
_pffast_L193
                LDA     _fcc_img18
                TAX
                CLC
                ADC     #3
                STA     _fcc_img18
                BRL     _pffast_L192
_pffast_L194
                PEA     7
                LDA     #16388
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
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S120
                PEI     _fcc_fpr0+2
                PHA
                LDA     #40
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
                FGX2_FARCALL small
                TSC
                CLC
                ADC     #28
                TCS
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S121
                PEI     _fcc_fpr0+2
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
                FGX2_FARCALL strcmp
                PLY
                PLY
                PLY
                PLY
                CMP     #0
                BEQ     _pffast_L198
                INC     bad
_pffast_L198
                LDA     bad
                BEQ     _pffast_L199
                LDA     bad
                STA     _fcc_tmp_b
                LDA     #40
                SEC
                SBC     _fcc_tmp_b
                BVC     _pffast_L203
                EOR     #$8000
_pffast_L203
                BPL     _pffast_L201
                LDA     #41
                BRA     _pffast_L202
_pffast_L201
                LDA     bad
_pffast_L202
                BRA     _pffast_L200
_pffast_L199
                LDA     #42
_pffast_L200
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
                FGX2_RELOC_COUNT 68
]__lc_fltused   =       1
