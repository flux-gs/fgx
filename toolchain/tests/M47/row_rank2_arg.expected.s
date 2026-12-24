                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from row_rank2_arg.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT _row_rank2_arg_take
_row_rank2_arg_take            ENT
                PEI     _fcc_fb
                TSC
                DO      _row_rank2_arg_take_STKGUARD
                BCC     _row_rank2_arg_take_stkovf
                CMP     _fcc_stkfloor
                BCS     _row_rank2_arg_take_stkok
_row_rank2_arg_take_stkovf       JMP     _fcc_stkoflow
                FIN
_row_rank2_arg_take_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #_row_rank2_arg_seen
                PHA
                LDA     _row_rank2_arg_nseen
                ASL
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                DO      10+_row_rank2_arg_take_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+_row_rank2_arg_take_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+_row_rank2_arg_take_FRAMESIZE,S   ; fccstk d=2 b=8 fs
                FIN
                STA     _fcc_fpr0+2
                DO      8+_row_rank2_arg_take_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+_row_rank2_arg_take_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+_row_rank2_arg_take_FRAMESIZE,S   ; fccstk d=2 b=6 fs
                FIN
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_ptr+2
                LDA     _fcc_fpr0
                TAY
                LDA     1,S
                TAX
                TYA
                STA:    $0000,X
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA:    $0002,X
                REP     #$20
                MX      %00
                PLA
                LDA     #_row_rank2_arg_seen_size
                PHA
                LDA     _row_rank2_arg_nseen
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                DO      14+_row_rank2_arg_take_FRAMESIZE/256
                TSC
                CLC
                ADC     #14+_row_rank2_arg_take_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     14+_row_rank2_arg_take_FRAMESIZE,S   ; fccstk d=2 b=12 fs
                FIN
                STA     _fcc_long_hi
                DO      12+_row_rank2_arg_take_FRAMESIZE/256
                TSC
                CLC
                ADC     #12+_row_rank2_arg_take_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     12+_row_rank2_arg_take_FRAMESIZE,S   ; fccstk d=2 b=10 fs
                FIN
                TAY
                LDA     1,S
                TAX
                TYA
                STA:    $0000,X
                PLA
                INC     _row_rank2_arg_nseen
                DO      8+_row_rank2_arg_take_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+_row_rank2_arg_take_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+_row_rank2_arg_take_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_ptr+2
                DO      6+_row_rank2_arg_take_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+_row_rank2_arg_take_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+_row_rank2_arg_take_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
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
                PEA     65
                LDA     _row_rank2_arg_nseen
                AND     #$00FF
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                TAY
                LDA     1,S
                STA     _fcc_ptr
                LDA     3,S
                STA     _fcc_ptr+2
                TYA
                SEP     #$20
                MX      %10
                STA     [_fcc_ptr]
                REP     #$20
                MX      %00
                PLA
                PLA
                TYA
                DO      8+_row_rank2_arg_take_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+_row_rank2_arg_take_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+_row_rank2_arg_take_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_ptr+2
                DO      6+_row_rank2_arg_take_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+_row_rank2_arg_take_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+_row_rank2_arg_take_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                PHA
                LDA     #1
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
                LDA     #0
                TAY
                LDA     1,S
                STA     _fcc_ptr
                LDA     3,S
                STA     _fcc_ptr+2
                TYA
                SEP     #$20
                MX      %10
                STA     [_fcc_ptr]
                REP     #$20
                MX      %00
                PLA
                PLA
                TYA
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_row_rank2_arg_take_FRAMESIZE   EQU     0
_row_rank2_arg_take_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                PEI     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img18
                TSC
                SEC
                SBC     #main_FRAMESIZE-6
                DO      main_STKGUARD
                BCC     main_stkovf
                CMP     _fcc_stkfloor
                BCS     main_stkok
main_stkovf       JMP     _fcc_stkoflow
                FIN
main_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                STZ     _fcc_long_hi
                LDA     #$0948
                PEI     _fcc_long_hi
                PHA
                FGX2_FARCALL malloc
                PLY
                PLY
                LDA     _fcc_fpr0
                STA     table
                LDA     _fcc_fpr0+2
                STA     table+2
                LDA     table+2
                AND     #$00FF
                ORA     table
                BNE     _row_rank2_arg_L0
                LDA     #1
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-6
                TCS
                BRL     main_bandx
_row_rank2_arg_L0
                LDA     table+2
                STA     _fcc_fpr0+2
                LDA     table
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img17
                LDA     _fcc_fpr0
                STA     _fcc_img16
                LDA     #0
                STA     _fcc_img18
_row_rank2_arg_L1
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img18
                TAX
                SEC
                SBC     #4
                BVC     _row_rank2_arg_L4
                EOR     #$8000
_row_rank2_arg_L4
                BPL     _row_rank2_arg_L3
                LDA     #18
                LDX     #0
                STX     _fcc_long_hi
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     table+2
                STA     _fcc_fpr0+2
                LDA     table
                STA     _fcc_fpr0
                LDA     #6
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDX     _fcc_img18
                LDA     #18
                STA     _fcc_tmp_b
                TXA
                JSR     _fcc_mul16
                CLC
                ADC     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL _row_rank2_arg_take
                PLY
                PLY
                PLY
                PLY
_row_rank2_arg_L2
                LDA     _fcc_img18
                CLC
                ADC     #1
                STA     _fcc_img18
                BRA     _row_rank2_arg_L1
_row_rank2_arg_L3
                LDA     #0
                STA     _fcc_img18
_row_rank2_arg_L5
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img18
                SEC
                SBC     #4
                BVC     _row_rank2_arg_L8
                EOR     #$8000
_row_rank2_arg_L8
                BMI     *+5
                BRL     _row_rank2_arg_L7
                LDA     _fcc_img18
                ASL
                ASL
                TAX
                SEP     #$20
                MX      %10
                LDA:    _row_rank2_arg_seen+2,X
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA:    _row_rank2_arg_seen,X
                STA     _fcc_fpr0
                LDA     _fcc_img17
                STA     _fcc_fpr1+2
                LDA     _fcc_img16
                STA     _fcc_fpr1
                LDA     #6
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_fpr1
                STA     _fcc_fpr1
                LDA     _fcc_img18
                STA     _fcc_tmp_b
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_fpr1
                STA     _fcc_fpr1
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BNE     _row_rank2_arg_L10
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BEQ     _row_rank2_arg_L9
_row_rank2_arg_L10
                LDA     #10
                CLC
                ADC     _fcc_img18
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-6
                TCS
                BRL     main_bandx
_row_rank2_arg_L9
                LDA     _fcc_img18
                ASL
                TAX
                LDA:    _row_rank2_arg_seen_size,X
                TAX
                CMP     #18
                BEQ     _row_rank2_arg_L11
                LDA     #20
                CLC
                ADC     _fcc_img18
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-6
                TCS
                BRL     main_bandx
_row_rank2_arg_L11
_row_rank2_arg_L6
                LDA     _fcc_img18
                CLC
                ADC     #1
                STA     _fcc_img18
                BRL     _row_rank2_arg_L5
_row_rank2_arg_L7
                LDA     _fcc_img17
                STA     _fcc_ptr+2
                LDA     _fcc_img16
                PHA
                LDA     #6
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                PHA
                LDA     #3
                ASL
                ASL
                ASL
                CLC
                ADC     #3
                ASL
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                PHA
                LDA     #65
                TAX
                CLC
                ADC     #4
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BEQ     _row_rank2_arg_L12
                LDA     #30
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-6
                TCS
                BRL     main_bandx
_row_rank2_arg_L12
                LDA     #18
                LDX     #0
                STX     _fcc_long_hi
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     table+2
                STA     _fcc_fpr0+2
                LDA     table
                STA     _fcc_fpr0
                LDA     #1
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDX     #2
                LDA     #18
                STA     _fcc_tmp_b
                TXA
                JSR     _fcc_mul16
                CLC
                ADC     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL _row_rank2_arg_take
                PLY
                PLY
                PLY
                PLY
                LDA     #4
                ASL
                ASL
                TAX
                SEP     #$20
                MX      %10
                LDA:    _row_rank2_arg_seen+2,X
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA:    _row_rank2_arg_seen,X
                STA     _fcc_fpr0
                LDA     _fcc_img17
                STA     _fcc_fpr1+2
                LDA     _fcc_img16
                STA     _fcc_fpr1
                LDA     #198
                CLC
                ADC     _fcc_fpr1
                STA     _fcc_fpr1
                LDA     #36
                CLC
                ADC     _fcc_fpr1
                STA     _fcc_fpr1
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BNE     _row_rank2_arg_L14
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BEQ     _row_rank2_arg_L13
_row_rank2_arg_L14
                LDA     #31
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-6
                TCS
                BRA     main_bandx
_row_rank2_arg_L13
                LDA     #42
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-6
                TCS
main_bandx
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
main_FRAMESIZE   EQU     12
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 6
