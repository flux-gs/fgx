                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from structval.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT mk
mk            ENT
                PEI     _fcc_fb
                TSC
                DO      mk_STKGUARD
                BCC     mk_stkovf
                CMP     _fcc_stkfloor
                BCS     mk_stkok
mk_stkovf       JMP     _fcc_stkoflow
                FIN
mk_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_structval_g2
                STA     _fcc_fpr0
                PLA
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
mk_FRAMESIZE   EQU     0
mk_STKGUARD    EQU     0
                FGX2_EXPORT _structval_take
_structval_take            ENT
                PEI     _fcc_fb
                TSC
                DO      _structval_take_STKGUARD
                BCC     _structval_take_stkovf
                CMP     _fcc_stkfloor
                BCS     _structval_take_stkok
_structval_take_stkovf       JMP     _fcc_stkoflow
                FIN
_structval_take_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+_structval_take_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+_structval_take_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+_structval_take_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                PHA
                DO      14+_structval_take_FRAMESIZE/256
                TSC
                CLC
                ADC     #14+_structval_take_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     14+_structval_take_FRAMESIZE,S   ; fccstk d=2 b=12 fs
                FIN
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BNE     _structval_L0
                DO      8+_structval_take_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+_structval_take_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+_structval_take_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                PHA
                DO      16+_structval_take_FRAMESIZE/256
                TSC
                CLC
                ADC     #16+_structval_take_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     16+_structval_take_FRAMESIZE,S   ; fccstk d=2 b=14 fs
                FIN
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BNE     _structval_L0
                DO      10+_structval_take_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+_structval_take_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+_structval_take_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                PHA
                DO      18+_structval_take_FRAMESIZE/256
                TSC
                CLC
                ADC     #18+_structval_take_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     18+_structval_take_FRAMESIZE,S   ; fccstk d=2 b=16 fs
                FIN
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BNE     _structval_L0
                LDA     #1
                BRA     _structval_L1
_structval_L0
                LDA     #0
_structval_L1
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_structval_take_FRAMESIZE   EQU     0
_structval_take_STKGUARD    EQU     0
                FGX2_EXPORT _structval_same
_structval_same            ENT
                PEI     _fcc_fb
                TSC
                DO      _structval_same_STKGUARD
                BCC     _structval_same_stkovf
                CMP     _fcc_stkfloor
                BCS     _structval_same_stkok
_structval_same_stkovf       JMP     _fcc_stkoflow
                FIN
_structval_same_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+_structval_same_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+_structval_same_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+_structval_same_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_img0
                DO      8+_structval_same_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+_structval_same_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+_structval_same_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_img1
                STA     _fcc_fpr0+2
                LDA     _fcc_img0
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                PHA
                DO      12+_structval_same_FRAMESIZE/256
                TSC
                CLC
                ADC     #12+_structval_same_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     12+_structval_same_FRAMESIZE,S   ; fccstk d=2 b=10 fs
                FIN
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BNE     _structval_L2
                LDA     _fcc_img1
                STA     _fcc_fpr0+2
                LDA     _fcc_img0
                STA     _fcc_fpr0
                LDY     #2
                LDA     [_fcc_fpr0],Y
                PHA
                DO      14+_structval_same_FRAMESIZE/256
                TSC
                CLC
                ADC     #14+_structval_same_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     14+_structval_same_FRAMESIZE,S   ; fccstk d=2 b=12 fs
                FIN
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BNE     _structval_L2
                LDA     _fcc_img1
                STA     _fcc_fpr0+2
                LDA     _fcc_img0
                STA     _fcc_fpr0
                LDY     #4
                LDA     [_fcc_fpr0],Y
                PHA
                DO      16+_structval_same_FRAMESIZE/256
                TSC
                CLC
                ADC     #16+_structval_same_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     16+_structval_same_FRAMESIZE,S   ; fccstk d=2 b=14 fs
                FIN
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BNE     _structval_L2
                LDA     #1
                BRA     _structval_L3
_structval_L2
                LDA     #0
_structval_L3
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_structval_same_FRAMESIZE   EQU     0
_structval_same_STKGUARD    EQU     0
                FGX2_EXPORT _structval_fill
_structval_fill            ENT
                PEI     _fcc_fb
                TSC
                DO      _structval_fill_STKGUARD
                BCC     _structval_fill_stkovf
                CMP     _fcc_stkfloor
                BCS     _structval_fill_stkok
_structval_fill_stkovf       JMP     _fcc_stkoflow
                FIN
_structval_fill_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+_structval_fill_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+_structval_fill_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+_structval_fill_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_img0
                DO      8+_structval_fill_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+_structval_fill_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+_structval_fill_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_img1
                LDA     _fcc_img0
                DO      10+_structval_fill_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+_structval_fill_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+_structval_fill_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                STA     [_fcc_img0]
                LDA     _fcc_img0
                DO      10+_structval_fill_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+_structval_fill_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+_structval_fill_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                INC
                LDY     #2
                STA     [_fcc_img0],Y
                LDA     _fcc_img1
                STA     _fcc_fpr0+2
                LDA     _fcc_img0
                STA     _fcc_fpr0
                DO      10+_structval_fill_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+_structval_fill_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+_structval_fill_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                TAX
                INC
                INC
                LDY     #4
                STA     [_fcc_fpr0],Y
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_structval_fill_FRAMESIZE   EQU     0
_structval_fill_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                PEI     _fcc_img16
                PEI     _fcc_img17
                TSC
                SEC
                SBC     #main_FRAMESIZE-4
                DO      main_STKGUARD
                BCC     main_stkovf
                CMP     _fcc_stkfloor
                BCS     main_stkok
main_stkovf       JMP     _fcc_stkoflow
                FIN
main_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #1
                STA     _fcc_img17
                LDA     #0
                STA     7,S   ; fccstk d=0 b=7
                LDA     #10
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_structval_g0+2
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _structval_fill
                PLY
                PLY
                PLY
                PEA     13
                LDA     #1
                ASL
                INC
                ASL
                CLC
                ADC     #_structval_g0+8
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _structval_fill
                PLY
                PLY
                PLY
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_structval_g1
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0+2
                STA     _fcc_ptr+2
                LDA     _fcc_fpr0
                STA     _structval_g0+22
                TAY
                LDA     _fcc_ptr+2
                STA     _structval_g0+24
                TYA
                LDA     #20
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_structval_g1+2
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _structval_fill
                PLY
                PLY
                PLY
                PEA     23
                LDA     #1
                ASL
                INC
                ASL
                CLC
                ADC     #_structval_g1+8
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _structval_fill
                PLY
                PLY
                PLY
                LDA     #30
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_structval_g2+2
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _structval_fill
                PLY
                PLY
                PLY
                PEA     33
                LDA     #1
                ASL
                INC
                ASL
                CLC
                ADC     #_structval_g2+8
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _structval_fill
                PLY
                PLY
                PLY
                LDA     #40
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_structval_gvs+28
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _structval_fill
                PLY
                PLY
                PLY
                PEA     43
                LDA     #1
                ASL
                INC
                ASL
                CLC
                ADC     #_structval_gvs+34
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _structval_fill
                PLY
                PLY
                PLY
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_structval_g0
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0
                STA     _structval_gp
                LDA     _fcc_fpr0+2
                STA     _structval_gp+2
                PEA     12
                PEA     11
                LDA     #10
                PHA
                LDA     _structval_gp+2
                STA     _fcc_fpr0+2
                LDA     _structval_gp
                INC
                INC
                STA     _fcc_fpr0
                TSC
                SEC
                SBC     #6
                TCS
                TSC
                INC
                STA     _fcc_fpr1
                STZ     _fcc_fpr1+2
                LDY     #4
_structval_L5
                LDA     [_fcc_fpr0],Y
                STA     [_fcc_fpr1],Y
                DEY
                DEY
                BPL     _structval_L5
                FGX2_FARCALL _structval_take
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                BNE     *+5
                BRL     _structval_L4
                PEA     22
                PEA     21
                LDA     #20
                PHA
                LDA     _structval_gp+2
                STA     _fcc_fpr0+2
                LDA     _structval_gp
                STA     _fcc_fpr0
                LDY     #22
                LDA     [_fcc_fpr0],Y
                PHA
                INY
                INY
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                INC
                INC
                STA     _fcc_fpr0
                TSC
                SEC
                SBC     #6
                TCS
                TSC
                INC
                STA     _fcc_fpr1
                STZ     _fcc_fpr1+2
                LDY     #4
_structval_L6
                LDA     [_fcc_fpr0],Y
                STA     [_fcc_fpr1],Y
                DEY
                DEY
                BPL     _structval_L6
                FGX2_FARCALL _structval_take
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                BEQ     _structval_L4
                PEA     32
                PEA     31
                LDA     #30
                PHA
                FGX2_FARCALL mk
                LDA     _fcc_fpr0
                INC
                INC
                STA     _fcc_fpr0
                TSC
                SEC
                SBC     #6
                TCS
                TSC
                INC
                STA     _fcc_fpr1
                STZ     _fcc_fpr1+2
                LDY     #4
_structval_L7
                LDA     [_fcc_fpr0],Y
                STA     [_fcc_fpr1],Y
                DEY
                DEY
                BPL     _structval_L7
                FGX2_FARCALL _structval_take
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                BEQ     _structval_L4
                LDA     7,S   ; fccstk d=0 b=7
                TAX
                CLC
                ADC     #6
                STA     7,S   ; fccstk d=0 b=7
_structval_L4
                PEA     15
                PEA     14
                LDA     #13
                PHA
                LDA     _structval_gp+2
                STA     _fcc_fpr0+2
                LDA     _structval_gp
                CLC
                ADC     #8
                STA     _fcc_fpr0
                LDA     _fcc_img17
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                TSC
                SEC
                SBC     #6
                TCS
                TSC
                INC
                STA     _fcc_fpr1
                STZ     _fcc_fpr1+2
                LDY     #4
_structval_L9
                LDA     [_fcc_fpr0],Y
                STA     [_fcc_fpr1],Y
                DEY
                DEY
                BPL     _structval_L9
                FGX2_FARCALL _structval_take
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                BNE     *+5
                BRL     _structval_L8
                PEA     25
                PEA     24
                LDA     #23
                PHA
                LDA     _structval_gp+2
                STA     _fcc_fpr0+2
                LDA     _structval_gp
                STA     _fcc_fpr0
                LDY     #22
                LDA     [_fcc_fpr0],Y
                PHA
                INY
                INY
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                CLC
                ADC     #8
                CLC
                ADC     #6
                STA     _fcc_fpr0
                TSC
                SEC
                SBC     #6
                TCS
                TSC
                INC
                STA     _fcc_fpr1
                STZ     _fcc_fpr1+2
                LDY     #4
_structval_L10
                LDA     [_fcc_fpr0],Y
                STA     [_fcc_fpr1],Y
                DEY
                DEY
                BPL     _structval_L10
                FGX2_FARCALL _structval_take
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                BNE     *+5
                BRL     _structval_L8
                PEA     35
                PEA     34
                LDA     #33
                PHA
                FGX2_FARCALL mk
                LDA     _fcc_fpr0
                CLC
                ADC     #8
                STA     _fcc_fpr0
                LDA     _fcc_img17
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                TSC
                SEC
                SBC     #6
                TCS
                TSC
                INC
                STA     _fcc_fpr1
                STZ     _fcc_fpr1+2
                LDY     #4
_structval_L11
                LDA     [_fcc_fpr0],Y
                STA     [_fcc_fpr1],Y
                DEY
                DEY
                BPL     _structval_L11
                FGX2_FARCALL _structval_take
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                BEQ     _structval_L8
                PEA     45
                PEA     44
                PEA     43
                LDA     _fcc_img17
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     #_structval_gvs
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0
                CLC
                ADC     #8
                CLC
                ADC     #6
                STA     _fcc_fpr0
                TSC
                SEC
                SBC     #6
                TCS
                TSC
                INC
                STA     _fcc_fpr1
                STZ     _fcc_fpr1+2
                LDY     #4
_structval_L12
                LDA     [_fcc_fpr0],Y
                STA     [_fcc_fpr1],Y
                DEY
                DEY
                BPL     _structval_L12
                FGX2_FARCALL _structval_take
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                BEQ     _structval_L8
                LDA     7,S   ; fccstk d=0 b=7
                CLC
                ADC     #6
                STA     7,S   ; fccstk d=0 b=7
_structval_L8
                LDA     _structval_gp+2
                STA     _fcc_fpr0+2
                LDA     _structval_gp
                INC
                INC
                CLC
                ADC     #4
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                STA     5,S   ; fccstk d=0 b=5
                TAX
                CMP     #12
                BEQ     *+5
                BRL     _structval_L13
                LDA     _fcc_img17
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     #_structval_gvs+2
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0
                INC
                INC
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                TAX
                CMP     #41
                BEQ     *+5
                BRL     _structval_L13
                LDA     _fcc_img17
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     #_structval_gvs
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0
                CLC
                ADC     #8
                CLC
                ADC     #6
                INC
                INC
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                TAX
                CMP     #44
                BNE     _structval_L13
                LDA     _fcc_img17
                BEQ     _structval_L14
                LDA     _structval_gp+2
                STA     _fcc_fpr0+2
                LDA     _structval_gp
                STA     _fcc_fpr0
                LDY     #22
                LDA     [_fcc_fpr0],Y
                PHA
                INY
                INY
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                INC
                INC
                STA     _fcc_fpr0
                BRA     _structval_L15
_structval_L14
                LDA     _fcc_img17
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     #_structval_gvs+2
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0
_structval_L15
                LDA     [_fcc_fpr0]
                TAX
                CMP     #20
                BNE     _structval_L13
                LDA     7,S   ; fccstk d=0 b=7
                TAX
                CLC
                ADC     #6
                STA     7,S   ; fccstk d=0 b=7
_structval_L13
                LDA     #1
                STA     _fcc_img16
                LDA     _structval_gp+2
                STA     _fcc_fpr1+2
                LDA     _structval_gp
                STA     _fcc_fpr1
                LDY     #22
                LDA     [_fcc_fpr1],Y
                PHA
                INY
                INY
                LDA     [_fcc_fpr1],Y
                STA     _fcc_fpr1+2
                PLA
                CLC
                ADC     #2
                STA     _fcc_fpr1
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_structval_sv
                STA     _fcc_fpr0
                PLA
                LDY     #4
_structval_L16
                LDA     [_fcc_fpr1],Y
                STA     [_fcc_fpr0],Y
                DEY
                DEY
                BPL     _structval_L16
                LDA     _fcc_img16
                TAX
                CMP     #1
                BNE     _structval_L17
                PEA     22
                PEA     21
                LDA     #20
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_structval_sv
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _structval_same
                TAY
                TSC
                CLC
                ADC     #10
                TCS
                TYA
                CMP     #0
                BEQ     _structval_L17
                LDA     7,S   ; fccstk d=0 b=7
                TAX
                CLC
                ADC     #6
                STA     7,S   ; fccstk d=0 b=7
_structval_L17
                LDA     #0
                STA     _fcc_img16
_structval_L18
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                TAX
                SEC
                SBC     #2
                BVC     _structval_L21
                EOR     #$8000
_structval_L21
                BPL     _structval_L20
                INC     _fcc_img16
_structval_L19
                LDA     _fcc_img17
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     #_structval_gvs+2
                STA     _fcc_fpr1
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     _fcc_fpr1
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_structval_sv
                STA     _fcc_fpr0
                PLA
                LDY     #4
_structval_L22
                LDA     [_fcc_fpr1],Y
                STA     [_fcc_fpr0],Y
                DEY
                DEY
                BPL     _structval_L22
                BRA     _structval_L18
_structval_L20
                LDA     _fcc_img16
                TAX
                CMP     #2
                BNE     _structval_L23
                PEA     42
                PEA     41
                LDA     #40
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_structval_sv
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _structval_same
                TAY
                TSC
                CLC
                ADC     #10
                TCS
                TYA
                CMP     #0
                BEQ     _structval_L23
                LDA     7,S   ; fccstk d=0 b=7
                TAX
                CLC
                ADC     #6
                STA     7,S   ; fccstk d=0 b=7
_structval_L23
                PHB
                PHB
                PLA
                STA     _fcc_ptr+2
                LDA     #_structval_sv
                STA     _fcc_fpr0
                JSR     _fcc_bank_from_carrier
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL mk
                LDA     _fcc_fpr0
                STA     _fcc_fpr1
                LDA     _fcc_fpr0+2
                STA     _fcc_fpr1+2
                TAY
                PLA
                STA     _fcc_fpr0
                PLA
                STA     _fcc_fpr0+2
                TYA
                LDA     _fcc_fpr1
                CLC
                ADC     #2
                STA     _fcc_fpr1
                LDY     #4
_structval_L24
                LDA     [_fcc_fpr1],Y
                STA     [_fcc_fpr0],Y
                DEY
                DEY
                BPL     _structval_L24
                PEA     32
                PEA     31
                LDA     #30
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_structval_sv
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _structval_same
                TAY
                TSC
                CLC
                ADC     #10
                TCS
                TYA
                STA     5,S   ; fccstk d=0 b=5
                PHB
                PHB
                PLA
                STA     _fcc_ptr+2
                LDA     #_structval_sv
                STA     _fcc_fpr0
                JSR     _fcc_bank_from_carrier
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL mk
                LDA     _fcc_fpr0
                STA     _fcc_fpr1
                LDA     _fcc_fpr0+2
                STA     _fcc_fpr1+2
                TAY
                PLA
                STA     _fcc_fpr0
                PLA
                STA     _fcc_fpr0+2
                TYA
                LDA     _fcc_fpr1
                CLC
                ADC     #8
                CLC
                ADC     #6
                STA     _fcc_fpr1
                LDY     #4
_structval_L25
                LDA     [_fcc_fpr1],Y
                STA     [_fcc_fpr0],Y
                DEY
                DEY
                BPL     _structval_L25
                PEA     35
                PEA     34
                LDA     #33
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_structval_sv
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _structval_same
                TAY
                TSC
                CLC
                ADC     #10
                TCS
                TYA
                STA     _fcc_img16
                PHB
                PHB
                PLA
                STA     _fcc_ptr+2
                LDA     #_structval_sv
                STA     _fcc_fpr0
                JSR     _fcc_bank_from_carrier
                STA     _fcc_fpr0+2
                LDA     _fcc_img17
                BNE     _structval_L26
                LDA     _structval_gp+2
                STA     _fcc_fpr1+2
                LDA     _structval_gp
                CLC
                ADC     #2
                STA     _fcc_fpr1
                BRA     _structval_L27
_structval_L26
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL mk
                LDA     _fcc_fpr0
                STA     _fcc_fpr1
                LDA     _fcc_fpr0+2
                STA     _fcc_fpr1+2
                TAY
                PLA
                STA     _fcc_fpr0
                PLA
                STA     _fcc_fpr0+2
                TYA
                LDA     _fcc_fpr1
                CLC
                ADC     #2
                STA     _fcc_fpr1
_structval_L27
                LDY     #4
_structval_L28
                LDA     [_fcc_fpr1],Y
                STA     [_fcc_fpr0],Y
                DEY
                DEY
                BPL     _structval_L28
                FGX2_FARCALL mk
                LDA     _fcc_fpr0
                CLC
                ADC     #20
                STA     _fcc_fpr0
                LDA     #7
                STA     [_fcc_fpr0]
                LDA     5,S   ; fccstk d=0 b=5
                BEQ     _structval_L29
                LDA     _fcc_img16
                BEQ     _structval_L29
                PEA     32
                PEA     31
                LDA     #30
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_structval_sv
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _structval_same
                TAY
                TSC
                CLC
                ADC     #10
                TCS
                TYA
                BEQ     _structval_L29
                LDA     _structval_g2+20
                TAX
                CMP     #7
                BNE     _structval_L29
                LDA     7,S   ; fccstk d=0 b=7
                TAX
                CLC
                ADC     #6
                STA     7,S   ; fccstk d=0 b=7
_structval_L29
                PEA     12
                PEA     11
                LDA     #10
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_structval_g0+2
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _structval_same
                TAY
                TSC
                CLC
                ADC     #10
                TCS
                TYA
                BEQ     _structval_L30
                PEA     25
                PEA     24
                PEA     23
                LDA     #1
                ASL
                INC
                ASL
                CLC
                ADC     #_structval_g1+8
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _structval_same
                TAY
                TSC
                CLC
                ADC     #10
                TCS
                TYA
                BEQ     _structval_L30
                PEA     42
                PEA     41
                LDA     #40
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_structval_gvs+28
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _structval_same
                TAY
                TSC
                CLC
                ADC     #10
                TCS
                TYA
                BEQ     _structval_L30
                LDA     _structval_g0+0
                BNE     _structval_L30
                LDA     _structval_g0+20
                BNE     _structval_L30
                LDA     7,S   ; fccstk d=0 b=7
                TAX
                CLC
                ADC     #6
                STA     7,S   ; fccstk d=0 b=7
_structval_L30
                LDA     7,S   ; fccstk d=0 b=7
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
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
                FGX2_RELOC_COUNT 35
