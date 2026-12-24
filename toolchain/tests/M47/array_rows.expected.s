                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from array_rows.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT third
third            ENT
                PEI     _fcc_fb
                TSC
                DO      third_STKGUARD
                BCC     third_stkovf
                CMP     _fcc_stkfloor
                BCS     third_stkok
third_stkovf       JMP     _fcc_stkoflow
                FIN
third_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                DO      8+third_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+third_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+third_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_ptr+2
                DO      6+third_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+third_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+third_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                PHA
                LDA     #2
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
third_FRAMESIZE   EQU     0
third_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                PEI     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img18
                PEI     _fcc_img19
                PEI     _fcc_img20
                TSC
                SEC
                SBC     #main_FRAMESIZE-10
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
                STA     _fcc_img18
_array_rows_L0
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img18
                TAX
                SEC
                SBC     #3
                BVC     _array_rows_L3
                EOR     #$8000
_array_rows_L3
                BMI     *+5
                BRL     _array_rows_L2
                LDA     #0
                STA     _fcc_img19
_array_rows_L4
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img19
                TAX
                SEC
                SBC     #5
                BVC     _array_rows_L7
                EOR     #$8000
_array_rows_L7
                BPL     _array_rows_L6
                LDA     #c
                PHA
                LDA     _fcc_img18
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                PHA
                LDA     _fcc_img19
                CLC
                ADC     1,S
                STA     1,S
                PLA
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     _fcc_img18
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                CLC
                ADC     #ma+64
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_img19
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_img18
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_img19
                CLC
                ADC     #1
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                AND     #$00FF
                TAY
                LDA     1,S
                TAX
                TYA
                SEP     #$20
                MX      %10
                STA:    $0000,X
                REP     #$20
                MX      %00
                PLA
_array_rows_L5
                INC     _fcc_img19
                BRL     _array_rows_L4
_array_rows_L6
_array_rows_L1
                INC     _fcc_img18
                BRL     _array_rows_L0
_array_rows_L2
                LDA     #0
                STA     _fcc_img18
_array_rows_L8
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img18
                TAX
                SEC
                SBC     #2
                BVC     _array_rows_L11
                EOR     #$8000
_array_rows_L11
                BMI     *+5
                BRL     _array_rows_L10
                LDA     #0
                STA     _fcc_img19
_array_rows_L12
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img19
                TAX
                SEC
                SBC     #4
                BVC     _array_rows_L15
                EOR     #$8000
_array_rows_L15
                BMI     *+5
                BRL     _array_rows_L14
                LDA     #l
                PHA
                LDA     _fcc_img18
                ASL
                ASL
                ASL
                ASL
                PHA
                LDA     _fcc_img19
                ASL
                ASL
                CLC
                ADC     1,S
                STA     1,S
                PLA
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #10
                STA     _fcc_fpr0
                LDA     _fcc_img18
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_img19
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_img18
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     #mv+18
                STA     _fcc_fpr1
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     _fcc_img19
                ASL
                ASL
                CLC
                ADC     _fcc_fpr1
                STA     _fcc_fpr1
                STZ     _fcc_long_hi
                LDA     #$03E8
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img18
                JSR     _fcc_long_from_int
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img19
                JSR     _fcc_long_from_int
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     [_fcc_fpr1]
                TAX
                LDA     _fcc_long_hi
                LDY     #2
                STA     [_fcc_fpr1],Y
                TXA
                STA     [_fcc_fpr0]
                TAX
                LDA     _fcc_long_hi
                LDY     #2
                STA     [_fcc_fpr0],Y
                TXA
                TAY
                LDA     1,S
                TAX
                TYA
                STA:    $0000,X
                LDA     _fcc_long_hi
                STA:    $0002,X
                PLA
_array_rows_L13
                INC     _fcc_img19
                BRL     _array_rows_L12
_array_rows_L14
_array_rows_L9
                INC     _fcc_img18
                BRL     _array_rows_L8
_array_rows_L10
                LDA     #0
                STA     _fcc_img18
_array_rows_L16
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img18
                TAX
                SEC
                SBC     #2
                BVC     _array_rows_L19
                EOR     #$8000
_array_rows_L19
                BMI     *+5
                BRL     _array_rows_L18
                LDA     #0
                STA     _fcc_img20
_array_rows_L20
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img20
                TAX
                SEC
                SBC     #3
                BVC     _array_rows_L23
                EOR     #$8000
_array_rows_L23
                BMI     *+5
                BRL     _array_rows_L22
                LDA     #0
                STA     _fcc_img19
_array_rows_L24
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img19
                TAX
                SEC
                SBC     #4
                BVC     _array_rows_L27
                EOR     #$8000
_array_rows_L27
                BPL     _array_rows_L26
                LDA     #cube
                PHA
                LDA     _fcc_img18
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                ASL
                PHA
                LDA     _fcc_img20
                ASL
                ASL
                ASL
                CLC
                ADC     1,S
                STA     1,S
                LDA     _fcc_img19
                ASL
                CLC
                ADC     1,S
                STA     1,S
                PLA
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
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
                ASL
                PHA
                LDA     _fcc_img20
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                CLC
                ADC     _fcc_img19
                TAY
                LDA     1,S
                TAX
                TYA
                STA:    $0000,X
                PLA
_array_rows_L25
                INC     _fcc_img19
                BRL     _array_rows_L24
_array_rows_L26
_array_rows_L21
                INC     _fcc_img20
                BRL     _array_rows_L20
_array_rows_L22
_array_rows_L17
                INC     _fcc_img18
                BRL     _array_rows_L16
_array_rows_L18
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #ma+62
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0
                STA     mp
                LDA     _fcc_fpr0+2
                STA     mp+2
                LDA     #1
                ASL
                ASL
                INC
                CLC
                ADC     #c
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #c
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                CMP     #5
                BNE     _array_rows_L29
                LDA     #1
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     #l
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #l
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                CMP     #16
                BNE     _array_rows_L29
                LDA     #1
                ASL
                INC
                ASL
                ASL
                ASL
                CLC
                ADC     #cube
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #cube
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                CMP     #24
                BEQ     _array_rows_L28
_array_rows_L29
                INC     fails
_array_rows_L28
                LDA     #1
                ASL
                INC
                ASL
                ASL
                ASL
                STA     _fcc_tmp_b
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA     #cube
                CLC
                ADC     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     #1
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #cube
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                CMP     #32
                BNE     _array_rows_L31
                LDA     #1
                ASL
                INC
                ASL
                ASL
                ASL
                PHA
                LDA     #1
                ASL
                ASL
                ASL
                CLC
                ADC     1,S
                STA     1,S
                PLA
                CLC
                ADC     #cube
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #1
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #cube
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                CMP     #40
                BEQ     _array_rows_L30
_array_rows_L31
                INC     fails
_array_rows_L30
                LDA     #1
                ASL
                ASL
                INC
                CLC
                ADC     #c
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #1
                ASL
                ASL
                INC
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #c
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                CMP     #10
                BEQ     _array_rows_L32
                INC     fails
_array_rows_L32
                LDA     c
                AND     #$00FF
                CMP     #1
                BNE     _array_rows_L34
                LDA     #2
                ASL
                ASL
                INC
                INC
                CLC
                ADC     #c
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #1
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                CMP     #22
                BNE     _array_rows_L34
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #10
                STA     _fcc_fpr0
                LDA     #1
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     #3
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_long_hi
                LDA     [_fcc_fpr0]
                LDX     #1003
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _array_rows_L35
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _array_rows_L33
_array_rows_L35
_array_rows_L34
                INC     fails
_array_rows_L33
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #10
                PHA
                LDA     #0
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA     #2
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_long_hi
                LDA     [_fcc_fpr0]
                LDX     #2
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _array_rows_L37
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _array_rows_L37
                LDA     #1
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     #l
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #1
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_long_hi
                LDA     [_fcc_fpr0]
                LDX     #1001
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _array_rows_L37
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _array_rows_L37
                LDA     #1
                ASL
                INC
                ASL
                ASL
                ASL
                CLC
                ADC     #cube
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     [_fcc_fpr0]
                TAX
                CMP     #100
                BEQ     _array_rows_L36
_array_rows_L37
                INC     fails
_array_rows_L36
                LDA     #1
                ASL
                ASL
                INC
                CLC
                ADC     #c
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL third
                PLY
                PLY
                TAX
                CMP     #13
                BNE     _array_rows_L39
                LDA     #2
                ASL
                ASL
                INC
                INC
                STA     _fcc_tmp_b
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA     #c
                CLC
                ADC     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     #1
                CLC
                ADC     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL third
                PLY
                PLY
                TAX
                CMP     #24
                BEQ     _array_rows_L38
_array_rows_L39
                INC     fails
_array_rows_L38
                LDA     #70
                SEP     #$20
                MX      %10
                STA     c
                REP     #$20
                MX      %00
                LDA     #1
                ASL
                ASL
                INC
                CLC
                ADC     #c
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #1
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     #71
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #10
                STA     _fcc_fpr0
                LDA     #1
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     #0
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     #72
                JSR     _fcc_long_from_int
                STA     [_fcc_fpr0]
                TAX
                LDA     _fcc_long_hi
                LDY     #2
                STA     [_fcc_fpr0],Y
                TXA
                LDA     #0
                ASL
                ASL
                CLC
                ADC     #0
                PHA
                LDA     #0
                CLC
                ADC     1,S
                STA     1,S
                PLA
                TAX
                LDA:    c,X
                AND     #$00FF
                CMP     #70
                BNE     _array_rows_L41
                LDA     #1
                ASL
                ASL
                INC
                PHA
                LDA     #1
                CLC
                ADC     1,S
                STA     1,S
                PLA
                TAX
                LDA:    c,X
                AND     #$00FF
                CMP     #71
                BNE     _array_rows_L41
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #10
                PHA
                LDA     #1
                ASL
                ASL
                ASL
                ASL
                PHA
                LDA     #0
                ASL
                ASL
                CLC
                ADC     1,S
                STA     1,S
                PLA
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                STZ     _fcc_ptr+2
                LDA     [_fcc_ptr]
                STA     _fcc_long_b_lo
                LDA     _fcc_ptr
                INC
                INC
                STA     _fcc_ptr
                LDA     [_fcc_ptr]
                STA     _fcc_long_hi
                LDA     _fcc_long_b_lo
                LDX     #72
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _array_rows_L42
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _array_rows_L40
_array_rows_L42
_array_rows_L41
                INC     fails
_array_rows_L40
                LDA     #1
                TAX
                CMP     #1
                BNE     _array_rows_L44
                LDA     #16
                TAX
                CMP     #16
                BNE     _array_rows_L44
                LDA     #4
                TAX
                CMP     #4
                BNE     _array_rows_L44
                LDA     #8
                TAX
                CMP     #8
                BEQ     _array_rows_L43
_array_rows_L44
                LDA     fails
                CLC
                ADC     #1
                STA     fails
_array_rows_L43
                LDA     #0
                STA     _fcc_img20
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #c
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0
                STA     cp
                LDA     _fcc_fpr0+2
                STA     cp+2
_array_rows_L45
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     #3
                ASL
                ASL
                CLC
                ADC     #3
                CLC
                ADC     #c
                STA     _fcc_fpr1
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     cp
                CMP     _fcc_fpr1
                SEP     #$20
                MX      %10
                LDA     cp+2
                SBC     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BCS     _array_rows_L47
                LDA     _fcc_img20
                PHA
                LDA     cp+2
                STA     _fcc_fpr0+2
                LDA     cp
                STA     _fcc_fpr0
                LDA     #2
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     _fcc_img20
_array_rows_L46
                LDA     cp+2
                STA     _fcc_ptr+2
                LDA     cp
                CLC
                ADC     #5
                STA     cp
                TAY
                LDA     _fcc_ptr+2
                STA     cp+2
                TYA
                BRA     _array_rows_L45
_array_rows_L47
                LDX     _fcc_img20
                LDA     #3
                TAY
                TYA
                CLC
                ADC     #13
                TAY
                TYA
                CLC
                ADC     #23
                STA     _fcc_tmp_b
                TXA
                CMP     _fcc_tmp_b
                BEQ     _array_rows_L48
                INC     fails
_array_rows_L48
                LDA     #1
                ASL
                ASL
                INC
                CLC
                ADC     #c
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0
                STA     cp
                LDA     _fcc_fpr0+2
                STA     cp+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #l
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0+2
                STA     _fcc_img17
                LDA     _fcc_fpr0
                STA     _fcc_img16
                LDA     cp+2
                STA     _fcc_fpr0+2
                LDA     cp
                STA     _fcc_fpr0
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #c
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                LDX     #5
                STX     _fcc_tmp_b
                JSR     _fcc_divs16
                CMP     #1
                BEQ     *+5
                BRL     _array_rows_L50
                LDA     _fcc_img17
                STA     _fcc_ptr+2
                LDA     _fcc_img16
                PHA
                LDA     #3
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
                LDX     #3
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _array_rows_L50
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _array_rows_L50
                LDA     cp+2
                STA     _fcc_fpr0+2
                LDA     cp
                STA     _fcc_fpr0
                CLC
                ADC     #5
                STA     cp
                LDA     #1
                ASL
                ASL
                INC
                STA     _fcc_tmp_b
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr1+2
                STZ     _fcc_fpr1+3
                REP     #$20
                MX      %00
                LDA     #c
                CLC
                ADC     _fcc_tmp_b
                STA     _fcc_fpr1
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BNE     _array_rows_L50
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BNE     _array_rows_L50
                LDA     cp+2
                STA     _fcc_fpr0+2
                LDA     cp
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                CMP     #21
                BEQ     _array_rows_L49
_array_rows_L50
                INC     fails
_array_rows_L49
                LDA     mp
                INC
                INC
                STA     _fcc_fpr0
                LDA     #1
                ASL
                ASL
                INC
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     mp+2
                STA     _fcc_fpr1+2
                LDA     mp
                INC
                INC
                STA     _fcc_fpr1
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                CMP     #5
                BNE     _array_rows_L52
                LDA     #1
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     #mv+18
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #mv+18
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                CMP     #16
                BEQ     _array_rows_L51
_array_rows_L52
                INC     fails
_array_rows_L51
                LDA     mp+2
                STA     _fcc_fpr0+2
                LDA     mp
                INC
                INC
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                CMP     #1
                BNE     _array_rows_L54
                LDA     mp+2
                STA     _fcc_fpr0+2
                LDA     mp
                INC
                INC
                STA     _fcc_fpr0
                LDA     #1
                ASL
                ASL
                INC
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     #2
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                CMP     #13
                BNE     _array_rows_L54
                LDA     #1
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     #mv+18
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #2
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_long_hi
                LDA     [_fcc_fpr0]
                LDX     #1002
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _array_rows_L55
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _array_rows_L53
_array_rows_L55
_array_rows_L54
                LDA     fails
                CLC
                ADC     #1
                STA     fails
_array_rows_L53
                LDA     #62
                CLC
                ADC     #ma
                STA     _fcc_fpr1
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     _fcc_fpr1
                INC
                INC
                STA     _fcc_fpr1
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #ma+74
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                CMP     #10
                BNE     _array_rows_L57
                LDA     #62
                CLC
                ADC     #ma
                STA     _fcc_fpr1
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     _fcc_fpr1
                CLC
                ADC     #18
                STA     _fcc_fpr1
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #ma+96
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                CMP     #16
                BEQ     _array_rows_L56
_array_rows_L57
                INC     fails
_array_rows_L56
                LDA     mp+2
                STA     _fcc_fpr0+2
                LDA     mp
                INC
                INC
                CLC
                ADC     #5
                STA     _fcc_fpr0
                LDA     #1
                ASL
                ASL
                INC
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     mp+2
                STA     _fcc_fpr1+2
                LDA     mp
                INC
                INC
                STA     _fcc_fpr1
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                CMP     #10
                BNE     _array_rows_L59
                LDA     #62
                CLC
                ADC     #ma
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0
                CLC
                ADC     #50
                STA     _fcc_fpr0
                LDA     #1
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     #62
                CLC
                ADC     #ma
                STA     _fcc_fpr1
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     _fcc_fpr1
                CLC
                ADC     #50
                STA     _fcc_fpr1
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                CMP     #4
                BEQ     _array_rows_L58
_array_rows_L59
                INC     fails
_array_rows_L58
                LDA     #5
                TAX
                CMP     #5
                BNE     _array_rows_L61
                LDA     #16
                TAX
                CMP     #16
                BEQ     _array_rows_L60
_array_rows_L61
                INC     fails
_array_rows_L60
                LDA     fails
                BEQ     _array_rows_L62
                LDA     fails
                BRA     _array_rows_L63
_array_rows_L62
                LDA     #42
_array_rows_L63
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-10
                TCS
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
main_FRAMESIZE   EQU     52
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 5
