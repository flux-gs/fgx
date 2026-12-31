                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from pffast.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT small_doprnt
small_doprnt            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #small_doprnt_FRAMESIZE
small_doprnt_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                STZ     _fcc_ptr+2
                TSC
                CLC
                ADC     #6+small_doprnt_FRAMESIZE
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                STA     __asm_p0
                LDA     _fcc_fpr0+2
                STA     __asm_p0+2
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                STA     _fcc_fpr0
                STA     __asm_p1
                LDA     _fcc_fpr0+2
                STA     __asm_p1+2
;__ASM
@sd_fmt EQU $78
@sd_argp EQU $7C
@sd_fp EQU $80
@sd_t EQU $84
@sd_cnt EQU $88
@sd_size EQU $8A
@sd_width EQU $8C
@sd_prec EQU $8E
@sd_flags EQU $90
@sd_zeroes EQU $92
@sd_pre EQU $94
@sd_w EQU $96
@sd_num EQU $C0
@sd_base EQU $C8
@sd_last EQU $CA
@sd_hex EQU $CC
                LDA __asm_p1
                STA _fcc_fpr0
                STZ _fcc_fpr0+2
                LDX #30
@sd_save
                TXA
                CLC
                ADC #24
                TAY
                LDA @sd_fmt,X
                STA [_fcc_fpr0],Y
                DEX
                DEX
                BPL @sd_save
                LDA __asm_p1
                STA @sd_w
                LDA __asm_p0
                STA _fcc_fpr0
                LDY #10
@sd_args
                TYX
                LDA [_fcc_fpr0],Y
                STA @sd_fmt,X
                DEY
                DEY
                BPL @sd_args
                LDA #$FFFF
                STA @sd_cnt
                LDY #12
                LDA [@sd_fp],Y
                BIT #$0100
                BEQ @sd_rw
                AND #$FFEE
                ORA #2
                STA [@sd_fp],Y
@sd_rw
                AND #2
                BEQ @sd_j1
                STZ @sd_cnt
@sd_top
                LDA [@sd_fmt]
                AND #$00FF
                BNE @sd_j2
@sd_j1
                BRL @sd_done
@sd_j2
                CMP #$25
                BEQ @sd_spec
                JSR @sd_put
                INC @sd_cnt
                INC @sd_fmt
                BRA @sd_top
@sd_spec
                STZ @sd_flags
                STZ @sd_width
                STZ @sd_zeroes
                STZ @sd_pre
                LDA #$FFFF
                STA @sd_prec
                LDA #1
                STA @sd_size
                LDA @sd_w
                STA @sd_t
                STZ @sd_t+2
@sd_next
                INC @sd_fmt
                LDA [@sd_fmt]
                AND #$00FF
                BEQ @sd_j1
                CMP #$2D
                BNE @sd_c1
@sd_minus
                LDA #$10
@sd_flag
                TSB @sd_flags
                BRA @sd_next
@sd_c1
                CMP #$30
                BNE @sd_c2
                LDA #$20
                BRA @sd_flag
@sd_c2
                CMP #$23
                BNE @sd_c3
                LDA #8
                BRA @sd_flag
@sd_c3
                CMP #$6C
                BNE @sd_c4
                LDA @sd_flags
                AND #1
                ASL
                INC
                BRA @sd_flag
@sd_c4
                CMP #$71
                BNE @sd_c5
                LDA #2
                BRA @sd_flag
@sd_c5
                CMP #$68
                BEQ @sd_next
                CMP #$4C
                BEQ @sd_next
                CMP #$2B
                BEQ @sd_sign
                CMP #$20
                BNE @sd_c6
                LDY @sd_pre
                BNE @sd_next
@sd_sign
                STA @sd_pre
                BRA @sd_next
@sd_c6
                CMP #$2A
                BNE @sd_c7
                JSR @sd_arg
                STA @sd_width
                BPL @sd_next
                EOR #$FFFF
                INC
                STA @sd_width
                BRA @sd_minus
@sd_c7
                CMP #$2E
                BNE @sd_c8
                INC @sd_fmt
                LDA [@sd_fmt]
                AND #$00FF
                CMP #$2A
                BEQ @sd_pstar
                JSR @sd_dec
                BRA @sd_pset
@sd_pstar
                JSR @sd_arg
                BPL @sd_pset
                LDA #$FFFF
@sd_pset
                STA @sd_prec
@sd_again
                BRL @sd_next
@sd_c8
                CMP #$31
                BCS @sd_j4
                BRL @sd_other
@sd_j4
                CMP #$3A
                BCS @sd_c9
                JSR @sd_dec
                STA @sd_width
                BRA @sd_again
@sd_c9
                CMP #$44
                BEQ @sd_long
                CMP #$4F
                BEQ @sd_long
                CMP #$55
                BNE @sd_c10
@sd_long
                ORA #$20
                TAY
                LDA #1
                TSB @sd_flags
                TYA
@sd_c10
                LDX #$26
                CMP #$64
                BNE @sd_j3
                BRL @sd_d
@sd_j3
                CMP #$69
                BNE @sd_j5
                BRL @sd_d
@sd_j5
                LDY #10
                CMP #$75
                BEQ @sd_uns
                LDY #8
                CMP #$6F
                BEQ @sd_uns
                LDY #16
                CMP #$78
                BEQ @sd_uns
                CMP #$70
                BNE @sd_j6
                BRL @sd_p
@sd_j6
                CMP #$58
                BNE @sd_c11
                LDX #6
@sd_uns
                BRL @sd_unsign
@sd_c11
                CMP #$73
                BEQ @sd_s
                CMP #$63
                BEQ @sd_c
                CMP #$6E
                BEQ @sd_n
                CMP #$65
                BCC @sd_c12
                CMP #$68
                BCC @sd_float
@sd_c12
                CMP #$45
                BEQ @sd_float
                CMP #$47
                BEQ @sd_float
@sd_other
                STZ @sd_width
                BRA @sd_char
@sd_c
                JSR @sd_arg
@sd_char
                STZ @sd_pre
                BRA @sd_one
@sd_float
                LDA @sd_argp
                CLC
                ADC #8
                STA @sd_argp
                LDA #$3F
@sd_one
                STA [@sd_t]
                BRL @sd_field
@sd_n
                JSR @sd_ptr
                LDA @sd_cnt
                STA [_fcc_fpr0]
                LSR @sd_flags
                BCC @sd_n1
                LDA #0
                LDY #2
                STA [_fcc_fpr0],Y
@sd_n1
                INC @sd_fmt
                BRL @sd_top
@sd_s
                STZ @sd_pre
                JSR @sd_ptr
                ORA _fcc_fpr0
                BNE @sd_s1
                LDA #$6E28
                STA [@sd_t]
                LDY #2
                LDA #$6C75
                STA [@sd_t],Y
                LDY #4
                LDA #$296C
                STA [@sd_t],Y
                LDY #6
                LDA #0
                STA [@sd_t],Y
                BRA @sd_s2
@sd_s1
                LDA _fcc_fpr0
                STA @sd_t
                LDA _fcc_fpr0+2
                STA @sd_t+2
@sd_s2
                LDY #0
@sd_s3
                CPY @sd_prec
                BEQ @sd_s4
                LDA [@sd_t],Y
                AND #$00FF
                BEQ @sd_s4
                INY
                BRA @sd_s3
@sd_s4
                STY @sd_size
                BRL @sd_field
@sd_d
                LDY #10
                JSR @sd_get
                BPL @sd_conv
                LDA #$2D
                STA @sd_pre
                LDA @sd_last
                LSR
                TAY
                LDX #0
                SEC
@sd_neg
                LDA #0
                SBC @sd_num,X
                STA @sd_num,X
                INX
                INX
                DEY
                BPL @sd_neg
                BRA @sd_conv
@sd_p
                LDA #8
                TRB @sd_flags
                LDA #1
                TSB @sd_flags
                JSR @sd_get
                LDA #$FF00
                TRB @sd_num+2
                STZ @sd_pre
                BRA @sd_conv
@sd_unsign
                JSR @sd_get
                STZ @sd_pre
@sd_conv
                STZ @sd_size
                LDA @sd_prec
                BMI @sd_v1
                LDA #$20
                TRB @sd_flags
@sd_v1
                LDA @sd_w
                CLC
                ADC #24
                STA @sd_t
                JSR @sd_any
                BEQ @sd_v2
                LDY @sd_base
                CPY #16
                BNE @sd_dig
                LDA #8
                AND @sd_flags
                BEQ @sd_dig
                LDA [@sd_fmt]
                XBA
                AND #$FF00
                ORA #$30
                STA @sd_pre
                BRA @sd_dig
@sd_v2
                LDA @sd_prec
                BEQ @sd_field
@sd_dig
                LDX #6
                LDA #0
@sd_word
                TAY
                ORA @sd_num,X
                BEQ @sd_nil
                TYA
                LDY #16
@sd_bit
                ASL @sd_num,X
                ROL
                CMP @sd_base
                BCC @sd_low
                SBC @sd_base
                INC @sd_num,X
@sd_low
                DEY
                BNE @sd_bit
@sd_nil
                DEX
                DEX
                BPL @sd_word
                CMP #10
                BCC @sd_v3
                ADC @sd_hex
@sd_v3
                CLC
                ADC #$30
                JSR @sd_back
                JSR @sd_any
                BNE @sd_dig
                LDA @sd_base
                CMP #8
                BNE @sd_v4
                AND @sd_flags
                BEQ @sd_v4
                LDA [@sd_t]
                AND #$00FF
                CMP #$30
                BEQ @sd_v4
                LDA #$30
                JSR @sd_back
@sd_v4
                LDA @sd_prec
                SEC
                SBC @sd_size
                BMI @sd_field
                STA @sd_zeroes
@sd_field
                LDA @sd_pre
                BEQ @sd_f1
                CMP #$0100
                LDA #1
                ADC #0
@sd_f1
                CLC
                ADC @sd_size
                CLC
                ADC @sd_zeroes
                TAY
                EOR #$FFFF
                SEC
                ADC @sd_width
                BPL @sd_f2
                LDA #0
@sd_f2
                STA @sd_width
                TYA
                CLC
                ADC @sd_width
                CLC
                ADC @sd_cnt
                STA @sd_cnt
                LDA @sd_flags
                AND #$30
                BNE @sd_f3
                LDA #$20
                JSR @sd_pad
@sd_f3
                LDA @sd_pre
                JSR @sd_put0
                LDA @sd_pre+1
                JSR @sd_put0
                LDA @sd_flags
                AND #$30
                CMP #$20
                BNE @sd_f4
                LDA #$30
                JSR @sd_pad
@sd_f4
                LDY @sd_zeroes
                LDA #$30
                JSR @sd_padn
@sd_body
                DEC @sd_size
                BMI @sd_f5
                LDA [@sd_t]
                INC @sd_t
                JSR @sd_put
                BRA @sd_body
@sd_f5
                LDA @sd_flags
                AND #$10
                BEQ @sd_f6
                LDA #$20
                JSR @sd_pad
@sd_f6
                INC @sd_fmt
                BRL @sd_top
@sd_arg
                LDA [@sd_argp]
                INC @sd_argp
                INC @sd_argp
                ORA #0
                RTS
@sd_ptr
                JSR @sd_arg
                STA _fcc_fpr0
                JSR @sd_arg
                STA _fcc_fpr0+2
                RTS
@sd_dec
                STZ @sd_num
@sd_dec1
                LDA [@sd_fmt]
                AND #$00FF
                SEC
                SBC #$30
                CMP #10
                BCS @sd_dec2
                STA @sd_num+2
                LDA @sd_num
                ASL
                ASL
                ADC @sd_num
                ASL
                ADC @sd_num+2
                STA @sd_num
                INC @sd_fmt
                BRA @sd_dec1
@sd_dec2
                DEC @sd_fmt
                LDA @sd_num
                RTS
@sd_get
                STY @sd_base
                STX @sd_hex
                STZ @sd_num
                STZ @sd_num+2
                STZ @sd_num+4
                STZ @sd_num+6
                LDX #0
                LDA @sd_flags
                LSR
                BCC @sd_g1
                LDX #2
@sd_g1
                LSR
                BCC @sd_g2
                LDX #6
@sd_g2
                STX @sd_last
                LDX #0
@sd_g3
                JSR @sd_arg
                STA @sd_num,X
                CPX @sd_last
                BEQ @sd_g4
                INX
                INX
                BRA @sd_g3
@sd_g4
                ORA #0
                RTS
@sd_any
                LDA @sd_num
                ORA @sd_num+2
                ORA @sd_num+4
                ORA @sd_num+6
                RTS
@sd_back
                DEC @sd_t
                INC @sd_size
                SEP #$20
                MX %10
                STA [@sd_t]
                REP #$20
                MX %00
                RTS
@sd_pad
                LDY @sd_width
@sd_padn
                DEY
                BMI @sd_ret
                PHY
                PHA
                JSR @sd_put
                PLA
                PLY
                BRA @sd_padn
@sd_put0
                AND #$00FF
                BEQ @sd_ret
@sd_put
                AND #$00FF
                TAX
                LDA [@sd_fp]
                DEC
                STA [@sd_fp]
                BPL @sd_store
                EOR #$FFFF
                INC
                LDY #10
                SEC
                SBC [@sd_fp],Y
                BPL @sd_flush
                LDY #12
                LDA [@sd_fp],Y
                AND #$80
                BEQ @sd_flush
                CPX #10
                BEQ @sd_flush
@sd_store
                LDY #4
                LDA [@sd_fp],Y
                STA _fcc_fpr0+2
                LDY #2
                LDA [@sd_fp],Y
                STA _fcc_fpr0
                INC
                STA [@sd_fp],Y
                TXA
                SEP #$20
                MX %10
                STA [_fcc_fpr0]
                REP #$20
                MX %00
@sd_ret
                RTS
@sd_flush
                PEI @sd_fp+2
                PEI @sd_fp
                PHX
                FGX2_FARCALL _flsbuf
                PLY
                PLY
                PLY
                RTS
@sd_done
                LDA @sd_cnt
                STA __asm_w0
                LDA @sd_w
                STA _fcc_fpr0
                STZ _fcc_fpr0+2
                LDX #30
@sd_rest
                TXA
                CLC
                ADC #24
                TAY
                LDA [_fcc_fpr0],Y
                STA @sd_fmt,X
                DEX
                DEX
                BPL @sd_rest
;__ASM_END
                LDA     __asm_w0
                TAY
                TSC
                CLC
                ADC     #small_doprnt_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
small_doprnt_FRAMESIZE   EQU     56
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
                BEQ     _pffast_L0
_pffast_L1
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
                LDA     #_pffast_S0
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL printf
                TSC
                CLC
                ADC     #20
                TCS
_pffast_L0
                LDA     8+same_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                CMP     10+same_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                BNE     _pffast_L3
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
                BEQ     _pffast_L2
_pffast_L3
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
                LDA     #_pffast_S1
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL printf
                TSC
                CLC
                ADC     #20
                TCS
_pffast_L2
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
_pffast_L4
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img22
                TAX
                SEC
                SBC     #5
                BVC     _pffast_L7
                EOR     #$8000
_pffast_L7
                BMI     *+5
                BRL     _pffast_L6
                LDA     _fcc_img22
                ASL
                TAX
                LDA:    sizes,X
                STA     _fcc_img18
                LDA     #0
                STA     _fcc_img16
_pffast_L8
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                TAX
                SEC
                SBC     #25
                BVC     _pffast_L11
                EOR     #$8000
_pffast_L11
                BMI     *+5
                BRL     _pffast_L10
                LDA     #0
                STA     _fcc_img17
_pffast_L12
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img17
                TAX
                SEC
                SBC     #15
                BVC     _pffast_L15
                EOR     #$8000
_pffast_L15
                BMI     *+5
                BRL     _pffast_L14
                LDA     _fcc_img16
                SEC
                SBC     #14
                BVC     _pffast_L17
                EOR     #$8000
_pffast_L17
                BMI     _pffast_L16
                LDA     _fcc_img16
                SEC
                SBC     #18
                BVC     _pffast_L18
                EOR     #$8000
_pffast_L18
                BPL     _pffast_L16
                LDA     _fcc_img17
                ASL
                TAX
                LDA:    ival,X
                TAX
                CMP     #10
                BNE     _pffast_L16
                BRL     _pffast_L13
_pffast_L16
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
_pffast_L13
                INC     _fcc_img17
                BRL     _pffast_L12
_pffast_L14
_pffast_L9
                INC     _fcc_img16
                BRL     _pffast_L8
_pffast_L10
                LDA     #0
                STA     _fcc_img16
_pffast_L19
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                TAX
                SEC
                SBC     #11
                BVC     _pffast_L22
                EOR     #$8000
_pffast_L22
                BMI     *+5
                BRL     _pffast_L21
                LDA     #0
                STA     _fcc_img17
_pffast_L23
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img17
                TAX
                SEC
                SBC     #20
                BVC     _pffast_L26
                EOR     #$8000
_pffast_L26
                BMI     *+5
                BRL     _pffast_L25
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
_pffast_L24
                INC     _fcc_img17
                BRL     _pffast_L23
_pffast_L25
_pffast_L20
                INC     _fcc_img16
                BRL     _pffast_L19
_pffast_L21
                LDA     #0
                STA     _fcc_img16
_pffast_L27
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                TAX
                SEC
                SBC     #22
                BVC     _pffast_L30
                EOR     #$8000
_pffast_L30
                BMI     *+5
                BRL     _pffast_L29
                LDA     #0
                STA     _fcc_img17
_pffast_L31
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img17
                TAX
                SEC
                SBC     #15
                BVC     _pffast_L34
                EOR     #$8000
_pffast_L34
                BMI     *+5
                BRL     _pffast_L33
                LDA     _fcc_img16
                SEC
                SBC     #20
                BVC     _pffast_L37
                EOR     #$8000
_pffast_L37
                BMI     _pffast_L36
                LDA     _fcc_img17
                ASL
                TAX
                LDA:    ival,X
                TAX
                SEC
                SBC     #32
                BVC     _pffast_L38
                EOR     #$8000
_pffast_L38
                BPL     *+5
                BRL     _pffast_L35
_pffast_L36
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
_pffast_L35
_pffast_L32
                INC     _fcc_img17
                BRL     _pffast_L31
_pffast_L33
_pffast_L28
                INC     _fcc_img16
                BRL     _pffast_L27
_pffast_L29
                LDA     #0
                STA     _fcc_img16
_pffast_L39
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                TAX
                SEC
                SBC     #14
                BVC     _pffast_L42
                EOR     #$8000
_pffast_L42
                BMI     *+5
                BRL     _pffast_L41
                LDA     #0
                STA     _fcc_img17
_pffast_L43
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img17
                TAX
                SEC
                SBC     #20
                BVC     _pffast_L46
                EOR     #$8000
_pffast_L46
                BMI     *+5
                BRL     _pffast_L45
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
_pffast_L44
                INC     _fcc_img17
                BRL     _pffast_L43
_pffast_L45
_pffast_L40
                INC     _fcc_img16
                BRL     _pffast_L39
_pffast_L41
                LDA     #0
                STA     _fcc_img16
_pffast_L47
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                TAX
                SEC
                SBC     #12
                BVC     _pffast_L50
                EOR     #$8000
_pffast_L50
                BMI     *+5
                BRL     _pffast_L49
                LDA     #0
                STA     _fcc_img17
_pffast_L51
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img17
                TAX
                SEC
                SBC     #12
                BVC     _pffast_L54
                EOR     #$8000
_pffast_L54
                BMI     *+5
                BRL     _pffast_L53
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
_pffast_L52
                INC     _fcc_img17
                BRL     _pffast_L51
_pffast_L53
_pffast_L48
                INC     _fcc_img16
                BRL     _pffast_L47
_pffast_L49
                LDA     #0
                STA     _fcc_img16
_pffast_L55
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                TAX
                SEC
                SBC     #12
                BVC     _pffast_L58
                EOR     #$8000
_pffast_L58
                BMI     *+5
                BRL     _pffast_L57
                LDA     #0
                STA     _fcc_img17
_pffast_L59
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img17
                TAX
                SEC
                SBC     #4
                BVC     _pffast_L62
                EOR     #$8000
_pffast_L62
                BMI     *+5
                BRL     _pffast_L61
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
_pffast_L60
                INC     _fcc_img17
                BRL     _pffast_L59
_pffast_L61
_pffast_L56
                INC     _fcc_img16
                BRL     _pffast_L55
_pffast_L57
_pffast_L5
                INC     _fcc_img22
                BRL     _pffast_L4
_pffast_L6
                LDA     #1
                STA     _fcc_img18
_pffast_L63
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img18
                SEC
                SBC     #60
                BVC     _pffast_L66
                EOR     #$8000
_pffast_L66
                BMI     *+5
                BRL     _pffast_L65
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
                LDA     #_pffast_S103
                PEI     _fcc_fpr0+2
                PHA
                PEA     255
                LDA     #5
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S102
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
                LDA     #_pffast_S103
                PEI     _fcc_fpr0+2
                PHA
                PEA     255
                LDA     #5
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S102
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
                LDA     #_pffast_S103
                PEI     _fcc_fpr0+2
                PHA
                PEA     255
                LDA     #5
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S102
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
                LDA     #_pffast_S104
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
                LDA     #_pffast_S107
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S106
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S50
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S51
                PEI     _fcc_fpr0+2
                PHA
                PEA     22
                LDA     #$FFFF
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
                LDA     #_pffast_S107
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S106
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S50
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S51
                PEI     _fcc_fpr0+2
                PHA
                PEA     22
                LDA     #$FFFF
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
                LDA     #_pffast_S107
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S106
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S50
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pffast_S51
                PEI     _fcc_fpr0+2
                PHA
                PEA     22
                LDA     #$FFFF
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
                LDA     #_pffast_S108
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
                LDA     #_pffast_S110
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
                LDA     #_pffast_S109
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
                LDA     #_pffast_S110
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
                LDA     #_pffast_S109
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
                LDA     #_pffast_S110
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
                LDA     #_pffast_S109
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
                LDA     #_pffast_S111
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
                LDA     #_pffast_S113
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
                LDA     #_pffast_S115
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
                LDA     #_pffast_S114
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
                LDA     #_pffast_S115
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
                LDA     #_pffast_S114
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
                LDA     #_pffast_S115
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
                LDA     #_pffast_S114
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
                LDA     #_pffast_S116
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL same
                TSC
                CLC
                ADC     #10
                TCS
                LDA     15,S   ; fccstk d=0 b=15
                CMP     #14
                BNE     _pffast_L68
                LDA     17,S   ; fccstk d=0 b=17
                CMP     #14
                BNE     _pffast_L68
                LDA     19,S   ; fccstk d=0 b=19
                CMP     #14
                BEQ     _pffast_L67
_pffast_L68
                INC     bad
_pffast_L67
_pffast_L64
                LDA     _fcc_img18
                TAX
                CLC
                ADC     #3
                STA     _fcc_img18
                BRL     _pffast_L63
_pffast_L65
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
                LDA     #_pffast_S117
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
                LDA     #_pffast_S118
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
                BEQ     _pffast_L69
                INC     bad
_pffast_L69
                LDA     bad
                BEQ     _pffast_L70
                LDA     bad
                STA     _fcc_tmp_b
                LDA     #40
                SEC
                SBC     _fcc_tmp_b
                BVC     _pffast_L74
                EOR     #$8000
_pffast_L74
                BPL     _pffast_L72
                LDA     #41
                BRA     _pffast_L73
_pffast_L72
                LDA     bad
_pffast_L73
                BRA     _pffast_L71
_pffast_L70
                LDA     #42
_pffast_L71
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
                FGX2_RELOC_COUNT 59
]__lc_fltused   =       1
