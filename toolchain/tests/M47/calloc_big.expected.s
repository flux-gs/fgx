                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from calloc_big.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                PEI     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img18
                PEI     _fcc_img19
                TSC
                SEC
                SBC     #main_FRAMESIZE-8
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
                LDA     #$FA00
                PEI     _fcc_long_hi
                PHA
                FGX2_FARCALL malloc
                PLY
                PLY
                LDA     _fcc_fpr0+2
                STA     3,S   ; fccstk d=0 b=3
                LDA     _fcc_fpr0
                STA     1,S   ; fccstk d=0 b=1
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BNE     _calloc_big_L0
                LDA     #1
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-8
                TCS
                BRL     main_bandx
_calloc_big_L0
                PEA     64000
                PEA     90
                LDA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL memset
                PLY
                PLY
                PLY
                PLY
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL free
                PLY
                PLY
                PEA     1
                LDA     #64000
                PHA
                FGX2_FARCALL calloc
                PLY
                PLY
                LDA     _fcc_fpr0+2
                STA     3,S   ; fccstk d=0 b=3
                LDA     _fcc_fpr0
                STA     1,S   ; fccstk d=0 b=1
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BNE     _calloc_big_L1
                LDA     #2
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-8
                TCS
                BRL     main_bandx
_calloc_big_L1
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_ptr+2
                LDA     1,S   ; fccstk d=0 b=1
                PHA
                LDA     #0
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                BNE     _calloc_big_L3
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_ptr+2
                LDA     1,S   ; fccstk d=0 b=1
                PHA
                LDA     #32767
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                BNE     _calloc_big_L3
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_ptr+2
                LDA     1,S   ; fccstk d=0 b=1
                PHA
                STZ     _fcc_long_hi
                LDA     #$8000
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                BNE     _calloc_big_L3
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_ptr+2
                LDA     1,S   ; fccstk d=0 b=1
                PHA
                STZ     _fcc_long_hi
                LDA     #$F9FF
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                CMP     #0
                BEQ     _calloc_big_L2
_calloc_big_L3
                LDA     #3
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-8
                TCS
                BRL     main_bandx
_calloc_big_L2
                PEA     50000
                LDA     #2
                PHA
                FGX2_FARCALL calloc
                PLY
                PLY
                LDA     _fcc_fpr0+2
                STA     _fcc_img17
                LDA     _fcc_fpr0
                STA     _fcc_img16
                LDA     _fcc_img17
                AND     #$00FF
                ORA     _fcc_img16
                BNE     _calloc_big_L4
                LDA     #4
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-8
                TCS
                BRL     main_bandx
_calloc_big_L4
                LDA     #0
                STA     _fcc_img18
                TAY
                JSR     _fcc_long_from_int
                LDA     _fcc_long_hi
                STA     _fcc_img19
                TYA
_calloc_big_L5
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img19
                STA     _fcc_long_hi
                LDA     _fcc_img18
                LDX     #34464
                STX     _fcc_long_b_lo
                LDX     #1
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                LDA     _fcc_long_hi
                SBC     _fcc_long_b_hi
                BCS     _calloc_big_L7
                LDA     _fcc_img17
                STA     _fcc_ptr+2
                LDA     _fcc_img16
                PHA
                LDA     _fcc_img19
                STA     _fcc_long_hi
                LDA     _fcc_img18
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                CMP     #0
                BEQ     _calloc_big_L8
                LDA     #5
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-8
                TCS
                BRL     main_bandx
_calloc_big_L8
_calloc_big_L6
                LDA     _fcc_img19
                STA     _fcc_long_hi
                LDA     _fcc_img18
                LDX     #997
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_add
                STA     _fcc_img18
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img19
                TYA
                BRA     _calloc_big_L5
_calloc_big_L7
                LDA     _fcc_img17
                STA     _fcc_ptr+2
                LDA     _fcc_img16
                PHA
                STZ     _fcc_long_hi
                LDA     #$FFFF
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                BNE     _calloc_big_L10
                LDA     _fcc_img17
                STA     _fcc_ptr+2
                LDA     _fcc_img16
                PHA
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$0000
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                BNE     _calloc_big_L10
                LDA     _fcc_img17
                STA     _fcc_ptr+2
                LDA     _fcc_img16
                PHA
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$869F
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                BEQ     _calloc_big_L9
_calloc_big_L10
                LDA     #6
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-8
                TCS
                BRL     main_bandx
_calloc_big_L9
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_ptr+2
                LDA     1,S   ; fccstk d=0 b=1
                PHA
                STZ     _fcc_long_hi
                LDA     #$F9FF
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
                LDA     #7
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
                LDA     _fcc_img17
                STA     _fcc_ptr+2
                LDA     _fcc_img16
                PHA
                LDA     #$869F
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
                LDA     #9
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
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_ptr+2
                LDA     1,S   ; fccstk d=0 b=1
                PHA
                STZ     _fcc_long_hi
                LDA     #$F9FF
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                PHA
                LDA     _fcc_img17
                STA     _fcc_ptr+2
                LDA     _fcc_img16
                PHA
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$869F
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                TAX
                CMP     #16
                BEQ     _calloc_big_L11
                LDA     #7
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-8
                TCS
                BRA     main_bandx
_calloc_big_L11
                LDA     #42
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-8
                TCS
main_bandx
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
main_FRAMESIZE   EQU     20
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 7
