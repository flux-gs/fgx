                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from local_array_index_deref.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT get
get            ENT
                PEI     _fcc_fb
                TSC
                DO      get_STKGUARD
                BCC     get_stkovf
                CMP     _fcc_stkfloor
                BCS     get_stkok
get_stkovf       JMP     _fcc_stkoflow
                FIN
get_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                DO      8+get_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+get_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+get_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_ptr+2
                DO      6+get_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+get_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+get_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                PHA
                DO      12+get_FRAMESIZE/256
                TSC
                CLC
                ADC     #12+get_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     12+get_FRAMESIZE,S   ; fccstk d=2 b=10 fs
                FIN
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
get_FRAMESIZE   EQU     0
get_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                PEI     _fcc_img16
                TSC
                SEC
                SBC     #main_FRAMESIZE-2
                DO      main_STKGUARD
                BCC     main_stkovf
                CMP     _fcc_stkfloor
                BCS     main_stkok
main_stkovf       JMP     _fcc_stkoflow
                FIN
main_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #dat
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0+2
                STA     11,S   ; fccstk d=0 b=11
                LDA     _fcc_fpr0
                STA     9,S   ; fccstk d=0 b=9
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #gi
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0+2
                STA     15,S   ; fccstk d=0 b=15
                LDA     _fcc_fpr0
                STA     13,S   ; fccstk d=0 b=13
                LDA     #0
                STA     _fcc_img16
_local_array_index_deref_L0
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                TAX
                SEC
                SBC     #8
                BVC     _local_array_index_deref_L3
                EOR     #$8000
_local_array_index_deref_L3
                BMI     *+5
                BRL     _local_array_index_deref_L2
                LDA     #dat
                PHA
                LDA     _fcc_img16
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #7
                SEC
                SBC     _fcc_img16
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
                LDA     #gi
                PHA
                LDA     _fcc_img16
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     _fcc_img16
                TAY
                LDA     1,S
                TAX
                TYA
                STA:    $0000,X
                PLA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #32
                PHA
                LDA     _fcc_img16
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #70
                CLC
                ADC     _fcc_img16
                TAY
                LDA     1,S
                STA     _fcc_ptr
                STZ     _fcc_ptr+2
                TYA
                STA     [_fcc_ptr]
                PLA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #48
                PHA
                LDA     _fcc_img16
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #80
                CLC
                ADC     _fcc_img16
                TAY
                LDA     1,S
                STA     _fcc_ptr
                STZ     _fcc_ptr+2
                TYA
                STA     [_fcc_ptr]
                PLA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PHA
                LDA     _fcc_img16
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #90
                CLC
                ADC     _fcc_img16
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
                ADC     #64
                PHA
                LDA     _fcc_img16
                ASL
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$86A0
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img16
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
                TAY
                LDA     1,S
                STA     _fcc_ptr
                STZ     _fcc_ptr+2
                TYA
                STA     [_fcc_ptr]
                LDA     _fcc_ptr
                INC
                INC
                STA     _fcc_ptr
                LDA     _fcc_long_hi
                STA     [_fcc_ptr]
                PLA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #96
                PHA
                LDA     #1
                ASL
                ASL
                ASL
                ASL
                PHA
                LDA     _fcc_img16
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
                LDA     #200
                CLC
                ADC     _fcc_img16
                TAY
                LDA     1,S
                STA     _fcc_ptr
                STZ     _fcc_ptr+2
                TYA
                STA     [_fcc_ptr]
                PLA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #96
                PHA
                LDA     #2
                ASL
                ASL
                ASL
                ASL
                PHA
                LDA     _fcc_img16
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
                LDA     #300
                CLC
                ADC     _fcc_img16
                TAY
                LDA     1,S
                STA     _fcc_ptr
                STZ     _fcc_ptr+2
                TYA
                STA     [_fcc_ptr]
                PLA
_local_array_index_deref_L1
                INC     _fcc_img16
                BRL     _local_array_index_deref_L0
_local_array_index_deref_L2
                LDA     #0
                STA     _fcc_img16
_local_array_index_deref_L4
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                TAX
                SEC
                SBC     #4
                BVC     _local_array_index_deref_L7
                EOR     #$8000
_local_array_index_deref_L7
                BMI     *+5
                BRL     _local_array_index_deref_L6
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #160
                STA     _fcc_fpr0
                LDA     _fcc_img16
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     #10
                CLC
                ADC     _fcc_img16
                STA     [_fcc_fpr0]
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #160
                STA     _fcc_fpr0
                LDA     _fcc_img16
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     #20
                CLC
                ADC     _fcc_img16
                SEP     #$20
                MX      %10
                LDY     #2
                STA     [_fcc_fpr0],Y
                REP     #$20
                MX      %00
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #160
                STA     _fcc_fpr0
                LDA     _fcc_img16
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$1170
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img16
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
                LDY     #4
                STA     [_fcc_fpr0],Y
                TAX
                LDA     _fcc_long_hi
                LDY     #6
                STA     [_fcc_fpr0],Y
                TXA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #192
                PHA
                LDA     _fcc_img16
                ASL
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     _fcc_img16
                CLC
                ADC     #dat
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0+2
                STA     _fcc_ptr+2
                LDA     _fcc_fpr0
                TAY
                LDA     _fcc_ptr+2
                STA     _fcc_tmp_b
                TYA
                TAY
                LDA     1,S
                STA     _fcc_ptr
                STZ     _fcc_ptr+2
                TYA
                STA     [_fcc_ptr]
                LDA     _fcc_tmp_b
                LDY     #2
                STA     [_fcc_ptr],Y
                PLA
_local_array_index_deref_L5
                INC     _fcc_img16
                BRL     _local_array_index_deref_L4
_local_array_index_deref_L6
                LDA     #64
                JSR     _fcc_long_from_int
                PEI     _fcc_long_hi
                PHA
                FGX2_FARCALL malloc
                PLY
                PLY
                LDA     _fcc_fpr0
                STA     far_p
                LDA     _fcc_fpr0+2
                STA     far_p+2
                LDA     #64
                JSR     _fcc_long_from_int
                PEI     _fcc_long_hi
                PHA
                FGX2_FARCALL malloc
                PLY
                PLY
                LDA     _fcc_fpr0
                STA     far_l
                LDA     _fcc_fpr0+2
                STA     far_l+2
                LDA     #8
                JSR     _fcc_long_from_int
                PEI     _fcc_long_hi
                PHA
                FGX2_FARCALL malloc
                PLY
                PLY
                LDA     _fcc_fpr0
                STA     far_c
                LDA     _fcc_fpr0+2
                STA     far_c+2
                LDA     #0
                STA     _fcc_img16
_local_array_index_deref_L8
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                TAX
                SEC
                SBC     #8
                BVC     _local_array_index_deref_L11
                EOR     #$8000
_local_array_index_deref_L11
                BMI     *+5
                BRL     _local_array_index_deref_L10
                LDA     far_p+2
                STA     _fcc_ptr+2
                LDA     far_p
                PHA
                LDA     _fcc_img16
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
                LDA     #400
                CLC
                ADC     _fcc_img16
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
                LDA     far_l+2
                STA     _fcc_ptr+2
                LDA     far_l
                PHA
                LDA     _fcc_img16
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
                LDA     #$0007
                STA     _fcc_long_hi
                LDA     #$A120
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img16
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
                LDA     far_c+2
                STA     _fcc_ptr+2
                LDA     far_c
                PHA
                LDA     _fcc_img16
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
                LDA     #60
                CLC
                ADC     _fcc_img16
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
_local_array_index_deref_L9
                INC     _fcc_img16
                BRL     _local_array_index_deref_L8
_local_array_index_deref_L10
                LDA     #5
                STA     _fcc_img16
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #32
                PHA
                LDA     13,S   ; fccstk d=2 b=11
                STA     _fcc_ptr+2
                LDA     11,S   ; fccstk d=2 b=9
                PHA
                LDA     _fcc_img16
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                ASL
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                STZ     _fcc_ptr+2
                LDA     [_fcc_ptr]
                TAX
                CMP     #72
                BNE     _local_array_index_deref_L13
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #32
                PHA
                LDA     13,S   ; fccstk d=2 b=11
                STA     _fcc_ptr+2
                LDA     11,S   ; fccstk d=2 b=9
                PHA
                LDA     _fcc_img16
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                AND     #7
                ASL
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                STZ     _fcc_ptr+2
                LDA     [_fcc_ptr]
                TAX
                CMP     #72
                BEQ     _local_array_index_deref_L12
_local_array_index_deref_L13
                LDA     #1
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-2
                TCS
                BRL     main_bandx
_local_array_index_deref_L12
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #48
                PHA
                LDA     13,S   ; fccstk d=2 b=11
                STA     _fcc_ptr+2
                LDA     11,S   ; fccstk d=2 b=9
                PHA
                LDA     _fcc_img16
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                ASL
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                STZ     _fcc_ptr+2
                LDA     [_fcc_ptr]
                TAX
                CMP     #82
                BNE     _local_array_index_deref_L15
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #48
                PHA
                LDA     13,S   ; fccstk d=2 b=11
                STA     _fcc_ptr+2
                LDA     11,S   ; fccstk d=2 b=9
                PHA
                LDA     _fcc_img16
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                INC
                ASL
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                STZ     _fcc_ptr+2
                LDA     [_fcc_ptr]
                TAX
                CMP     #83
                BEQ     _local_array_index_deref_L14
_local_array_index_deref_L15
                LDA     #2
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-2
                TCS
                BRL     main_bandx
_local_array_index_deref_L14
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PHA
                LDA     13,S   ; fccstk d=2 b=11
                STA     _fcc_ptr+2
                LDA     11,S   ; fccstk d=2 b=9
                PHA
                LDA     _fcc_img16
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                STZ     _fcc_ptr+2
                LDA     [_fcc_ptr]
                AND     #$00FF
                TAX
                CMP     #92
                BNE     _local_array_index_deref_L17
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PHA
                LDA     11,S   ; fccstk d=2 b=9
                STA     _fcc_ptr
                LDA     13,S   ; fccstk d=2 b=11
                STA     _fcc_ptr+2
                LDA     [_fcc_ptr]
                AND     #$00FF
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                STZ     _fcc_ptr+2
                LDA     [_fcc_ptr]
                AND     #$00FF
                TAX
                CMP     #97
                BEQ     _local_array_index_deref_L16
_local_array_index_deref_L17
                LDA     #3
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-2
                TCS
                BRL     main_bandx
_local_array_index_deref_L16
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #64
                PHA
                LDA     13,S   ; fccstk d=2 b=11
                STA     _fcc_ptr+2
                LDA     11,S   ; fccstk d=2 b=9
                PHA
                LDA     _fcc_img16
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                ASL
                ASL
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
                LDX     #34466
                STX     _fcc_long_b_lo
                LDX     #1
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _local_array_index_deref_L19
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _local_array_index_deref_L18
_local_array_index_deref_L19
                LDA     #4
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-2
                TCS
                BRL     main_bandx
_local_array_index_deref_L18
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #32
                PHA
                LDA     15,S   ; fccstk d=2 b=13
                PHA
                LDA     15,S   ; fccstk d=4 b=11
                STA     _fcc_ptr+2
                LDA     13,S   ; fccstk d=4 b=9
                PHA
                LDA     _fcc_img16
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                ASL
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     17,S   ; fccstk d=2 b=15
                STA     _fcc_ptr+2
                LDA     [_fcc_ptr]
                ASL
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                STZ     _fcc_ptr+2
                LDA     [_fcc_ptr]
                TAX
                CMP     #72
                BNE     _local_array_index_deref_L21
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #32
                PHA
                LDA     _fcc_img16
                PHA
                LDA     15,S   ; fccstk d=4 b=11
                STA     _fcc_fpr0+2
                LDA     13,S   ; fccstk d=4 b=9
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL get
                PLY
                PLY
                PLY
                ASL
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                STZ     _fcc_ptr+2
                LDA     [_fcc_ptr]
                TAX
                CMP     #72
                BEQ     _local_array_index_deref_L20
_local_array_index_deref_L21
                LDA     #5
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-2
                TCS
                BRL     main_bandx
_local_array_index_deref_L20
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #96
                PHA
                LDA     13,S   ; fccstk d=2 b=11
                STA     _fcc_ptr+2
                LDA     11,S   ; fccstk d=2 b=9
                PHA
                LDA     _fcc_img16
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                ASL
                ASL
                ASL
                ASL
                PHA
                LDA     15,S   ; fccstk d=4 b=11
                STA     _fcc_ptr+2
                LDA     13,S   ; fccstk d=4 b=9
                PHA
                LDA     _fcc_img16
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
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
                TAX
                CMP     #302
                BNE     _local_array_index_deref_L23
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #96
                PHA
                LDA     #1
                ASL
                ASL
                ASL
                ASL
                PHA
                LDA     15,S   ; fccstk d=4 b=11
                STA     _fcc_ptr+2
                LDA     13,S   ; fccstk d=4 b=9
                PHA
                LDA     _fcc_img16
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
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
                TAX
                CMP     #202
                BEQ     _local_array_index_deref_L22
_local_array_index_deref_L23
                LDA     #6
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-2
                TCS
                BRL     main_bandx
_local_array_index_deref_L22
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #160
                STA     _fcc_fpr0
                LDA     11,S   ; fccstk d=0 b=11
                STA     _fcc_ptr+2
                LDA     9,S   ; fccstk d=0 b=9
                PHA
                LDA     _fcc_img16
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                TAX
                CMP     #12
                BNE     _local_array_index_deref_L25
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #160
                STA     _fcc_fpr0
                LDA     11,S   ; fccstk d=0 b=11
                STA     _fcc_ptr+2
                LDA     9,S   ; fccstk d=0 b=9
                PHA
                LDA     _fcc_img16
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDY     #2
                LDA     [_fcc_fpr0],Y
                AND     #$00FF
                TAX
                CMP     #22
                BNE     _local_array_index_deref_L25
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #160
                STA     _fcc_fpr0
                LDA     11,S   ; fccstk d=0 b=11
                STA     _fcc_ptr+2
                LDA     9,S   ; fccstk d=0 b=9
                PHA
                LDA     _fcc_img16
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDY     #6
                LDA     [_fcc_fpr0],Y
                STA     _fcc_long_hi
                LDY     #4
                LDA     [_fcc_fpr0],Y
                LDX     #4466
                STX     _fcc_long_b_lo
                LDX     #1
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _local_array_index_deref_L26
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _local_array_index_deref_L24
_local_array_index_deref_L26
_local_array_index_deref_L25
                LDA     #7
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-2
                TCS
                BRL     main_bandx
_local_array_index_deref_L24
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #192
                PHA
                LDA     13,S   ; fccstk d=2 b=11
                STA     _fcc_ptr+2
                LDA     11,S   ; fccstk d=2 b=9
                PHA
                LDA     _fcc_img16
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                ASL
                ASL
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                STZ     _fcc_ptr+2
                LDY     #2
                LDA     [_fcc_ptr],Y
                AND     #$00FF
                STA     _fcc_fpr0+2
                LDA     [_fcc_ptr]
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                TAX
                CMP     #5
                BEQ     _local_array_index_deref_L27
                LDA     #8
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-2
                TCS
                BRL     main_bandx
_local_array_index_deref_L27
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #48
                PHA
                LDA     13,S   ; fccstk d=2 b=11
                STA     _fcc_ptr+2
                LDA     11,S   ; fccstk d=2 b=9
                PHA
                LDA     _fcc_img16
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                TAY
                STZ     _fcc_ptr+2
                TYA
                PHA
                STA     _fcc_ptr
                LDA     [_fcc_ptr]
                CLC
                ADC     #5
                TAY
                LDA     1,S
                STA     _fcc_ptr
                STZ     _fcc_ptr+2
                TYA
                STA     [_fcc_ptr]
                PLA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #48
                PHA
                LDA     #2
                ASL
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                TAX
                CMP     #87
                BEQ     _local_array_index_deref_L28
                LDA     #9
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-2
                TCS
                BRL     main_bandx
_local_array_index_deref_L28
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PHA
                LDA     13,S   ; fccstk d=2 b=11
                STA     _fcc_ptr+2
                LDA     11,S   ; fccstk d=2 b=9
                PHA
                LDA     _fcc_img16
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                TAY
                STZ     _fcc_ptr+2
                TYA
                PHA
                STA     _fcc_ptr
                LDA     [_fcc_ptr]
                AND     #$00FF
                ORA     #1
                TAY
                LDA     1,S
                TAX
                TYA
                SEP     #$20
                MX      %10
                STX     _fcc_ptr
                PHA
                LDA     #0
                STA     _fcc_ptr+2
                PLA
                STA     [_fcc_ptr]
                REP     #$20
                MX      %00
                PLA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PHA
                LDA     #2
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                TAX
                CMP     #93
                BEQ     _local_array_index_deref_L29
                LDA     #21
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-2
                TCS
                BRL     main_bandx
_local_array_index_deref_L29
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PHA
                LDA     13,S   ; fccstk d=2 b=11
                STA     _fcc_ptr+2
                LDA     11,S   ; fccstk d=2 b=9
                PHA
                LDA     _fcc_img16
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #92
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
                ADC     #64
                PHA
                LDA     13,S   ; fccstk d=2 b=11
                STA     _fcc_ptr+2
                LDA     11,S   ; fccstk d=2 b=9
                PHA
                LDA     _fcc_img16
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                ASL
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                TAY
                STZ     _fcc_ptr+2
                TYA
                PHA
                LDA     1,S
                TAX
                STX     _fcc_ptr
                STZ     _fcc_ptr+2
                LDA     [_fcc_ptr]
                PHA
                LDA     _fcc_ptr
                CLC
                ADC     #2
                STA     _fcc_ptr
                LDA     [_fcc_ptr]
                STA     _fcc_long_hi
                PLA
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #7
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
                TAY
                LDA     1,S
                TAX
                TYA
                STX     _fcc_ptr
                PHA
                STZ     _fcc_ptr+2
                PLA
                STA     [_fcc_ptr]
                LDA     _fcc_ptr
                INC
                INC
                STA     _fcc_ptr
                LDA     _fcc_long_hi
                STA     [_fcc_ptr]
                PLA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #64
                PHA
                LDA     #2
                ASL
                ASL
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
                LDX     #34473
                STX     _fcc_long_b_lo
                LDX     #1
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _local_array_index_deref_L31
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _local_array_index_deref_L30
_local_array_index_deref_L31
                LDA     #22
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-2
                TCS
                BRL     main_bandx
_local_array_index_deref_L30
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #64
                PHA
                LDA     13,S   ; fccstk d=2 b=11
                STA     _fcc_ptr+2
                LDA     11,S   ; fccstk d=2 b=9
                PHA
                LDA     _fcc_img16
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                ASL
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$86A2
                TAY
                LDA     1,S
                STA     _fcc_ptr
                STZ     _fcc_ptr+2
                TYA
                STA     [_fcc_ptr]
                LDA     _fcc_ptr
                INC
                INC
                STA     _fcc_ptr
                LDA     _fcc_long_hi
                STA     [_fcc_ptr]
                PLA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #48
                STA     _fcc_fpr0
                LDA     11,S   ; fccstk d=0 b=11
                STA     _fcc_ptr+2
                LDA     9,S   ; fccstk d=0 b=9
                PHA
                LDA     _fcc_img16
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                INC
                STA     [_fcc_fpr0]
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #48
                PHA
                LDA     #2
                ASL
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                TAX
                CMP     #88
                BEQ     _local_array_index_deref_L32
                LDA     #23
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-2
                TCS
                BRL     main_bandx
_local_array_index_deref_L32
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #48
                STA     _fcc_fpr0
                LDA     11,S   ; fccstk d=0 b=11
                STA     _fcc_ptr+2
                LDA     9,S   ; fccstk d=0 b=9
                PHA
                LDA     _fcc_img16
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                STA     _fcc_tmp_b
                DEC
                STA     [_fcc_fpr0]
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #48
                PHA
                LDA     #2
                ASL
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                TAX
                CMP     #87
                BEQ     _local_array_index_deref_L33
                LDA     #24
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-2
                TCS
                BRL     main_bandx
_local_array_index_deref_L33
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #48
                STA     _fcc_fpr0
                LDA     11,S   ; fccstk d=0 b=11
                STA     _fcc_ptr+2
                LDA     9,S   ; fccstk d=0 b=9
                PHA
                LDA     _fcc_img16
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                STA     _fcc_tmp_b
                INC
                STA     [_fcc_fpr0]
                LDA     _fcc_tmp_b
                STA     19,S   ; fccstk d=0 b=19
                TAX
                CMP     #87
                BNE     _local_array_index_deref_L35
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #48
                PHA
                LDA     #2
                ASL
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                TAX
                CMP     #88
                BEQ     _local_array_index_deref_L34
_local_array_index_deref_L35
                LDA     #10
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-2
                TCS
                BRL     main_bandx
_local_array_index_deref_L34
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #32
                PHA
                LDA     13,S   ; fccstk d=2 b=11
                STA     _fcc_ptr+2
                LDA     11,S   ; fccstk d=2 b=9
                PHA
                LDA     _fcc_img16
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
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
                ADC     #0
                PHA
                LDA     15,S   ; fccstk d=4 b=11
                STA     _fcc_ptr+2
                LDA     13,S   ; fccstk d=4 b=9
                PHA
                LDA     _fcc_img16
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                STZ     _fcc_ptr+2
                LDA     [_fcc_ptr]
                AND     #$00FF
                TAY
                LDA     1,S
                STA     _fcc_ptr
                STZ     _fcc_ptr+2
                TYA
                STA     [_fcc_ptr]
                PLA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #32
                PHA
                LDA     #2
                ASL
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                TAX
                CMP     #92
                BEQ     _local_array_index_deref_L36
                LDA     #11
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-2
                TCS
                BRL     main_bandx
_local_array_index_deref_L36
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PHA
                LDA     13,S   ; fccstk d=2 b=11
                STA     _fcc_ptr+2
                LDA     11,S   ; fccstk d=2 b=9
                PHA
                LDA     _fcc_img16
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #32
                PHA
                LDA     15,S   ; fccstk d=4 b=11
                STA     _fcc_ptr+2
                LDA     13,S   ; fccstk d=4 b=9
                PHA
                LDA     _fcc_img16
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                ASL
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                STZ     _fcc_ptr+2
                LDA     [_fcc_ptr]
                INC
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
                ADC     #0
                PHA
                LDA     #2
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                TAX
                CMP     #93
                BEQ     _local_array_index_deref_L37
                LDA     #12
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-2
                TCS
                BRL     main_bandx
_local_array_index_deref_L37
                LDA     _fcc_img16
                SEC
                SBC     #6
                BVC     _local_array_index_deref_L40
                EOR     #$8000
_local_array_index_deref_L40
                BPL     _local_array_index_deref_L38
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #32
                PHA
                LDA     13,S   ; fccstk d=2 b=11
                STA     _fcc_ptr+2
                LDA     11,S   ; fccstk d=2 b=9
                PHA
                LDA     _fcc_img16
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                ASL
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                STZ     _fcc_ptr+2
                LDA     [_fcc_ptr]
                BRA     _local_array_index_deref_L39
_local_array_index_deref_L38
                LDA     #0
_local_array_index_deref_L39
                STA     19,S   ; fccstk d=0 b=19
                TAX
                CMP     #92
                BEQ     _local_array_index_deref_L41
                LDA     #13
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-2
                TCS
                BRL     main_bandx
_local_array_index_deref_L41
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #32
                PHA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #32
                PHA
                LDA     15,S   ; fccstk d=4 b=11
                STA     _fcc_ptr+2
                LDA     13,S   ; fccstk d=4 b=9
                PHA
                LDA     _fcc_img16
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                ASL
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                STZ     _fcc_ptr+2
                LDA     [_fcc_ptr]
                SEC
                SBC     #90
                ASL
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                STZ     _fcc_ptr+2
                LDA     [_fcc_ptr]
                TAX
                CMP     #92
                BEQ     _local_array_index_deref_L42
                LDA     #14
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-2
                TCS
                BRL     main_bandx
_local_array_index_deref_L42
                LDA     #5
                CLC
                ADC     #dat
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0+2
                STA     11,S   ; fccstk d=0 b=11
                LDA     _fcc_fpr0
                STA     9,S   ; fccstk d=0 b=9
                LDA     far_p+2
                STA     23,S   ; fccstk d=0 b=23
                LDA     far_p
                STA     21,S   ; fccstk d=0 b=21
                LDA     far_l+2
                STA     27,S   ; fccstk d=0 b=27
                LDA     far_l
                STA     25,S   ; fccstk d=0 b=25
                LDA     far_c+2
                STA     _fcc_fpr0+2
                LDA     far_c
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     31,S   ; fccstk d=0 b=31
                LDA     _fcc_fpr0
                STA     29,S   ; fccstk d=0 b=29
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #32
                PHA
                LDA     11,S   ; fccstk d=2 b=9
                STA     _fcc_ptr
                LDA     13,S   ; fccstk d=2 b=11
                STA     _fcc_ptr+2
                LDA     [_fcc_ptr]
                AND     #$00FF
                ASL
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                STZ     _fcc_ptr+2
                LDA     [_fcc_ptr]
                TAX
                CMP     #92
                BNE     _local_array_index_deref_L44
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #48
                PHA
                LDA     11,S   ; fccstk d=2 b=9
                STA     _fcc_ptr
                LDA     13,S   ; fccstk d=2 b=11
                STA     _fcc_ptr+2
                LDA     [_fcc_ptr]
                AND     #$00FF
                ASL
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                STZ     _fcc_ptr+2
                LDA     [_fcc_ptr]
                TAX
                CMP     #88
                BNE     _local_array_index_deref_L44
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #64
                PHA
                LDA     11,S   ; fccstk d=2 b=9
                STA     _fcc_ptr
                LDA     13,S   ; fccstk d=2 b=11
                STA     _fcc_ptr+2
                LDA     [_fcc_ptr]
                AND     #$00FF
                ASL
                ASL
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
                LDX     #34466
                STX     _fcc_long_b_lo
                LDX     #1
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _local_array_index_deref_L45
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _local_array_index_deref_L43
_local_array_index_deref_L45
_local_array_index_deref_L44
                LDA     #15
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-2
                TCS
                BRL     main_bandx
_local_array_index_deref_L43
                LDA     21,S   ; fccstk d=0 b=21
                PHA
                LDA     11,S   ; fccstk d=2 b=9
                STA     _fcc_ptr
                LDA     13,S   ; fccstk d=2 b=11
                STA     _fcc_ptr+2
                LDA     [_fcc_ptr]
                AND     #$00FF
                ASL
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     23,S   ; fccstk d=0 b=23
                STA     _fcc_ptr+2
                LDA     [_fcc_ptr]
                TAX
                CMP     #402
                BNE     _local_array_index_deref_L47
                LDA     25,S   ; fccstk d=0 b=25
                PHA
                LDA     11,S   ; fccstk d=2 b=9
                STA     _fcc_ptr
                LDA     13,S   ; fccstk d=2 b=11
                STA     _fcc_ptr+2
                LDA     [_fcc_ptr]
                AND     #$00FF
                ASL
                ASL
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                TAY
                LDA     27,S   ; fccstk d=0 b=27
                STA     _fcc_ptr+2
                TYA
                LDA     [_fcc_ptr]
                STA     _fcc_long_b_lo
                LDA     _fcc_ptr
                INC
                INC
                STA     _fcc_ptr
                LDA     [_fcc_ptr]
                STA     _fcc_long_hi
                LDA     _fcc_long_b_lo
                LDX     #41250
                STX     _fcc_long_b_lo
                LDX     #7
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _local_array_index_deref_L47
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _local_array_index_deref_L47
                LDA     29,S   ; fccstk d=0 b=29
                PHA
                LDA     11,S   ; fccstk d=2 b=9
                STA     _fcc_ptr
                LDA     13,S   ; fccstk d=2 b=11
                STA     _fcc_ptr+2
                LDA     [_fcc_ptr]
                AND     #$00FF
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     31,S   ; fccstk d=0 b=31
                STA     _fcc_ptr+2
                LDA     [_fcc_ptr]
                AND     #$00FF
                TAX
                CMP     #62
                BEQ     _local_array_index_deref_L46
_local_array_index_deref_L47
                LDA     #16
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-2
                TCS
                BRL     main_bandx
_local_array_index_deref_L46
                LDA     9,S   ; fccstk d=0 b=9
                STA     _fcc_ptr
                LDA     11,S   ; fccstk d=0 b=11
                STA     _fcc_ptr+2
                LDA     [_fcc_ptr]
                AND     #$00FF
                ASL
                STA     _fcc_tmp_b
                LDA     far_p+2
                STA     _fcc_ptr+2
                LDA     far_p
                CLC
                ADC     _fcc_tmp_b
                STA     _fcc_ptr
                LDA     [_fcc_ptr]
                TAX
                CMP     #402
                BNE     _local_array_index_deref_L49
                LDA     9,S   ; fccstk d=0 b=9
                STA     _fcc_ptr
                LDA     11,S   ; fccstk d=0 b=11
                STA     _fcc_ptr+2
                LDA     [_fcc_ptr]
                AND     #$00FF
                ASL
                TAX
                LDA:    gi,X
                TAX
                CMP     #2
                BEQ     _local_array_index_deref_L48
_local_array_index_deref_L49
                LDA     #17
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-2
                TCS
                BRL     main_bandx
_local_array_index_deref_L48
                LDA     21,S   ; fccstk d=0 b=21
                PHA
                LDA     15,S   ; fccstk d=2 b=13
                STA     _fcc_ptr
                LDA     17,S   ; fccstk d=2 b=15
                STA     _fcc_ptr+2
                LDA     [_fcc_ptr]
                ASL
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     23,S   ; fccstk d=0 b=23
                STA     _fcc_ptr+2
                LDA     [_fcc_ptr]
                TAX
                CMP     #400
                BNE     _local_array_index_deref_L51
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #96
                PHA
                LDA     11,S   ; fccstk d=2 b=9
                STA     _fcc_ptr
                LDA     13,S   ; fccstk d=2 b=11
                STA     _fcc_ptr+2
                LDA     [_fcc_ptr]
                AND     #$00FF
                ASL
                ASL
                ASL
                ASL
                PHA
                LDA     13,S   ; fccstk d=4 b=9
                STA     _fcc_ptr
                LDA     15,S   ; fccstk d=4 b=11
                STA     _fcc_ptr+2
                LDA     [_fcc_ptr]
                AND     #$00FF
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
                TAX
                CMP     #302
                BEQ     _local_array_index_deref_L50
_local_array_index_deref_L51
                LDA     #18
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-2
                TCS
                BRL     main_bandx
_local_array_index_deref_L50
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #160
                STA     _fcc_fpr0
                LDA     9,S   ; fccstk d=0 b=9
                STA     _fcc_ptr
                LDA     11,S   ; fccstk d=0 b=11
                STA     _fcc_ptr+2
                LDA     [_fcc_ptr]
                AND     #$00FF
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDY     #6
                LDA     [_fcc_fpr0],Y
                STA     _fcc_long_hi
                LDY     #4
                LDA     [_fcc_fpr0],Y
                LDX     #4466
                STX     _fcc_long_b_lo
                LDX     #1
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _local_array_index_deref_L53
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _local_array_index_deref_L53
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #192
                PHA
                LDA     11,S   ; fccstk d=2 b=9
                STA     _fcc_ptr
                LDA     13,S   ; fccstk d=2 b=11
                STA     _fcc_ptr+2
                LDA     [_fcc_ptr]
                AND     #$00FF
                ASL
                ASL
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                STZ     _fcc_ptr+2
                LDY     #2
                LDA     [_fcc_ptr],Y
                AND     #$00FF
                STA     _fcc_fpr0+2
                LDA     [_fcc_ptr]
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                TAX
                CMP     #5
                BEQ     _local_array_index_deref_L52
_local_array_index_deref_L53
                LDA     #19
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-2
                TCS
                BRA     main_bandx
_local_array_index_deref_L52
                LDA     #42
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-2
                TCS
main_bandx
                PLA
                STA     _fcc_img16
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     210
main_STKGUARD    EQU     1
                FGX2_RELOC_COUNT 7
