                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from frame_long_edge.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT _frame_long_edge_touch
_frame_long_edge_touch            ENT
                PEI     _fcc_fb
                TSC
                DO      _frame_long_edge_touch_STKGUARD
                BCC     _frame_long_edge_touch_stkovf
                CMP     _fcc_stkfloor
                BCS     _frame_long_edge_touch_stkok
_frame_long_edge_touch_stkovf       JMP     _fcc_stkoflow
                FIN
_frame_long_edge_touch_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                DO      8+_frame_long_edge_touch_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+_frame_long_edge_touch_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+_frame_long_edge_touch_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_ptr+2
                DO      6+_frame_long_edge_touch_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+_frame_long_edge_touch_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+_frame_long_edge_touch_FRAMESIZE,S   ; fccstk d=0 b=6 fs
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
                LDA     #1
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
                DO      8+_frame_long_edge_touch_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+_frame_long_edge_touch_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+_frame_long_edge_touch_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_ptr+2
                DO      6+_frame_long_edge_touch_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+_frame_long_edge_touch_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+_frame_long_edge_touch_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                PHA
                DO      12+_frame_long_edge_touch_FRAMESIZE/256
                TSC
                CLC
                ADC     #12+_frame_long_edge_touch_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     12+_frame_long_edge_touch_FRAMESIZE,S   ; fccstk d=2 b=10 fs
                FIN
                DEC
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
                LDA     #2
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
                DO      8+_frame_long_edge_touch_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+_frame_long_edge_touch_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+_frame_long_edge_touch_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_ptr+2
                DO      6+_frame_long_edge_touch_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+_frame_long_edge_touch_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+_frame_long_edge_touch_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                PHA
                LDA     #0
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                PHA
                DO      10+_frame_long_edge_touch_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+_frame_long_edge_touch_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+_frame_long_edge_touch_FRAMESIZE,S   ; fccstk d=2 b=8 fs
                FIN
                STA     _fcc_ptr+2
                DO      8+_frame_long_edge_touch_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+_frame_long_edge_touch_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+_frame_long_edge_touch_FRAMESIZE,S   ; fccstk d=2 b=6 fs
                FIN
                PHA
                DO      14+_frame_long_edge_touch_FRAMESIZE/256
                TSC
                CLC
                ADC     #14+_frame_long_edge_touch_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     14+_frame_long_edge_touch_FRAMESIZE,S   ; fccstk d=4 b=10 fs
                FIN
                TAX
                DEC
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
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_frame_long_edge_touch_FRAMESIZE   EQU     0
_frame_long_edge_touch_STKGUARD    EQU     0
                FGX2_EXPORT _frame_long_edge_f234
_frame_long_edge_f234            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #_frame_long_edge_f234_FRAMESIZE
                DO      _frame_long_edge_f234_STKGUARD
                BCC     _frame_long_edge_f234_stkovf
                CMP     _fcc_stkfloor
                BCS     _frame_long_edge_f234_stkok
_frame_long_edge_f234_stkovf       JMP     _fcc_stkoflow
                FIN
_frame_long_edge_f234_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #3
                STA     1,S   ; fccstk d=0 b=1
                LDA     #0
                STA     245,S   ; fccstk d=0 b=245
                TAY
                LDA     #0
                STA     247,S   ; fccstk d=0 b=247
                TYA
                LDA     #0
                STA     249,S   ; fccstk d=0 b=249
                TAY
                LDA     #0
                STA     251,S   ; fccstk d=0 b=251
                TYA
                LDA     #0
                STA     253,S   ; fccstk d=0 b=253
                TAY
                LDA     #0
                STA     255,S   ; fccstk d=0 b=255
                TYA
                STZ     _fcc_tmp_b
                TSC
                CLC
                ADC     #257
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     _fcc_tmp_b
                STA     [_fcc_fp]
                LDA     #0
                LDY     #2
                STA     [_fcc_fp],Y
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$86A0
                STA     _fcc_tmp_b
                TSC
                CLC
                ADC     #261
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     _fcc_tmp_b
                STA     [_fcc_fp]
                LDA     _fcc_long_hi
                LDY     #2
                STA     [_fcc_fp],Y
                LDA     #2
                STA     _fcc_tmp_b
                TSC
                CLC
                ADC     #265
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     _fcc_tmp_b
                STA     [_fcc_fp]
                LDA     #0
                LDY     #2
                STA     [_fcc_fp],Y
                LDA     #3
                STA     _fcc_tmp_b
                TSC
                CLC
                ADC     #269
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     _fcc_tmp_b
                STA     [_fcc_fp]
                LDA     #0
                LDY     #2
                STA     [_fcc_fp],Y
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$1170
                STA     3,S   ; fccstk d=0 b=3
                LDA     _fcc_long_hi
                STA     5,S   ; fccstk d=0 b=5
                LDA     #5
                STA     _fcc_tmp_b
                STA     7,S   ; fccstk d=0 b=7
                LDA     _fcc_tmp_b
                JSR     _fcc_long_from_int
                LDA     _fcc_long_hi
                STA     9,S   ; fccstk d=0 b=9
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #244
                PHA
                LDA     #1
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
                LDA     #$0001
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
                ADC     #244
                PHA
                LDA     #2
                ASL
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
                ADC     #244
                PHA
                LDA     #1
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
                CLC
                ADC     #1
                BCC     _frame_long_edge_L0
                INC     _fcc_long_hi
_frame_long_edge_L0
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
                ADC     #260
                PHA
                LDA     #1
                ASL
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     1,S
                TAX
                STX     _fcc_ptr
                STZ     _fcc_ptr+2
                LDA     [_fcc_ptr]
                PHA
                LDA     _fcc_ptr
                INC
                INC
                STA     _fcc_ptr
                LDA     [_fcc_ptr]
                STA     _fcc_long_hi
                PLA
                PEI     _fcc_long_hi
                PHA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #260
                PHA
                LDA     #0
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
                CLC
                ADC     #2
                STA     _fcc_ptr
                LDA     [_fcc_ptr]
                STA     _fcc_long_hi
                LDA     _fcc_long_b_lo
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
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                INC
                INC
                CLC
                ADC     #4
                STA     _fcc_fpr0
                LDA     #1
                JSR     _fcc_long_from_int
                STA     _fcc_long_b_lo
                LDA     _fcc_long_hi
                STA     _fcc_long_b_hi
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_long_hi
                LDA     [_fcc_fpr0]
                JSR     _fcc_long_add
                STA     [_fcc_fpr0]
                TAX
                LDA     _fcc_long_hi
                LDY     #2
                STA     [_fcc_fpr0],Y
                TXA
                LDA     #234
                PHA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #10
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL _frame_long_edge_touch
                PLY
                PLY
                PLY
                CLC
                ADC     1,S   ; fccstk d=0 b=1
                PHA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #244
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
                PEI     _fcc_long_hi
                PHA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #244
                PHA
                LDA     #1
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
                CLC
                ADC     #2
                STA     _fcc_ptr
                LDA     [_fcc_ptr]
                STA     _fcc_long_hi
                LDA     _fcc_long_b_lo
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_sub
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                JSR     _fcc_long_from_int
                PEI     _fcc_long_hi
                PHA
                LDA     _fcc_long_b_lo
                LDX     _fcc_long_b_hi
                STX     _fcc_long_hi
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                PEI     _fcc_long_hi
                PHA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #244
                PHA
                LDA     #0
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
                CLC
                ADC     #2
                STA     _fcc_ptr
                LDA     [_fcc_ptr]
                STA     _fcc_long_hi
                LDA     _fcc_long_b_lo
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                PEI     _fcc_long_hi
                PHA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #260
                PHA
                LDA     #1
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
                SEC
                SBC     #34466
                TAX
                LDA     _fcc_long_hi
                SBC     #1
                STA     _fcc_long_hi
                TXA
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                PEI     _fcc_long_hi
                PHA
                LDA     9,S   ; fccstk d=4 b=5
                STA     _fcc_long_hi
                LDA     7,S   ; fccstk d=4 b=3
                SEC
                SBC     #4464
                TAX
                LDA     _fcc_long_hi
                SBC     #1
                STA     _fcc_long_hi
                TXA
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                PEI     _fcc_long_hi
                PHA
                LDA     13,S   ; fccstk d=4 b=9
                STA     _fcc_long_hi
                LDA     11,S   ; fccstk d=4 b=7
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
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #244
                PHA
                LDA     #1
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
                CLC
                ADC     #2
                STA     _fcc_ptr
                LDA     [_fcc_ptr]
                STA     _fcc_long_hi
                LDA     _fcc_long_b_lo
                LDX     #1
                STX     _fcc_long_b_lo
                LDX     #1
                STX     _fcc_long_b_hi
                JSR     _fcc_long_eq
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
                JSR     _fcc_long_add
                TAY
                TSC
                CLC
                ADC     #_frame_long_edge_f234_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_frame_long_edge_f234_FRAMESIZE   EQU     272
_frame_long_edge_f234_STKGUARD    EQU     1
                FGX2_EXPORT _frame_long_edge_f236
_frame_long_edge_f236            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #_frame_long_edge_f236_FRAMESIZE
                DO      _frame_long_edge_f236_STKGUARD
                BCC     _frame_long_edge_f236_stkovf
                CMP     _fcc_stkfloor
                BCS     _frame_long_edge_f236_stkok
_frame_long_edge_f236_stkovf       JMP     _fcc_stkoflow
                FIN
_frame_long_edge_f236_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #3
                STA     1,S   ; fccstk d=0 b=1
                LDA     #0
                STA     247,S   ; fccstk d=0 b=247
                TAY
                LDA     #0
                STA     249,S   ; fccstk d=0 b=249
                TYA
                LDA     #0
                STA     251,S   ; fccstk d=0 b=251
                TAY
                LDA     #0
                STA     253,S   ; fccstk d=0 b=253
                TYA
                STZ     _fcc_tmp_b
                TSC
                CLC
                ADC     #255
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     _fcc_tmp_b
                STA     [_fcc_fp]
                LDA     #0
                LDY     #2
                STA     [_fcc_fp],Y
                STZ     _fcc_tmp_b
                TSC
                CLC
                ADC     #259
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     _fcc_tmp_b
                STA     [_fcc_fp]
                LDA     #0
                LDY     #2
                STA     [_fcc_fp],Y
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$86A0
                STA     _fcc_tmp_b
                TSC
                CLC
                ADC     #263
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     _fcc_tmp_b
                STA     [_fcc_fp]
                LDA     _fcc_long_hi
                LDY     #2
                STA     [_fcc_fp],Y
                LDA     #2
                STA     _fcc_tmp_b
                TSC
                CLC
                ADC     #267
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     _fcc_tmp_b
                STA     [_fcc_fp]
                LDA     #0
                LDY     #2
                STA     [_fcc_fp],Y
                LDA     #3
                STA     _fcc_tmp_b
                TSC
                CLC
                ADC     #271
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     _fcc_tmp_b
                STA     [_fcc_fp]
                LDA     #0
                LDY     #2
                STA     [_fcc_fp],Y
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$1170
                STA     3,S   ; fccstk d=0 b=3
                LDA     _fcc_long_hi
                STA     5,S   ; fccstk d=0 b=5
                LDA     #5
                STA     _fcc_tmp_b
                STA     7,S   ; fccstk d=0 b=7
                LDA     _fcc_tmp_b
                JSR     _fcc_long_from_int
                LDA     _fcc_long_hi
                STA     9,S   ; fccstk d=0 b=9
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #246
                PHA
                LDA     #1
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
                LDA     #$0001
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
                ADC     #246
                PHA
                LDA     #2
                ASL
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
                ADC     #246
                PHA
                LDA     #1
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
                CLC
                ADC     #1
                BCC     _frame_long_edge_L1
                INC     _fcc_long_hi
_frame_long_edge_L1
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
                ADC     #262
                PHA
                LDA     #1
                ASL
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     1,S
                TAX
                STX     _fcc_ptr
                STZ     _fcc_ptr+2
                LDA     [_fcc_ptr]
                PHA
                LDA     _fcc_ptr
                INC
                INC
                STA     _fcc_ptr
                LDA     [_fcc_ptr]
                STA     _fcc_long_hi
                PLA
                PEI     _fcc_long_hi
                PHA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #262
                PHA
                LDA     #0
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
                CLC
                ADC     #2
                STA     _fcc_ptr
                LDA     [_fcc_ptr]
                STA     _fcc_long_hi
                LDA     _fcc_long_b_lo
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
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                INC
                INC
                CLC
                ADC     #4
                STA     _fcc_fpr0
                LDA     #1
                JSR     _fcc_long_from_int
                STA     _fcc_long_b_lo
                LDA     _fcc_long_hi
                STA     _fcc_long_b_hi
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_long_hi
                LDA     [_fcc_fpr0]
                JSR     _fcc_long_add
                STA     [_fcc_fpr0]
                TAX
                LDA     _fcc_long_hi
                LDY     #2
                STA     [_fcc_fpr0],Y
                TXA
                LDA     #236
                PHA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #10
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL _frame_long_edge_touch
                PLY
                PLY
                PLY
                CLC
                ADC     1,S   ; fccstk d=0 b=1
                PHA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #246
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
                PEI     _fcc_long_hi
                PHA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #246
                PHA
                LDA     #1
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
                CLC
                ADC     #2
                STA     _fcc_ptr
                LDA     [_fcc_ptr]
                STA     _fcc_long_hi
                LDA     _fcc_long_b_lo
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_sub
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                JSR     _fcc_long_from_int
                PEI     _fcc_long_hi
                PHA
                LDA     _fcc_long_b_lo
                LDX     _fcc_long_b_hi
                STX     _fcc_long_hi
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                PEI     _fcc_long_hi
                PHA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #246
                PHA
                LDA     #0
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
                CLC
                ADC     #2
                STA     _fcc_ptr
                LDA     [_fcc_ptr]
                STA     _fcc_long_hi
                LDA     _fcc_long_b_lo
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                PEI     _fcc_long_hi
                PHA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #262
                PHA
                LDA     #1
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
                SEC
                SBC     #34466
                TAX
                LDA     _fcc_long_hi
                SBC     #1
                STA     _fcc_long_hi
                TXA
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                PEI     _fcc_long_hi
                PHA
                LDA     9,S   ; fccstk d=4 b=5
                STA     _fcc_long_hi
                LDA     7,S   ; fccstk d=4 b=3
                SEC
                SBC     #4464
                TAX
                LDA     _fcc_long_hi
                SBC     #1
                STA     _fcc_long_hi
                TXA
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                PEI     _fcc_long_hi
                PHA
                LDA     13,S   ; fccstk d=4 b=9
                STA     _fcc_long_hi
                LDA     11,S   ; fccstk d=4 b=7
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
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #246
                PHA
                LDA     #1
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
                CLC
                ADC     #2
                STA     _fcc_ptr
                LDA     [_fcc_ptr]
                STA     _fcc_long_hi
                LDA     _fcc_long_b_lo
                LDX     #1
                STX     _fcc_long_b_lo
                LDX     #1
                STX     _fcc_long_b_hi
                JSR     _fcc_long_eq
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
                JSR     _fcc_long_add
                TAY
                TSC
                CLC
                ADC     #_frame_long_edge_f236_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_frame_long_edge_f236_FRAMESIZE   EQU     274
_frame_long_edge_f236_STKGUARD    EQU     1
                FGX2_EXPORT _frame_long_edge_f238
_frame_long_edge_f238            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #_frame_long_edge_f238_FRAMESIZE
                DO      _frame_long_edge_f238_STKGUARD
                BCC     _frame_long_edge_f238_stkovf
                CMP     _fcc_stkfloor
                BCS     _frame_long_edge_f238_stkok
_frame_long_edge_f238_stkovf       JMP     _fcc_stkoflow
                FIN
_frame_long_edge_f238_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #3
                STA     1,S   ; fccstk d=0 b=1
                LDA     #0
                STA     249,S   ; fccstk d=0 b=249
                TAY
                LDA     #0
                STA     251,S   ; fccstk d=0 b=251
                TYA
                LDA     #0
                STA     253,S   ; fccstk d=0 b=253
                TAY
                LDA     #0
                STA     255,S   ; fccstk d=0 b=255
                TYA
                STZ     _fcc_tmp_b
                TSC
                CLC
                ADC     #257
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     _fcc_tmp_b
                STA     [_fcc_fp]
                LDA     #0
                LDY     #2
                STA     [_fcc_fp],Y
                STZ     _fcc_tmp_b
                TSC
                CLC
                ADC     #261
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     _fcc_tmp_b
                STA     [_fcc_fp]
                LDA     #0
                LDY     #2
                STA     [_fcc_fp],Y
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$86A0
                STA     _fcc_tmp_b
                TSC
                CLC
                ADC     #265
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     _fcc_tmp_b
                STA     [_fcc_fp]
                LDA     _fcc_long_hi
                LDY     #2
                STA     [_fcc_fp],Y
                LDA     #2
                STA     _fcc_tmp_b
                TSC
                CLC
                ADC     #269
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     _fcc_tmp_b
                STA     [_fcc_fp]
                LDA     #0
                LDY     #2
                STA     [_fcc_fp],Y
                LDA     #3
                STA     _fcc_tmp_b
                TSC
                CLC
                ADC     #273
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     _fcc_tmp_b
                STA     [_fcc_fp]
                LDA     #0
                LDY     #2
                STA     [_fcc_fp],Y
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$1170
                STA     3,S   ; fccstk d=0 b=3
                LDA     _fcc_long_hi
                STA     5,S   ; fccstk d=0 b=5
                LDA     #5
                STA     _fcc_tmp_b
                STA     7,S   ; fccstk d=0 b=7
                LDA     _fcc_tmp_b
                JSR     _fcc_long_from_int
                LDA     _fcc_long_hi
                STA     9,S   ; fccstk d=0 b=9
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #248
                PHA
                LDA     #1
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
                LDA     #$0001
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
                ADC     #248
                PHA
                LDA     #2
                ASL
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
                ADC     #248
                PHA
                LDA     #1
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
                CLC
                ADC     #1
                BCC     _frame_long_edge_L2
                INC     _fcc_long_hi
_frame_long_edge_L2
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
                ADC     #264
                PHA
                LDA     #1
                ASL
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     1,S
                TAX
                STX     _fcc_ptr
                STZ     _fcc_ptr+2
                LDA     [_fcc_ptr]
                PHA
                LDA     _fcc_ptr
                INC
                INC
                STA     _fcc_ptr
                LDA     [_fcc_ptr]
                STA     _fcc_long_hi
                PLA
                PEI     _fcc_long_hi
                PHA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #264
                PHA
                LDA     #0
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
                CLC
                ADC     #2
                STA     _fcc_ptr
                LDA     [_fcc_ptr]
                STA     _fcc_long_hi
                LDA     _fcc_long_b_lo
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
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                INC
                INC
                CLC
                ADC     #4
                STA     _fcc_fpr0
                LDA     #1
                JSR     _fcc_long_from_int
                STA     _fcc_long_b_lo
                LDA     _fcc_long_hi
                STA     _fcc_long_b_hi
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_long_hi
                LDA     [_fcc_fpr0]
                JSR     _fcc_long_add
                STA     [_fcc_fpr0]
                TAX
                LDA     _fcc_long_hi
                LDY     #2
                STA     [_fcc_fpr0],Y
                TXA
                LDA     #238
                PHA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #10
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL _frame_long_edge_touch
                PLY
                PLY
                PLY
                CLC
                ADC     1,S   ; fccstk d=0 b=1
                PHA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #248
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
                PEI     _fcc_long_hi
                PHA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #248
                PHA
                LDA     #1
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
                CLC
                ADC     #2
                STA     _fcc_ptr
                LDA     [_fcc_ptr]
                STA     _fcc_long_hi
                LDA     _fcc_long_b_lo
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_sub
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                JSR     _fcc_long_from_int
                PEI     _fcc_long_hi
                PHA
                LDA     _fcc_long_b_lo
                LDX     _fcc_long_b_hi
                STX     _fcc_long_hi
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                PEI     _fcc_long_hi
                PHA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #248
                PHA
                LDA     #0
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
                CLC
                ADC     #2
                STA     _fcc_ptr
                LDA     [_fcc_ptr]
                STA     _fcc_long_hi
                LDA     _fcc_long_b_lo
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                PEI     _fcc_long_hi
                PHA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #264
                PHA
                LDA     #1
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
                SEC
                SBC     #34466
                TAX
                LDA     _fcc_long_hi
                SBC     #1
                STA     _fcc_long_hi
                TXA
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                PEI     _fcc_long_hi
                PHA
                LDA     9,S   ; fccstk d=4 b=5
                STA     _fcc_long_hi
                LDA     7,S   ; fccstk d=4 b=3
                SEC
                SBC     #4464
                TAX
                LDA     _fcc_long_hi
                SBC     #1
                STA     _fcc_long_hi
                TXA
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                PEI     _fcc_long_hi
                PHA
                LDA     13,S   ; fccstk d=4 b=9
                STA     _fcc_long_hi
                LDA     11,S   ; fccstk d=4 b=7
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
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #248
                PHA
                LDA     #1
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
                CLC
                ADC     #2
                STA     _fcc_ptr
                LDA     [_fcc_ptr]
                STA     _fcc_long_hi
                LDA     _fcc_long_b_lo
                LDX     #1
                STX     _fcc_long_b_lo
                LDX     #1
                STX     _fcc_long_b_hi
                JSR     _fcc_long_eq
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
                JSR     _fcc_long_add
                TAY
                TSC
                CLC
                ADC     #_frame_long_edge_f238_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_frame_long_edge_f238_FRAMESIZE   EQU     276
_frame_long_edge_f238_STKGUARD    EQU     1
                FGX2_EXPORT _frame_long_edge_f240
_frame_long_edge_f240            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #_frame_long_edge_f240_FRAMESIZE
                DO      _frame_long_edge_f240_STKGUARD
                BCC     _frame_long_edge_f240_stkovf
                CMP     _fcc_stkfloor
                BCS     _frame_long_edge_f240_stkok
_frame_long_edge_f240_stkovf       JMP     _fcc_stkoflow
                FIN
_frame_long_edge_f240_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #3
                STA     1,S   ; fccstk d=0 b=1
                LDA     #0
                STA     251,S   ; fccstk d=0 b=251
                TAY
                LDA     #0
                STA     253,S   ; fccstk d=0 b=253
                TYA
                STZ     _fcc_tmp_b
                TSC
                CLC
                ADC     #255
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     _fcc_tmp_b
                STA     [_fcc_fp]
                LDA     #0
                LDY     #2
                STA     [_fcc_fp],Y
                STZ     _fcc_tmp_b
                TSC
                CLC
                ADC     #259
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     _fcc_tmp_b
                STA     [_fcc_fp]
                LDA     #0
                LDY     #2
                STA     [_fcc_fp],Y
                STZ     _fcc_tmp_b
                TSC
                CLC
                ADC     #263
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     _fcc_tmp_b
                STA     [_fcc_fp]
                LDA     #0
                LDY     #2
                STA     [_fcc_fp],Y
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$86A0
                STA     _fcc_tmp_b
                TSC
                CLC
                ADC     #267
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     _fcc_tmp_b
                STA     [_fcc_fp]
                LDA     _fcc_long_hi
                LDY     #2
                STA     [_fcc_fp],Y
                LDA     #2
                STA     _fcc_tmp_b
                TSC
                CLC
                ADC     #271
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     _fcc_tmp_b
                STA     [_fcc_fp]
                LDA     #0
                LDY     #2
                STA     [_fcc_fp],Y
                LDA     #3
                STA     _fcc_tmp_b
                TSC
                CLC
                ADC     #275
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     _fcc_tmp_b
                STA     [_fcc_fp]
                LDA     #0
                LDY     #2
                STA     [_fcc_fp],Y
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$1170
                STA     3,S   ; fccstk d=0 b=3
                LDA     _fcc_long_hi
                STA     5,S   ; fccstk d=0 b=5
                LDA     #5
                STA     _fcc_tmp_b
                STA     7,S   ; fccstk d=0 b=7
                LDA     _fcc_tmp_b
                JSR     _fcc_long_from_int
                LDA     _fcc_long_hi
                STA     9,S   ; fccstk d=0 b=9
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #250
                PHA
                LDA     #1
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
                LDA     #$0001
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
                ADC     #250
                PHA
                LDA     #2
                ASL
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
                ADC     #250
                PHA
                LDA     #1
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
                CLC
                ADC     #1
                BCC     _frame_long_edge_L3
                INC     _fcc_long_hi
_frame_long_edge_L3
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
                ADC     #266
                PHA
                LDA     #1
                ASL
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     1,S
                TAX
                STX     _fcc_ptr
                STZ     _fcc_ptr+2
                LDA     [_fcc_ptr]
                PHA
                LDA     _fcc_ptr
                INC
                INC
                STA     _fcc_ptr
                LDA     [_fcc_ptr]
                STA     _fcc_long_hi
                PLA
                PEI     _fcc_long_hi
                PHA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #266
                PHA
                LDA     #0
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
                CLC
                ADC     #2
                STA     _fcc_ptr
                LDA     [_fcc_ptr]
                STA     _fcc_long_hi
                LDA     _fcc_long_b_lo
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
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                INC
                INC
                CLC
                ADC     #4
                STA     _fcc_fpr0
                LDA     #1
                JSR     _fcc_long_from_int
                STA     _fcc_long_b_lo
                LDA     _fcc_long_hi
                STA     _fcc_long_b_hi
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_long_hi
                LDA     [_fcc_fpr0]
                JSR     _fcc_long_add
                STA     [_fcc_fpr0]
                TAX
                LDA     _fcc_long_hi
                LDY     #2
                STA     [_fcc_fpr0],Y
                TXA
                LDA     #240
                PHA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #10
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL _frame_long_edge_touch
                PLY
                PLY
                PLY
                CLC
                ADC     1,S   ; fccstk d=0 b=1
                PHA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #250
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
                PEI     _fcc_long_hi
                PHA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #250
                PHA
                LDA     #1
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
                CLC
                ADC     #2
                STA     _fcc_ptr
                LDA     [_fcc_ptr]
                STA     _fcc_long_hi
                LDA     _fcc_long_b_lo
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_sub
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                JSR     _fcc_long_from_int
                PEI     _fcc_long_hi
                PHA
                LDA     _fcc_long_b_lo
                LDX     _fcc_long_b_hi
                STX     _fcc_long_hi
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                PEI     _fcc_long_hi
                PHA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #250
                PHA
                LDA     #0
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
                CLC
                ADC     #2
                STA     _fcc_ptr
                LDA     [_fcc_ptr]
                STA     _fcc_long_hi
                LDA     _fcc_long_b_lo
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                PEI     _fcc_long_hi
                PHA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #266
                PHA
                LDA     #1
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
                SEC
                SBC     #34466
                TAX
                LDA     _fcc_long_hi
                SBC     #1
                STA     _fcc_long_hi
                TXA
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                PEI     _fcc_long_hi
                PHA
                LDA     9,S   ; fccstk d=4 b=5
                STA     _fcc_long_hi
                LDA     7,S   ; fccstk d=4 b=3
                SEC
                SBC     #4464
                TAX
                LDA     _fcc_long_hi
                SBC     #1
                STA     _fcc_long_hi
                TXA
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                PEI     _fcc_long_hi
                PHA
                LDA     13,S   ; fccstk d=4 b=9
                STA     _fcc_long_hi
                LDA     11,S   ; fccstk d=4 b=7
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
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #250
                PHA
                LDA     #1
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
                CLC
                ADC     #2
                STA     _fcc_ptr
                LDA     [_fcc_ptr]
                STA     _fcc_long_hi
                LDA     _fcc_long_b_lo
                LDX     #1
                STX     _fcc_long_b_lo
                LDX     #1
                STX     _fcc_long_b_hi
                JSR     _fcc_long_eq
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
                JSR     _fcc_long_add
                TAY
                TSC
                CLC
                ADC     #_frame_long_edge_f240_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_frame_long_edge_f240_FRAMESIZE   EQU     278
_frame_long_edge_f240_STKGUARD    EQU     1
                FGX2_EXPORT _frame_long_edge_f242
_frame_long_edge_f242            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #_frame_long_edge_f242_FRAMESIZE
                DO      _frame_long_edge_f242_STKGUARD
                BCC     _frame_long_edge_f242_stkovf
                CMP     _fcc_stkfloor
                BCS     _frame_long_edge_f242_stkok
_frame_long_edge_f242_stkovf       JMP     _fcc_stkoflow
                FIN
_frame_long_edge_f242_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #3
                STA     1,S   ; fccstk d=0 b=1
                LDA     #0
                STA     253,S   ; fccstk d=0 b=253
                TAY
                LDA     #0
                STA     255,S   ; fccstk d=0 b=255
                TYA
                STZ     _fcc_tmp_b
                TSC
                CLC
                ADC     #257
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     _fcc_tmp_b
                STA     [_fcc_fp]
                LDA     #0
                LDY     #2
                STA     [_fcc_fp],Y
                STZ     _fcc_tmp_b
                TSC
                CLC
                ADC     #261
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     _fcc_tmp_b
                STA     [_fcc_fp]
                LDA     #0
                LDY     #2
                STA     [_fcc_fp],Y
                STZ     _fcc_tmp_b
                TSC
                CLC
                ADC     #265
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     _fcc_tmp_b
                STA     [_fcc_fp]
                LDA     #0
                LDY     #2
                STA     [_fcc_fp],Y
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$86A0
                STA     _fcc_tmp_b
                TSC
                CLC
                ADC     #269
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     _fcc_tmp_b
                STA     [_fcc_fp]
                LDA     _fcc_long_hi
                LDY     #2
                STA     [_fcc_fp],Y
                LDA     #2
                STA     _fcc_tmp_b
                TSC
                CLC
                ADC     #273
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     _fcc_tmp_b
                STA     [_fcc_fp]
                LDA     #0
                LDY     #2
                STA     [_fcc_fp],Y
                LDA     #3
                STA     _fcc_tmp_b
                TSC
                CLC
                ADC     #277
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     _fcc_tmp_b
                STA     [_fcc_fp]
                LDA     #0
                LDY     #2
                STA     [_fcc_fp],Y
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$1170
                STA     3,S   ; fccstk d=0 b=3
                LDA     _fcc_long_hi
                STA     5,S   ; fccstk d=0 b=5
                LDA     #5
                STA     _fcc_tmp_b
                STA     7,S   ; fccstk d=0 b=7
                LDA     _fcc_tmp_b
                JSR     _fcc_long_from_int
                LDA     _fcc_long_hi
                STA     9,S   ; fccstk d=0 b=9
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #252
                PHA
                LDA     #1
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
                LDA     #$0001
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
                ADC     #252
                PHA
                LDA     #2
                ASL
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
                ADC     #252
                PHA
                LDA     #1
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
                CLC
                ADC     #1
                BCC     _frame_long_edge_L4
                INC     _fcc_long_hi
_frame_long_edge_L4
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
                ADC     #268
                PHA
                LDA     #1
                ASL
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     1,S
                TAX
                STX     _fcc_ptr
                STZ     _fcc_ptr+2
                LDA     [_fcc_ptr]
                PHA
                LDA     _fcc_ptr
                INC
                INC
                STA     _fcc_ptr
                LDA     [_fcc_ptr]
                STA     _fcc_long_hi
                PLA
                PEI     _fcc_long_hi
                PHA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #268
                PHA
                LDA     #0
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
                CLC
                ADC     #2
                STA     _fcc_ptr
                LDA     [_fcc_ptr]
                STA     _fcc_long_hi
                LDA     _fcc_long_b_lo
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
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                INC
                INC
                CLC
                ADC     #4
                STA     _fcc_fpr0
                LDA     #1
                JSR     _fcc_long_from_int
                STA     _fcc_long_b_lo
                LDA     _fcc_long_hi
                STA     _fcc_long_b_hi
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_long_hi
                LDA     [_fcc_fpr0]
                JSR     _fcc_long_add
                STA     [_fcc_fpr0]
                TAX
                LDA     _fcc_long_hi
                LDY     #2
                STA     [_fcc_fpr0],Y
                TXA
                LDA     #242
                PHA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #10
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL _frame_long_edge_touch
                PLY
                PLY
                PLY
                CLC
                ADC     1,S   ; fccstk d=0 b=1
                PHA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #252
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
                PEI     _fcc_long_hi
                PHA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #252
                PHA
                LDA     #1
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
                CLC
                ADC     #2
                STA     _fcc_ptr
                LDA     [_fcc_ptr]
                STA     _fcc_long_hi
                LDA     _fcc_long_b_lo
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_sub
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                JSR     _fcc_long_from_int
                PEI     _fcc_long_hi
                PHA
                LDA     _fcc_long_b_lo
                LDX     _fcc_long_b_hi
                STX     _fcc_long_hi
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                PEI     _fcc_long_hi
                PHA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #252
                PHA
                LDA     #0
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
                CLC
                ADC     #2
                STA     _fcc_ptr
                LDA     [_fcc_ptr]
                STA     _fcc_long_hi
                LDA     _fcc_long_b_lo
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                PEI     _fcc_long_hi
                PHA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #268
                PHA
                LDA     #1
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
                SEC
                SBC     #34466
                TAX
                LDA     _fcc_long_hi
                SBC     #1
                STA     _fcc_long_hi
                TXA
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                PEI     _fcc_long_hi
                PHA
                LDA     9,S   ; fccstk d=4 b=5
                STA     _fcc_long_hi
                LDA     7,S   ; fccstk d=4 b=3
                SEC
                SBC     #4464
                TAX
                LDA     _fcc_long_hi
                SBC     #1
                STA     _fcc_long_hi
                TXA
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                PEI     _fcc_long_hi
                PHA
                LDA     13,S   ; fccstk d=4 b=9
                STA     _fcc_long_hi
                LDA     11,S   ; fccstk d=4 b=7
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
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #252
                PHA
                LDA     #1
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
                CLC
                ADC     #2
                STA     _fcc_ptr
                LDA     [_fcc_ptr]
                STA     _fcc_long_hi
                LDA     _fcc_long_b_lo
                LDX     #1
                STX     _fcc_long_b_lo
                LDX     #1
                STX     _fcc_long_b_hi
                JSR     _fcc_long_eq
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
                JSR     _fcc_long_add
                TAY
                TSC
                CLC
                ADC     #_frame_long_edge_f242_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_frame_long_edge_f242_FRAMESIZE   EQU     280
_frame_long_edge_f242_STKGUARD    EQU     1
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
                FGX2_FARCALL _frame_long_edge_f234
                PEI     _fcc_long_hi
                PHA
                FGX2_FARCALL _frame_long_edge_f236
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                PEI     _fcc_long_hi
                PHA
                FGX2_FARCALL _frame_long_edge_f238
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                PEI     _fcc_long_hi
                PHA
                FGX2_FARCALL _frame_long_edge_f240
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                PEI     _fcc_long_hi
                PHA
                FGX2_FARCALL _frame_long_edge_f242
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     1,S   ; fccstk d=0 b=1
                TAY
                LDA     _fcc_long_hi
                STA     3,S   ; fccstk d=0 b=3
                TYA
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_long_hi
                LDA     1,S   ; fccstk d=0 b=1
                LDX     #70
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _frame_long_edge_L5
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _frame_long_edge_L5
                LDA     #42
                BRA     _frame_long_edge_L6
_frame_long_edge_L5
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_long_hi
                LDA     1,S   ; fccstk d=0 b=1
_frame_long_edge_L6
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
                FGX2_RELOC_COUNT 18
