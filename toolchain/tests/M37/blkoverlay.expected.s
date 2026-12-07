                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from blkoverlay.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT bo_sum
bo_sum            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #bo_sum_FRAMESIZE
                DO      bo_sum_STKGUARD
                BCC     bo_sum_stkovf
                CMP     _fcc_stkfloor
                BCS     bo_sum_stkok
bo_sum_stkovf       JMP     _fcc_stkoflow
                FIN
bo_sum_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      10+bo_sum_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+bo_sum_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+bo_sum_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                STA     _fcc_img1
                DO      6+bo_sum_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+bo_sum_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+bo_sum_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_img2
                DO      8+bo_sum_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+bo_sum_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+bo_sum_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_img3
                LDA     #0
                STA     _fcc_img0
_blkoverlay_L0
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img1
                STA     _fcc_tmp_b
                DEC
                STA     _fcc_img1
                LDA     _fcc_tmp_b
                LDX     #0
                STA     _fcc_tmp_b
                TXA
                SEC
                SBC     _fcc_tmp_b
                BVC     _blkoverlay_L2
                EOR     #$8000
_blkoverlay_L2
                BPL     _blkoverlay_L1
                LDA     _fcc_img0
                PHA
                LDA     [_fcc_img2]
                INC     _fcc_img2
                AND     #$00FF
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     _fcc_img0
                BRA     _blkoverlay_L0
_blkoverlay_L1
                LDA     _fcc_img0
                TAY
                TSC
                CLC
                ADC     #bo_sum_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
bo_sum_FRAMESIZE   EQU     2
bo_sum_STKGUARD    EQU     0
                FGX2_EXPORT bo_pick
bo_pick            ENT
                PEI     _fcc_fb
                PEI     _fcc_img16
                TSC
                SEC
                SBC     #bo_pick_FRAMESIZE-2
                DO      bo_pick_STKGUARD
                BCC     bo_pick_stkovf
                CMP     _fcc_stkfloor
                BCS     bo_pick_stkok
bo_pick_stkovf       JMP     _fcc_stkoflow
                FIN
bo_pick_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+bo_pick_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+bo_pick_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+bo_pick_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     1,S   ; fccstk d=0 b=1
                CMP     #0
                BEQ     _blkoverlay_L4
                CMP     #1
                BNE     *+5
                BRL     _blkoverlay_L5
                CMP     #2
                BNE     *+5
                BRL     _blkoverlay_L6
                CMP     #3
                BNE     *+5
                BRL     _blkoverlay_L7
                CMP     #4
                BNE     *+5
                BRL     _blkoverlay_L8
                CMP     #5
                BNE     *+5
                BRL     _blkoverlay_L9
                CMP     #6
                BNE     *+5
                BRL     _blkoverlay_L10
                BRL     _blkoverlay_L11
_blkoverlay_L4
                LDA     #0
                STA     _fcc_img16
_blkoverlay_L12
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                TAX
                SEC
                SBC     #2048
                BVC     _blkoverlay_L15
                EOR     #$8000
_blkoverlay_L15
                BPL     _blkoverlay_L14
                SEP     #$20
                MX      %10
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                CLC
                ADC     #4
                PHA
                LDA     _fcc_img16
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #1
                TAY
                LDA     1,S
                STA     _fcc_ptr
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
                TYA
                SEP     #$20
                MX      %10
                STA     [_fcc_ptr]
                REP     #$20
                MX      %00
                PLA
_blkoverlay_L13
                INC     _fcc_img16
                BRA     _blkoverlay_L12
_blkoverlay_L14
                LDA     #2048
                PHA
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                CLC
                ADC     #4
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL bo_sum
                PLY
                PLY
                PLY
                TAX
                LDA     #2048
                STA     _fcc_tmp_b
                TXA
                JSR     _fcc_eq16
                TAY
                TSC
                CLC
                ADC     #bo_pick_FRAMESIZE-2
                TCS
                BRL     bo_pick_bandx
_blkoverlay_L5
                LDA     #0
                STA     _fcc_img16
_blkoverlay_L16
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                TAX
                SEC
                SBC     #2048
                BVC     _blkoverlay_L19
                EOR     #$8000
_blkoverlay_L19
                BPL     _blkoverlay_L18
                SEP     #$20
                MX      %10
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                CLC
                ADC     #4
                PHA
                LDA     _fcc_img16
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #2
                TAY
                LDA     1,S
                STA     _fcc_ptr
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
                TYA
                SEP     #$20
                MX      %10
                STA     [_fcc_ptr]
                REP     #$20
                MX      %00
                PLA
_blkoverlay_L17
                INC     _fcc_img16
                BRA     _blkoverlay_L16
_blkoverlay_L18
                LDA     #2048
                PHA
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                CLC
                ADC     #4
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL bo_sum
                PLY
                PLY
                PLY
                TAX
                LDA     #4096
                STA     _fcc_tmp_b
                TXA
                JSR     _fcc_eq16
                TAY
                TSC
                CLC
                ADC     #bo_pick_FRAMESIZE-2
                TCS
                BRL     bo_pick_bandx
_blkoverlay_L6
                SEP     #$20
                MX      %10
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                CLC
                ADC     #4
                PHA
                LDA     #0
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #3
                TAY
                LDA     1,S
                STA     _fcc_ptr
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
                TYA
                SEP     #$20
                MX      %10
                STA     [_fcc_ptr]
                REP     #$20
                MX      %00
                PLA
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                CLC
                ADC     #4
                PHA
                LDA     #0
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                TAX
                LDA     #3
                STA     _fcc_tmp_b
                TXA
                JSR     _fcc_eq16
                TAY
                TSC
                CLC
                ADC     #bo_pick_FRAMESIZE-2
                TCS
                BRL     bo_pick_bandx
_blkoverlay_L7
                SEP     #$20
                MX      %10
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                CLC
                ADC     #4
                PHA
                LDA     #2047
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #4
                TAY
                LDA     1,S
                STA     _fcc_ptr
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
                TYA
                SEP     #$20
                MX      %10
                STA     [_fcc_ptr]
                REP     #$20
                MX      %00
                PLA
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                CLC
                ADC     #4
                PHA
                LDA     #2047
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                TAX
                LDA     #4
                STA     _fcc_tmp_b
                TXA
                JSR     _fcc_eq16
                TAY
                TSC
                CLC
                ADC     #bo_pick_FRAMESIZE-2
                TCS
                BRL     bo_pick_bandx
_blkoverlay_L8
                SEP     #$20
                MX      %10
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                CLC
                ADC     #4
                PHA
                LDA     #0
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #5
                TAY
                LDA     1,S
                STA     _fcc_ptr
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
                TYA
                SEP     #$20
                MX      %10
                STA     [_fcc_ptr]
                REP     #$20
                MX      %00
                PLA
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                CLC
                ADC     #4
                PHA
                LDA     #0
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                TAX
                LDA     #5
                STA     _fcc_tmp_b
                TXA
                JSR     _fcc_eq16
                TAY
                TSC
                CLC
                ADC     #bo_pick_FRAMESIZE-2
                TCS
                BRL     bo_pick_bandx
_blkoverlay_L9
                SEP     #$20
                MX      %10
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                CLC
                ADC     #4
                PHA
                LDA     #0
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #6
                TAY
                LDA     1,S
                STA     _fcc_ptr
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
                TYA
                SEP     #$20
                MX      %10
                STA     [_fcc_ptr]
                REP     #$20
                MX      %00
                PLA
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                CLC
                ADC     #4
                PHA
                LDA     #0
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                TAX
                LDA     #6
                STA     _fcc_tmp_b
                TXA
                JSR     _fcc_eq16
                TAY
                TSC
                CLC
                ADC     #bo_pick_FRAMESIZE-2
                TCS
                BRL     bo_pick_bandx
_blkoverlay_L10
                SEP     #$20
                MX      %10
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                CLC
                ADC     #4
                PHA
                LDA     #0
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #7
                TAY
                LDA     1,S
                STA     _fcc_ptr
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
                TYA
                SEP     #$20
                MX      %10
                STA     [_fcc_ptr]
                REP     #$20
                MX      %00
                PLA
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                CLC
                ADC     #4
                PHA
                LDA     #0
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                TAX
                LDA     #7
                STA     _fcc_tmp_b
                TXA
                JSR     _fcc_eq16
                TAY
                TSC
                CLC
                ADC     #bo_pick_FRAMESIZE-2
                TCS
                BRA     bo_pick_bandx
_blkoverlay_L11
                SEP     #$20
                MX      %10
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                CLC
                ADC     #4
                PHA
                LDA     #0
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #8
                TAY
                LDA     1,S
                STA     _fcc_ptr
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
                TYA
                SEP     #$20
                MX      %10
                STA     [_fcc_ptr]
                REP     #$20
                MX      %00
                PLA
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                CLC
                ADC     #4
                PHA
                LDA     #0
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                TAX
                LDA     #8
                STA     _fcc_tmp_b
                TXA
                JSR     _fcc_eq16
                TAY
                TSC
                CLC
                ADC     #bo_pick_FRAMESIZE-2
                TCS
                BRA     bo_pick_bandx
_blkoverlay_L3
                LDA     #0
                TAY
                TSC
                CLC
                ADC     #bo_pick_FRAMESIZE-2
                TCS
bo_pick_bandx
                PLA
                STA     _fcc_img16
                PLA
                STA     _fcc_fb
                TYA
                RTL
bo_pick_FRAMESIZE   EQU     2054
bo_pick_STKGUARD    EQU     1
                FGX2_EXPORT bo_nest
bo_nest            ENT
                PEI     _fcc_fb
                PEI     _fcc_img16
                TSC
                SEC
                SBC     #bo_nest_FRAMESIZE-2
                DO      bo_nest_STKGUARD
                BCC     bo_nest_stkovf
                CMP     _fcc_stkfloor
                BCS     bo_nest_stkok
bo_nest_stkovf       JMP     _fcc_stkoflow
                FIN
bo_nest_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #0
                STA     3,S   ; fccstk d=0 b=3
                LDA     #0
                STA     _fcc_img16
_blkoverlay_L20
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                TAX
                SEC
                SBC     #64
                BVC     _blkoverlay_L23
                EOR     #$8000
_blkoverlay_L23
                BPL     _blkoverlay_L22
                SEP     #$20
                MX      %10
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                CLC
                ADC     #4
                PHA
                LDA     _fcc_img16
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #9
                TAY
                LDA     1,S
                STA     _fcc_ptr
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
                TYA
                SEP     #$20
                MX      %10
                STA     [_fcc_ptr]
                REP     #$20
                MX      %00
                PLA
_blkoverlay_L21
                INC     _fcc_img16
                BRA     _blkoverlay_L20
_blkoverlay_L22
                LDA     #0
                STA     _fcc_img16
_blkoverlay_L24
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                TAX
                SEC
                SBC     #64
                BVC     _blkoverlay_L27
                EOR     #$8000
_blkoverlay_L27
                BPL     _blkoverlay_L26
                SEP     #$20
                MX      %10
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                CLC
                ADC     #68
                PHA
                LDA     _fcc_img16
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #1
                TAY
                LDA     1,S
                STA     _fcc_ptr
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
                TYA
                SEP     #$20
                MX      %10
                STA     [_fcc_ptr]
                REP     #$20
                MX      %00
                PLA
_blkoverlay_L25
                INC     _fcc_img16
                BRA     _blkoverlay_L24
_blkoverlay_L26
                LDA     #64
                PHA
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                CLC
                ADC     #68
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL bo_sum
                PLY
                PLY
                PLY
                TAX
                LDA     #64
                STA     _fcc_tmp_b
                TXA
                JSR     _fcc_eq16
                STA     3,S   ; fccstk d=0 b=3
                LDA     #0
                STA     _fcc_img16
_blkoverlay_L28
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                TAX
                SEC
                SBC     #32
                BVC     _blkoverlay_L31
                EOR     #$8000
_blkoverlay_L31
                BPL     _blkoverlay_L30
                SEP     #$20
                MX      %10
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                CLC
                ADC     #68
                PHA
                LDA     _fcc_img16
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #2
                TAY
                LDA     1,S
                STA     _fcc_ptr
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
                TYA
                SEP     #$20
                MX      %10
                STA     [_fcc_ptr]
                REP     #$20
                MX      %00
                PLA
_blkoverlay_L29
                INC     _fcc_img16
                BRA     _blkoverlay_L28
_blkoverlay_L30
                LDA     3,S   ; fccstk d=0 b=3
                BEQ     _blkoverlay_L32
                LDA     #32
                PHA
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                CLC
                ADC     #68
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL bo_sum
                PLY
                PLY
                PLY
                TAX
                CMP     #64
                BNE     _blkoverlay_L32
                LDA     #1
                BRA     _blkoverlay_L33
_blkoverlay_L32
                LDA     #0
_blkoverlay_L33
                STA     3,S   ; fccstk d=0 b=3
                CMP     #0
                BEQ     _blkoverlay_L34
                LDA     #64
                PHA
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                CLC
                ADC     #4
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL bo_sum
                PLY
                PLY
                PLY
                TAX
                CMP     #576
                BNE     _blkoverlay_L34
                LDA     #1
                BRA     _blkoverlay_L35
_blkoverlay_L34
                LDA     #0
_blkoverlay_L35
                STA     3,S   ; fccstk d=0 b=3
                TAY
                TSC
                CLC
                ADC     #bo_nest_FRAMESIZE-2
                TCS
                PLA
                STA     _fcc_img16
                PLA
                STA     _fcc_fb
                TYA
                RTL
bo_nest_FRAMESIZE   EQU     134
bo_nest_STKGUARD    EQU     1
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
                LDA     #0
                STA     1,S   ; fccstk d=0 b=1
                LDA     #0
                STA     _fcc_img16
_blkoverlay_L36
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                TAX
                SEC
                SBC     #8
                BVC     _blkoverlay_L39
                EOR     #$8000
_blkoverlay_L39
                BPL     _blkoverlay_L38
                LDA     _fcc_img16
                PHA
                FGX2_FARCALL bo_pick
                PLY
                CMP     #0
                BNE     _blkoverlay_L40
                LDA     #1
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-2
                TCS
                BRA     main_bandx
_blkoverlay_L40
_blkoverlay_L37
                INC     _fcc_img16
                BRA     _blkoverlay_L36
_blkoverlay_L38
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #14
                STA     1,S   ; fccstk d=0 b=1
                FGX2_FARCALL bo_nest
                CMP     #0
                BEQ     _blkoverlay_L41
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #14
                STA     1,S   ; fccstk d=0 b=1
_blkoverlay_L41
                LDA     #1
                PHA
                FGX2_FARCALL bo_pick
                PLY
                CMP     #0
                BEQ     _blkoverlay_L42
                FGX2_FARCALL bo_nest
                CMP     #0
                BEQ     _blkoverlay_L42
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #14
                STA     1,S   ; fccstk d=0 b=1
_blkoverlay_L42
                LDA     1,S   ; fccstk d=0 b=1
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
main_FRAMESIZE   EQU     6
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 14
