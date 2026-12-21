                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from array_typedefs.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT dim
dim            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #dim_FRAMESIZE
                DO      dim_STKGUARD
                BCC     dim_stkovf
                CMP     _fcc_stkfloor
                BCS     dim_stkok
dim_stkovf       JMP     _fcc_stkoflow
                FIN
dim_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      10+dim_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+dim_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+dim_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                STA     _fcc_img1
                DO      6+dim_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+dim_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+dim_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_img2
                DO      8+dim_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+dim_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+dim_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_img3
                LDA     #0
                STA     _fcc_img0
_array_typedefs_L0
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img0
                TAX
                SEC
                SBC     #8
                BVC     _array_typedefs_L3
                EOR     #$8000
_array_typedefs_L3
                BPL     _array_typedefs_L2
                LDA     _fcc_img3
                STA     _fcc_fpr0+2
                LDA     _fcc_img2
                STA     _fcc_fpr0
                LDA     _fcc_img0
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                INC
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                SEC
                SBC     _fcc_img1
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
_array_typedefs_L1
                INC     _fcc_img0
                BRA     _array_typedefs_L0
_array_typedefs_L2
                LDA     _fcc_img3
                STA     _fcc_fpr0+2
                LDA     _fcc_img2
                CLC
                ADC     #4
                INC
                INC
                STA     _fcc_fpr0
                LDA     #99
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                TAY
                TSC
                CLC
                ADC     #dim_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
dim_FRAMESIZE   EQU     2
dim_STKGUARD    EQU     0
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
                LDA     #0
                STA     1,S   ; fccstk d=0 b=1
                LDA     #0
                STA     _fcc_img18
_array_typedefs_L4
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img18
                TAX
                SEC
                SBC     #4
                BVC     _array_typedefs_L7
                EOR     #$8000
_array_typedefs_L7
                BPL     _array_typedefs_L6
                LDA     #0
                STA     _fcc_img19
_array_typedefs_L8
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img19
                TAX
                SEC
                SBC     #8
                BVC     _array_typedefs_L11
                EOR     #$8000
_array_typedefs_L11
                BPL     _array_typedefs_L10
                LDA     _fcc_img18
                ASL
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     #palettes
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_img19
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_img18
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                LDA     _fcc_img18
                ASL
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     #palettes
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_img19
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                INC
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
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
_array_typedefs_L9
                INC     _fcc_img19
                BRA     _array_typedefs_L8
_array_typedefs_L10
_array_typedefs_L5
                INC     _fcc_img18
                BRL     _array_typedefs_L4
_array_typedefs_L6
                LDA     #2
                ASL
                ASL
                CLC
                ADC     #colors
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
                LDA     #palettes+116
                STA     _fcc_fpr1
                PLA
                LDY     #2
_array_typedefs_L12
                LDA     [_fcc_fpr1],Y
                STA     [_fcc_fpr0],Y
                DEY
                DEY
                BPL     _array_typedefs_L12
                LDA     [_fcc_fpr0]
                AND     #$00FF
                TAX
                CMP     #3
                BNE     _array_typedefs_L13
                LDY     #1
                LDA     [_fcc_fpr0],Y
                AND     #$00FF
                TAX
                CMP     #35
                BNE     _array_typedefs_L13
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #5
                STA     1,S   ; fccstk d=0 b=1
_array_typedefs_L13
                PEA     32
                LDA     #1
                ASL
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     #palettes
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #colors
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL memcpy
                TSC
                CLC
                ADC     #10
                TCS
                LDA     #7
                ASL
                ASL
                CLC
                ADC     #colors
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDY     #1
                LDA     [_fcc_fpr0],Y
                AND     #$00FF
                TAX
                CMP     #17
                BNE     _array_typedefs_L14
                LDA     #0
                ASL
                ASL
                CLC
                ADC     #colors
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     [_fcc_fpr0]
                AND     #$00FF
                TAX
                CMP     #1
                BNE     _array_typedefs_L14
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #5
                STA     1,S   ; fccstk d=0 b=1
_array_typedefs_L14
                LDA     #2
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #colors
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL dim
                PLY
                PLY
                PLY
                LDA     #7
                ASL
                ASL
                CLC
                ADC     #colors
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDY     #1
                LDA     [_fcc_fpr0],Y
                AND     #$00FF
                TAX
                CMP     #15
                BNE     _array_typedefs_L15
                LDA     #1
                ASL
                ASL
                CLC
                ADC     #colors
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDY     #2
                LDA     [_fcc_fpr0],Y
                AND     #$00FF
                TAX
                CMP     #99
                BNE     _array_typedefs_L15
                LDA     #1
                ASL
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     #palettes
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0
                CLC
                ADC     #28
                INC
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                TAX
                CMP     #17
                BNE     _array_typedefs_L15
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #5
                STA     1,S   ; fccstk d=0 b=1
_array_typedefs_L15
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #md+58
                STA     _fcc_fpr0
                PLA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #cell+1
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr1
                STA     [_fcc_fpr0]
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr1+2
                LDY     #2
                STA     [_fcc_fpr0],Y
                REP     #$20
                MX      %00
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #md+14
                STA     _fcc_fpr0
                PLA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #cell
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr1
                STA     [_fcc_fpr0]
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr1+2
                LDY     #2
                STA     [_fcc_fpr0],Y
                REP     #$20
                MX      %00
                LDA     #1
                ASL
                ASL
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #md+14
                STA     _fcc_fpr0
                PLA
                STA     _fcc_tmp_b
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img17
                LDA     _fcc_fpr0
                STA     _fcc_img16
                LDA     _fcc_img17
                STA     _fcc_ptr+2
                LDA     _fcc_img16
                PHA
                LDA     #1
                ASL
                ASL
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDY     #2
                LDA     [_fcc_ptr],Y
                AND     #$00FF
                STA     _fcc_fpr0+2
                LDA     [_fcc_ptr]
                STA     _fcc_fpr0
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #cell
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BNE     _array_typedefs_L16
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BNE     _array_typedefs_L16
                LDA     md+60
                STA     _fcc_fpr0+2
                LDA     md+58
                STA     _fcc_fpr0
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #cell+1
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BNE     _array_typedefs_L16
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BNE     _array_typedefs_L16
                LDA     md+62
                CMP     #0
                BNE     _array_typedefs_L16
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #5
                STA     1,S   ; fccstk d=0 b=1
_array_typedefs_L16
                LDA     #0
                STA     _fcc_img18
_array_typedefs_L17
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img18
                TAX
                SEC
                SBC     #3
                BVC     _array_typedefs_L20
                EOR     #$8000
_array_typedefs_L20
                BPL     _array_typedefs_L19
                LDA     #0
                STA     _fcc_img19
_array_typedefs_L21
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img19
                TAX
                SEC
                SBC     #6
                BVC     _array_typedefs_L24
                EOR     #$8000
_array_typedefs_L24
                BPL     _array_typedefs_L23
                LDA     #items
                PHA
                LDA     _fcc_img18
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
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
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_img19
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
_array_typedefs_L22
                INC     _fcc_img19
                BRA     _array_typedefs_L21
_array_typedefs_L23
_array_typedefs_L18
                INC     _fcc_img18
                BRA     _array_typedefs_L17
_array_typedefs_L19
                LDA     #2
                ASL
                INC
                INC
                ASL
                PHA
                LDA     #5
                CLC
                ADC     1,S
                STA     1,S
                PLA
                TAX
                LDA:    items,X
                AND     #$00FF
                CMP     #17
                BNE     _array_typedefs_L25
                LDA     #1
                ASL
                INC
                ASL
                PHA
                LDA     #0
                CLC
                ADC     1,S
                STA     1,S
                PLA
                TAX
                LDA:    items,X
                AND     #$00FF
                CMP     #6
                BNE     _array_typedefs_L25
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #5
                STA     1,S   ; fccstk d=0 b=1
_array_typedefs_L25
                LDA     #32
                TAX
                CMP     #32
                BNE     _array_typedefs_L26
                LDA     #128
                TAX
                CMP     #128
                BNE     _array_typedefs_L26
                LDA     #60
                TAX
                CMP     #60
                BNE     _array_typedefs_L26
                LDA     #18
                TAX
                CMP     #18
                BNE     _array_typedefs_L26
                PEA     60
                PLA
                CMP     #60
                BNE     _array_typedefs_L26
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #17
                STA     1,S   ; fccstk d=0 b=1
_array_typedefs_L26
                LDA     1,S   ; fccstk d=0 b=1
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-8
                TCS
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
main_FRAMESIZE   EQU     18
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 5
