                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from decl_shapes2.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT twice
twice            ENT
                PEI     _fcc_fb
                TSC
                DO      twice_STKGUARD
                BCC     twice_stkovf
                CMP     _fcc_stkfloor
                BCS     twice_stkok
twice_stkovf       JMP     _fcc_stkoflow
                FIN
twice_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+twice_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+twice_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+twice_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                ASL
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
twice_FRAMESIZE   EQU     0
twice_STKGUARD    EQU     0
                FGX2_EXPORT thrice
thrice            ENT
                PEI     _fcc_fb
                TSC
                DO      thrice_STKGUARD
                BCC     thrice_stkovf
                CMP     _fcc_stkfloor
                BCS     thrice_stkok
thrice_stkovf       JMP     _fcc_stkoflow
                FIN
thrice_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+thrice_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+thrice_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+thrice_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
thrice_FRAMESIZE   EQU     0
thrice_STKGUARD    EQU     0
                FGX2_EXPORT copy
copy            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #copy_FRAMESIZE
                DO      copy_STKGUARD
                BCC     copy_stkovf
                CMP     _fcc_stkfloor
                BCS     copy_stkok
copy_stkovf       JMP     _fcc_stkoflow
                FIN
copy_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      10+copy_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+copy_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+copy_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                STA     _fcc_img1
                DO      12+copy_FRAMESIZE/256
                TSC
                CLC
                ADC     #12+copy_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     12+copy_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                FIN
                STA     _fcc_img2
                LDA     #0
                STA     _fcc_img0
_decl_shapes2_L0
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                DO      8+copy_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+copy_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+copy_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_fpr0+2
                DO      6+copy_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+copy_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+copy_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_fpr0
                INC
                DO      6+copy_FRAMESIZE/256
                PHA
                TSC
                CLC
                ADC     #8+copy_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                PLA
                STA     [_fcc_fp]
                ELSE
                STA     6+copy_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                LDA     [_fcc_img1]
                INC     _fcc_img1
                AND     #$00FF
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                AND     #$00FF
                CMP     #0
                BEQ     _decl_shapes2_L1
                INC     _fcc_img0
                BRA     _decl_shapes2_L0
_decl_shapes2_L1
                LDA     _fcc_img0
                TAY
                TSC
                CLC
                ADC     #copy_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
copy_FRAMESIZE   EQU     2
copy_STKGUARD    EQU     0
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
                LDA     #0
                STA     1,S   ; fccstk d=0 b=1
                LDA     _decl_shapes2_FA2+2
                STA     _fcc_ptr+2
                LDA     _decl_shapes2_FA2
                STA     sc+2
                TAY
                LDA     _fcc_ptr+2
                STA     sc+4
                TYA
                LDA     _decl_shapes2_FA3+2
                STA     _fcc_ptr+2
                LDA     _decl_shapes2_FA3
                STA     sc+6
                TAY
                LDA     _fcc_ptr+2
                STA     sc+8
                TYA
                LDA     #9
                STA     sc+10
                PEA     4
                LDA     sc+4
                STA     _fcc_fpr0+2
                LDA     sc+2
                STA     _fcc_fpr0
                PHK
                PEA     _decl_shapes2_L5-1
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                PHA
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                DEC
                PHA
                RTL
_decl_shapes2_L5
                PLY
                TAX
                CMP     #8
                BNE     _decl_shapes2_L4
                PEA     4
                LDA     sc+8
                STA     _fcc_fpr0+2
                LDA     sc+6
                STA     _fcc_fpr0
                PHK
                PEA     _decl_shapes2_L6-1
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                PHA
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                DEC
                PHA
                RTL
_decl_shapes2_L6
                PLY
                CMP     #12
                BNE     _decl_shapes2_L4
                LDA     sc+10
                CMP     #9
                BNE     _decl_shapes2_L4
                LDA     sc+0
                BNE     _decl_shapes2_L4
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #8
                STA     1,S   ; fccstk d=0 b=1
_decl_shapes2_L4
                LDA     #1
                ASL
                ASL
                ASL
                PHA
                LDA     #1
                ASL
                ASL
                CLC
                ADC     1,S
                STA     1,S
                PLA
                TAX
                SEP     #$20
                MX      %10
                LDA:    _decl_shapes2_bv+2,X
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA:    _decl_shapes2_bv,X
                STA     _fcc_fpr0
                LDA     #0
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                TAX
                CMP     #121
                BEQ     *+5
                BRL     _decl_shapes2_L7
                LDA     #0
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
                TAX
                SEP     #$20
                MX      %10
                LDA:    _decl_shapes2_bv+2,X
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA:    _decl_shapes2_bv,X
                STA     _fcc_fpr0
                LDA     #0
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                TAX
                CMP     #48
                BNE     _decl_shapes2_L7
                LDA     #2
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
                TAX
                SEP     #$20
                MX      %10
                LDA:    _decl_shapes2_bv+2,X
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA:    _decl_shapes2_bv,X
                STA     _fcc_fpr0
                LDA     #0
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                TAX
                CMP     #120
                BNE     _decl_shapes2_L7
                LDA     #2
                ASL
                ASL
                ASL
                PHA
                LDA     #1
                ASL
                ASL
                CLC
                ADC     1,S
                STA     1,S
                PLA
                TAX
                SEP     #$20
                MX      %10
                LDA:    _decl_shapes2_bv+2,X
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA:    _decl_shapes2_bv,X
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BNE     _decl_shapes2_L7
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #8
                STA     1,S   ; fccstk d=0 b=1
_decl_shapes2_L7
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_decl_shapes2_S5
                PEI     _fcc_fpr0+2
                PHA
                LDA     #2
                ASL
                ASL
                ASL
                INC
                INC
                ASL
                PHA
                LDA     #1
                ASL
                INC
                ASL
                CLC
                ADC     1,S
                STA     1,S
                PLA
                STA     _fcc_tmp_b
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA     #mi
                CLC
                ADC     _fcc_tmp_b
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL copy
                PLY
                PLY
                PLY
                PLY
                CMP     #3
                BEQ     *+5
                BRL     _decl_shapes2_L8
                LDA     #2
                ASL
                ASL
                ASL
                INC
                INC
                ASL
                PHA
                LDA     #1
                ASL
                INC
                ASL
                CLC
                ADC     1,S
                STA     1,S
                LDA     #2
                CLC
                ADC     1,S
                STA     1,S
                PLA
                TAX
                LDA:    mi,X
                AND     #$00FF
                CMP     #99
                BEQ     *+5
                BRL     _decl_shapes2_L8
                LDA     #2
                ASL
                ASL
                ASL
                INC
                INC
                ASL
                PHA
                LDA     #1
                ASL
                INC
                ASL
                CLC
                ADC     1,S
                STA     1,S
                LDA     #0
                CLC
                ADC     1,S
                STA     1,S
                PLA
                CLC
                ADC     #mi
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #0
                ASL
                ASL
                ASL
                CLC
                ADC     #0
                ASL
                PHA
                LDA     #0
                ASL
                CLC
                ADC     #0
                ASL
                CLC
                ADC     1,S
                STA     1,S
                LDA     #0
                CLC
                ADC     1,S
                STA     1,S
                PLA
                CLC
                ADC     #mi
                STA     _fcc_fpr1
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #2
                ASL
                ASL
                ASL
                INC
                INC
                ASL
                CLC
                ADC     _fcc_fpr1
                STA     _fcc_fpr1
                LDA     #1
                ASL
                INC
                ASL
                CLC
                ADC     _fcc_fpr1
                STA     _fcc_fpr1
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BNE     _decl_shapes2_L8
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BNE     _decl_shapes2_L8
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #8
                STA     1,S   ; fccstk d=0 b=1
_decl_shapes2_L8
                LDA     #3
                ASL
                ASL
                ASL
                CLC
                ADC     #3
                ASL
                PHA
                LDA     #0
                ASL
                CLC
                ADC     #0
                ASL
                CLC
                ADC     1,S
                STA     1,S
                PLA
                STA     _fcc_tmp_b
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA     #mi
                CLC
                ADC     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     5,S   ; fccstk d=0 b=5
                LDA     _fcc_fpr0
                STA     3,S   ; fccstk d=0 b=3
                LDA     3,S   ; fccstk d=0 b=3
                PHA
                LDA     #5
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                TAY
                LDA     5,S   ; fccstk d=0 b=5
                STA     _fcc_ptr+2
                TYA
                TAY
                LDA     _fcc_ptr+2
                PHA
                TYA
                PHA
                LDA     #122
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
                LDA     #3
                ASL
                ASL
                ASL
                CLC
                ADC     #3
                ASL
                PHA
                LDA     #0
                ASL
                CLC
                ADC     #0
                ASL
                CLC
                ADC     1,S
                STA     1,S
                LDA     #5
                CLC
                ADC     1,S
                STA     1,S
                PLA
                TAX
                LDA:    mi,X
                AND     #$00FF
                CMP     #122
                BNE     _decl_shapes2_L9
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #6
                STA     1,S   ; fccstk d=0 b=1
_decl_shapes2_L9
                LDA     #1
                ASL
                ASL
                INC
                ASL
                ASL
                ASL
                PHA
                LDA     #2
                ASL
                ASL
                INC
                INC
                ASL
                CLC
                ADC     1,S
                STA     1,S
                PLA
                STA     _fcc_tmp_b
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA     #lc
                CLC
                ADC     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     9,S   ; fccstk d=0 b=9
                LDA     _fcc_fpr0
                STA     7,S   ; fccstk d=0 b=7
                LDA     7,S   ; fccstk d=0 b=7
                PHA
                LDA     #3
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                TAY
                LDA     9,S   ; fccstk d=0 b=9
                STA     _fcc_ptr+2
                TYA
                TAY
                LDA     _fcc_ptr+2
                PHA
                TYA
                PHA
                LDA     #77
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
                LDA     #1
                ASL
                ASL
                INC
                ASL
                ASL
                ASL
                PHA
                LDA     #2
                ASL
                ASL
                INC
                INC
                ASL
                CLC
                ADC     1,S
                STA     1,S
                LDA     #3
                ASL
                CLC
                ADC     1,S
                STA     1,S
                PLA
                TAX
                LDA:    lc,X
                TAX
                CMP     #77
                BNE     _decl_shapes2_L10
                LDA     9,S   ; fccstk d=0 b=9
                STA     _fcc_fpr0+2
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_fpr0
                LDA     #1
                ASL
                ASL
                INC
                ASL
                ASL
                ASL
                PHA
                LDA     #2
                ASL
                ASL
                INC
                INC
                ASL
                CLC
                ADC     1,S
                STA     1,S
                LDA     #0
                ASL
                CLC
                ADC     1,S
                STA     1,S
                PLA
                CLC
                ADC     #lc
                STA     _fcc_fpr1
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BNE     _decl_shapes2_L10
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BNE     _decl_shapes2_L10
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #6
                STA     1,S   ; fccstk d=0 b=1
_decl_shapes2_L10
                LDA     #2
                ASL
                ASL
                INC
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
                LDA     #lc
                CLC
                ADC     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     #2
                ASL
                ASL
                INC
                INC
                ASL
                ASL
                ASL
                PHA
                LDA     #0
                ASL
                ASL
                CLC
                ADC     #0
                ASL
                CLC
                ADC     1,S
                STA     1,S
                LDA     #0
                ASL
                CLC
                ADC     1,S
                STA     1,S
                PLA
                CLC
                ADC     #lc
                STA     _fcc_fpr1
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BNE     _decl_shapes2_L11
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BNE     _decl_shapes2_L11
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #6
                STA     1,S   ; fccstk d=0 b=1
_decl_shapes2_L11
                LDA     1,S   ; fccstk d=0 b=1
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     10
main_STKGUARD    EQU     1
                FGX2_RELOC_COUNT 6
