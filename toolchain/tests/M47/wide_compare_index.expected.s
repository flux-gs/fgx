                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from wide_compare_index.c
;---------------------------------------

                MX      %00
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
                LDA     #$FFFF
                STA     1,S   ; fccstk d=0 b=1
                LDA     #30
                STA     3,S   ; fccstk d=0 b=3
                LDA     p+6
                STA     _fcc_q3
                LDA     p+4
                STA     _fcc_q2
                LDA     p+2
                STA     _fcc_long_hi
                LDA     p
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
                FGX2_FARCALL _fcc_ll_cmps
                BMI     _wide_compare_index_L1
                LDA     #0
                BRA     _wide_compare_index_L2
_wide_compare_index_L1
                LDA     #1
_wide_compare_index_L2
                TAX
                LDA:    ca,X
                AND     #$00FF
                TAX
                CMP     #11
                BEQ     _wide_compare_index_L0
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
_wide_compare_index_L0
                LDA     p+6
                STA     _fcc_q3
                LDA     p+4
                STA     _fcc_q2
                LDA     p+2
                STA     _fcc_long_hi
                LDA     p
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     q+6
                STA     _fcc_q3
                LDA     q+4
                STA     _fcc_q2
                LDA     q+2
                STA     _fcc_long_hi
                LDA     q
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
                BMI     _wide_compare_index_L4
                LDA     #0
                BRA     _wide_compare_index_L5
_wide_compare_index_L4
                LDA     #1
_wide_compare_index_L5
                TAX
                LDA:    ca,X
                AND     #$00FF
                TAX
                CMP     #22
                BEQ     _wide_compare_index_L3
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
_wide_compare_index_L3
                LDA     p+6
                STA     _fcc_q3
                LDA     p+4
                STA     _fcc_q2
                LDA     p+2
                STA     _fcc_long_hi
                LDA     p
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     q+6
                STA     _fcc_q3
                LDA     q+4
                STA     _fcc_q2
                LDA     q+2
                STA     _fcc_long_hi
                LDA     q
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
                BPL     _wide_compare_index_L7
                LDA     #0
                BRA     _wide_compare_index_L8
_wide_compare_index_L7
                LDA     #1
_wide_compare_index_L8
                TAX
                LDA:    ca,X
                AND     #$00FF
                TAX
                CMP     #11
                BEQ     _wide_compare_index_L6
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
_wide_compare_index_L6
                LDA     p+6
                STA     _fcc_q3
                LDA     p+4
                STA     _fcc_q2
                LDA     p+2
                STA     _fcc_long_hi
                LDA     p
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     q+6
                STA     _fcc_q3
                LDA     q+4
                STA     _fcc_q2
                LDA     q+2
                STA     _fcc_long_hi
                LDA     q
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
                BEQ     _wide_compare_index_L11
                LDA     #0
                BRA     _wide_compare_index_L12
_wide_compare_index_L11
                LDA     #1
_wide_compare_index_L12
                TAX
                LDA:    ca,X
                AND     #$00FF
                TAX
                CMP     #11
                BEQ     *+5
                BRL     _wide_compare_index_L10
                LDA     q+6
                STA     _fcc_q3
                LDA     q+4
                STA     _fcc_q2
                LDA     q+2
                STA     _fcc_long_hi
                LDA     q
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     p+6
                STA     _fcc_q3
                LDA     p+4
                STA     _fcc_q2
                LDA     p+2
                STA     _fcc_long_hi
                LDA     p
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
                BEQ     _wide_compare_index_L13
                LDA     #0
                BRA     _wide_compare_index_L14
_wide_compare_index_L13
                LDA     #1
_wide_compare_index_L14
                TAX
                LDA:    ca,X
                AND     #$00FF
                TAX
                CMP     #22
                BEQ     _wide_compare_index_L9
_wide_compare_index_L10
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
_wide_compare_index_L9
                LDA     q+6
                STA     _fcc_q3
                LDA     q+4
                STA     _fcc_q2
                LDA     q+2
                STA     _fcc_long_hi
                LDA     q
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     p+6
                STA     _fcc_q3
                LDA     p+4
                STA     _fcc_q2
                LDA     p+2
                STA     _fcc_long_hi
                LDA     p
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
                BNE     _wide_compare_index_L17
                LDA     #0
                BRA     _wide_compare_index_L18
_wide_compare_index_L17
                LDA     #1
_wide_compare_index_L18
                TAX
                LDA:    ca,X
                AND     #$00FF
                TAX
                CMP     #11
                BEQ     *+5
                BRL     _wide_compare_index_L16
                LDA     p+6
                STA     _fcc_q3
                LDA     p+4
                STA     _fcc_q2
                LDA     p+2
                STA     _fcc_long_hi
                LDA     p
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     p+6
                STA     _fcc_q3
                LDA     p+4
                STA     _fcc_q2
                LDA     p+2
                STA     _fcc_long_hi
                LDA     p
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
                BNE     _wide_compare_index_L19
                LDA     #0
                BRA     _wide_compare_index_L20
_wide_compare_index_L19
                LDA     #1
_wide_compare_index_L20
                TAX
                LDA:    ca,X
                AND     #$00FF
                TAX
                CMP     #22
                BEQ     _wide_compare_index_L15
_wide_compare_index_L16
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
_wide_compare_index_L15
                LDA     p+6
                STA     _fcc_q3
                LDA     p+4
                STA     _fcc_q2
                LDA     p+2
                STA     _fcc_long_hi
                LDA     p
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     q+6
                STA     _fcc_q3
                LDA     q+4
                STA     _fcc_q2
                LDA     q+2
                STA     _fcc_long_hi
                LDA     q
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
                BEQ     _wide_compare_index_L23
                LDA     #0
                BRA     _wide_compare_index_L24
_wide_compare_index_L23
                LDA     #1
_wide_compare_index_L24
                ASL
                TAX
                LDA:    ia,X
                TAX
                CMP     #100
                BEQ     *+5
                BRL     _wide_compare_index_L22
                LDA     p+6
                STA     _fcc_q3
                LDA     p+4
                STA     _fcc_q2
                LDA     p+2
                STA     _fcc_long_hi
                LDA     p
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     q+6
                STA     _fcc_q3
                LDA     q+4
                STA     _fcc_q2
                LDA     q+2
                STA     _fcc_long_hi
                LDA     q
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
                BNE     _wide_compare_index_L25
                LDA     #0
                BRA     _wide_compare_index_L26
_wide_compare_index_L25
                LDA     #1
_wide_compare_index_L26
                ASL
                TAX
                LDA:    ia,X
                TAX
                CMP     #200
                BEQ     _wide_compare_index_L21
_wide_compare_index_L22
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
_wide_compare_index_L21
                LDA     3,S   ; fccstk d=0 b=3
                PHA
                LDA     p+6
                STA     _fcc_q3
                LDA     p+4
                STA     _fcc_q2
                LDA     p+2
                STA     _fcc_long_hi
                LDA     p
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     11,S   ; fccstk d=10 b=1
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
                FGX2_FARCALL _fcc_ll_cmps
                BMI     _wide_compare_index_L28
                LDA     #0
                BRA     _wide_compare_index_L29
_wide_compare_index_L28
                LDA     #1
_wide_compare_index_L29
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                TAX
                CMP     #30
                BEQ     _wide_compare_index_L27
                LDA     #7
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_wide_compare_index_L27
                LDA     3,S   ; fccstk d=0 b=3
                PHA
                LDA     p+6
                STA     _fcc_q3
                LDA     p+4
                STA     _fcc_q2
                LDA     p+2
                STA     _fcc_long_hi
                LDA     p
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     q+6
                STA     _fcc_q3
                LDA     q+4
                STA     _fcc_q2
                LDA     q+2
                STA     _fcc_long_hi
                LDA     q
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
                BMI     _wide_compare_index_L31
                LDA     #0
                BRA     _wide_compare_index_L32
_wide_compare_index_L31
                LDA     #1
_wide_compare_index_L32
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                TAX
                CMP     #31
                BEQ     _wide_compare_index_L30
                LDA     #8
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_wide_compare_index_L30
                LDA     p+6
                STA     _fcc_q3
                LDA     p+4
                STA     _fcc_q2
                LDA     p+2
                STA     _fcc_long_hi
                LDA     p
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
                FGX2_FARCALL _fcc_ll_cmps
                PHP
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #sa
                STA     _fcc_fpr0
                PLA
                PLP
                BMI     _wide_compare_index_L33
                LDA     #0
                BRA     _wide_compare_index_L34
_wide_compare_index_L33
                LDA     #1
_wide_compare_index_L34
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     #3
                LDY     #2
                STA     [_fcc_fpr0],Y
                LDA     p+6
                STA     _fcc_q3
                LDA     p+4
                STA     _fcc_q2
                LDA     p+2
                STA     _fcc_long_hi
                LDA     p
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     q+6
                STA     _fcc_q3
                LDA     q+4
                STA     _fcc_q2
                LDA     q+2
                STA     _fcc_long_hi
                LDA     q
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
                PHP
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #sa
                STA     _fcc_fpr0
                PLA
                PLP
                BMI     _wide_compare_index_L35
                LDA     #0
                BRA     _wide_compare_index_L36
_wide_compare_index_L35
                LDA     #1
_wide_compare_index_L36
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     #4
                LDY     #2
                STA     [_fcc_fpr0],Y
                LDA     #0
                ASL
                CLC
                ADC     #0
                ASL
                CLC
                ADC     #sa
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDY     #2
                LDA     [_fcc_fpr0],Y
                TAX
                CMP     #3
                BNE     _wide_compare_index_L38
                LDA     #1
                ASL
                INC
                ASL
                CLC
                ADC     #sa
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDY     #2
                LDA     [_fcc_fpr0],Y
                TAX
                CMP     #4
                BEQ     _wide_compare_index_L37
_wide_compare_index_L38
                LDA     #9
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_wide_compare_index_L37
                LDA     x+6
                STA     _fcc_q3
                LDA     x+4
                STA     _fcc_q2
                LDA     x+2
                STA     _fcc_long_hi
                LDA     x
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     y+6
                STA     _fcc_q3
                LDA     y+4
                STA     _fcc_q2
                LDA     y+2
                STA     _fcc_long_hi
                LDA     y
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
                FGX2_FARCALL _fcc_dcmp
                CMP     #1
                BEQ     _wide_compare_index_L41
                LDA     #0
                BRA     _wide_compare_index_L42
_wide_compare_index_L41
                LDA     #1
_wide_compare_index_L42
                TAX
                LDA:    ca,X
                AND     #$00FF
                TAX
                CMP     #11
                BEQ     *+5
                BRL     _wide_compare_index_L40
                LDA     x+6
                STA     _fcc_q3
                LDA     x+4
                STA     _fcc_q2
                LDA     x+2
                STA     _fcc_long_hi
                LDA     x
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     y+6
                STA     _fcc_q3
                LDA     y+4
                STA     _fcc_q2
                LDA     y+2
                STA     _fcc_long_hi
                LDA     y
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
                FGX2_FARCALL _fcc_dcmp
                BMI     _wide_compare_index_L43
                LDA     #0
                BRA     _wide_compare_index_L44
_wide_compare_index_L43
                LDA     #1
_wide_compare_index_L44
                TAX
                LDA:    ca,X
                AND     #$00FF
                TAX
                CMP     #22
                BEQ     _wide_compare_index_L39
_wide_compare_index_L40
                LDA     #10
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_wide_compare_index_L39
                LDA     x+6
                STA     _fcc_q3
                LDA     x+4
                STA     _fcc_q2
                LDA     x+2
                STA     _fcc_long_hi
                LDA     x
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     y+6
                STA     _fcc_q3
                LDA     y+4
                STA     _fcc_q2
                LDA     y+2
                STA     _fcc_long_hi
                LDA     y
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
                FGX2_FARCALL _fcc_dcmp
                CMP     #2
                BCC     _wide_compare_index_L47
                LDA     #0
                BRA     _wide_compare_index_L48
_wide_compare_index_L47
                LDA     #1
_wide_compare_index_L48
                ASL
                TAX
                LDA:    ia,X
                TAX
                CMP     #100
                BEQ     *+5
                BRL     _wide_compare_index_L46
                LDA     x+6
                STA     _fcc_q3
                LDA     x+4
                STA     _fcc_q2
                LDA     x+2
                STA     _fcc_long_hi
                LDA     x
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     y+6
                STA     _fcc_q3
                LDA     y+4
                STA     _fcc_q2
                LDA     y+2
                STA     _fcc_long_hi
                LDA     y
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
                FGX2_FARCALL _fcc_dcmp
                INC
                CMP     #2
                BCC     _wide_compare_index_L49
                LDA     #0
                BRA     _wide_compare_index_L50
_wide_compare_index_L49
                LDA     #1
_wide_compare_index_L50
                ASL
                TAX
                LDA:    ia,X
                TAX
                CMP     #200
                BEQ     _wide_compare_index_L45
_wide_compare_index_L46
                LDA     #11
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_wide_compare_index_L45
                LDA     3,S   ; fccstk d=0 b=3
                PHA
                LDA     x+6
                STA     _fcc_q3
                LDA     x+4
                STA     _fcc_q2
                LDA     x+2
                STA     _fcc_long_hi
                LDA     x
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     y+6
                STA     _fcc_q3
                LDA     y+4
                STA     _fcc_q2
                LDA     y+2
                STA     _fcc_long_hi
                LDA     y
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
                FGX2_FARCALL _fcc_dcmp
                BEQ     _wide_compare_index_L53
                LDA     #0
                BRA     _wide_compare_index_L54
_wide_compare_index_L53
                LDA     #1
_wide_compare_index_L54
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                TAX
                CMP     #30
                BEQ     *+5
                BRL     _wide_compare_index_L52
                LDA     3,S   ; fccstk d=0 b=3
                PHA
                LDA     x+6
                STA     _fcc_q3
                LDA     x+4
                STA     _fcc_q2
                LDA     x+2
                STA     _fcc_long_hi
                LDA     x
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     y+6
                STA     _fcc_q3
                LDA     y+4
                STA     _fcc_q2
                LDA     y+2
                STA     _fcc_long_hi
                LDA     y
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
                FGX2_FARCALL _fcc_dcmp
                BNE     _wide_compare_index_L55
                LDA     #0
                BRA     _wide_compare_index_L56
_wide_compare_index_L55
                LDA     #1
_wide_compare_index_L56
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                TAX
                CMP     #31
                BEQ     _wide_compare_index_L51
_wide_compare_index_L52
                LDA     #12
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_wide_compare_index_L51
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
main_FRAMESIZE   EQU     4
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 21
