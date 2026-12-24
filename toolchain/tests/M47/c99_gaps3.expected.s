                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from c99_gaps3.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT _c99_gaps3_twice
_c99_gaps3_twice            ENT
                PEI     _fcc_fb
                TSC
                DO      _c99_gaps3_twice_STKGUARD
                BCC     _c99_gaps3_twice_stkovf
                CMP     _fcc_stkfloor
                BCS     _c99_gaps3_twice_stkok
_c99_gaps3_twice_stkovf       JMP     _fcc_stkoflow
                FIN
_c99_gaps3_twice_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+_c99_gaps3_twice_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+_c99_gaps3_twice_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+_c99_gaps3_twice_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                ASL
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_c99_gaps3_twice_FRAMESIZE   EQU     0
_c99_gaps3_twice_STKGUARD    EQU     0
                FGX2_EXPORT _c99_gaps3_getfn
_c99_gaps3_getfn            ENT
                PEI     _fcc_fb
                TSC
                DO      _c99_gaps3_getfn_STKGUARD
                BCC     _c99_gaps3_getfn_stkovf
                CMP     _fcc_stkfloor
                BCS     _c99_gaps3_getfn_stkok
_c99_gaps3_getfn_stkovf       JMP     _fcc_stkoflow
                FIN
_c99_gaps3_getfn_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                DO      8+_c99_gaps3_getfn_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+_c99_gaps3_getfn_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+_c99_gaps3_getfn_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_fpr0+2
                DO      6+_c99_gaps3_getfn_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+_c99_gaps3_getfn_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+_c99_gaps3_getfn_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_fpr0
                LDA     _c99_gaps3_FA0+2
                STA     _fcc_fpr1+2
                LDA     _c99_gaps3_FA0
                STA     _fcc_fpr1
                STA     [_fcc_fpr0]
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr1+2
                LDY     #2
                STA     [_fcc_fpr0],Y
                REP     #$20
                MX      %00
                DO      12+_c99_gaps3_getfn_FRAMESIZE/256
                TSC
                CLC
                ADC     #12+_c99_gaps3_getfn_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     12+_c99_gaps3_getfn_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                FIN
                STA     _fcc_fpr0+2
                DO      10+_c99_gaps3_getfn_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+_c99_gaps3_getfn_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+_c99_gaps3_getfn_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                STA     _fcc_fpr0
                STZ     _fcc_fpr1
                STZ     _fcc_fpr1+2
                LDA     _fcc_fpr1
                STA     [_fcc_fpr0]
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr1+2
                LDY     #2
                STA     [_fcc_fpr0],Y
                REP     #$20
                MX      %00
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_c99_gaps3_getfn_FRAMESIZE   EQU     0
_c99_gaps3_getfn_STKGUARD    EQU     0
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
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #22
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     21,S   ; fccstk d=0 b=21
                LDA     _fcc_fpr0
                STA     19,S   ; fccstk d=0 b=19
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #14
                PEI     _fcc_fpr0+2
                PHA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #10
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL _c99_gaps3_getfn
                PLY
                PLY
                PLY
                PLY
                PEA     5
                LDA     15,S   ; fccstk d=2 b=13
                STA     _fcc_fpr0+2
                LDA     13,S   ; fccstk d=2 b=11
                STA     _fcc_fpr0
                PHK
                PEA     _c99_gaps3_L2-1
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
_c99_gaps3_L2
                PLY
                TAX
                CMP     #10
                BNE     _c99_gaps3_L1
                LDA     17,S   ; fccstk d=0 b=17
                STA     _fcc_fpr0+2
                LDA     15,S   ; fccstk d=0 b=15
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BNE     _c99_gaps3_L1
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #6
                STA     1,S   ; fccstk d=0 b=1
_c99_gaps3_L1
                LDA     #0
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     #0
                ASL
                CLC
                ADC     #_c99_gaps3_menus
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     [_fcc_fpr0]
                PHA
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BEQ     *+5
                BRL     _c99_gaps3_L3
                LDA     #0
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     #0
                ASL
                CLC
                ADC     #_c99_gaps3_menus
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0
                CLC
                ADC     #4
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                CMP     #$FFFF
                BEQ     *+5
                BRL     _c99_gaps3_L3
                LDA     #1
                ASL
                ASL
                ASL
                ASL
                INC
                ASL
                CLC
                ADC     #_c99_gaps3_menus
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0
                CLC
                ADC     #4
                CLC
                ADC     #6
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                PHA
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                PEI     _fcc_fpr0+2
                PHA
                PEA     4
                LDA     3,S
                STA     _fcc_fpr0
                LDA     5,S
                STA     _fcc_fpr0+2
                PHK
                PEA     _c99_gaps3_L4-1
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
_c99_gaps3_L4
                TAY
                TSC
                CLC
                ADC     #6
                TCS
                TYA
                CMP     #8
                BEQ     *+5
                BRL     _c99_gaps3_L3
                LDA     #1
                ASL
                ASL
                ASL
                ASL
                INC
                ASL
                CLC
                ADC     #_c99_gaps3_menus
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0
                CLC
                ADC     #4
                CLC
                ADC     #10
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                CMP     #$FFFF
                BEQ     *+5
                BRL     _c99_gaps3_L3
                LDA     #1
                ASL
                ASL
                ASL
                ASL
                INC
                ASL
                CLC
                ADC     #_c99_gaps3_menus
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0
                CLC
                ADC     #4
                CLC
                ADC     #10
                INC
                INC
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                PHA
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BEQ     *+5
                BRL     _c99_gaps3_L3
                LDA     #1
                ASL
                ASL
                ASL
                ASL
                INC
                ASL
                CLC
                ADC     #_c99_gaps3_menus
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0
                CLC
                ADC     #4
                CLC
                ADC     #20
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                BNE     _c99_gaps3_L3
                LDA     #2
                ASL
                ASL
                ASL
                ASL
                INC
                INC
                ASL
                CLC
                ADC     #_c99_gaps3_menus
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0
                CLC
                ADC     #4
                CLC
                ADC     #20
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                CMP     #3
                BNE     _c99_gaps3_L3
                LDA     #2
                ASL
                ASL
                ASL
                ASL
                INC
                INC
                ASL
                CLC
                ADC     #_c99_gaps3_menus
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0
                CLC
                ADC     #4
                CLC
                ADC     #20
                STA     _fcc_fpr0
                LDY     #2
                LDA     [_fcc_fpr0],Y
                PHA
                INY
                INY
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                CMP     #122
                BNE     _c99_gaps3_L3
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #12
                STA     1,S   ; fccstk d=0 b=1
_c99_gaps3_L3
                LDA     #0
                ASL
                ASL
                CLC
                ADC     #0
                ASL
                ASL
                CLC
                ADC     #s2
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0
                INC
                INC
                INC
                INC
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                CMP     #2
                BEQ     *+5
                BRL     _c99_gaps3_L5
                LDA     #0
                ASL
                ASL
                CLC
                ADC     #0
                ASL
                ASL
                CLC
                ADC     #s2
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0
                INC
                INC
                CLC
                ADC     #4
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                CMP     #3
                BEQ     *+5
                BRL     _c99_gaps3_L5
                LDA     #0
                ASL
                ASL
                CLC
                ADC     #0
                ASL
                ASL
                CLC
                ADC     #s2
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0
                INC
                INC
                CLC
                ADC     #4
                INC
                INC
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                BEQ     *+5
                BRL     _c99_gaps3_L5
                LDA     #0
                ASL
                ASL
                CLC
                ADC     #0
                ASL
                ASL
                CLC
                ADC     #s2
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0
                INC
                INC
                CLC
                ADC     #8
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                BNE     _c99_gaps3_L5
                LDA     #0
                ASL
                ASL
                CLC
                ADC     #0
                ASL
                ASL
                CLC
                ADC     #s2
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0
                CLC
                ADC     #14
                STA     _fcc_fpr0
                LDA     #1
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                CMP     #5
                BNE     _c99_gaps3_L5
                LDA     #0
                ASL
                ASL
                CLC
                ADC     #0
                ASL
                ASL
                CLC
                ADC     #s2
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0
                CLC
                ADC     #14
                STA     _fcc_fpr0
                LDA     #2
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                BNE     _c99_gaps3_L5
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #6
                STA     1,S   ; fccstk d=0 b=1
_c99_gaps3_L5
                LDA     #16
                CMP     #16
                BNE     _c99_gaps3_L6
                LDA     #54
                CMP     #54
                BNE     _c99_gaps3_L6
                LDA     #16
                CMP     #16
                BNE     _c99_gaps3_L6
                LDA     #16
                CMP     #16
                BNE     _c99_gaps3_L6
                LDA     #16
                CMP     #16
                BNE     _c99_gaps3_L6
                LDA     #16
                CMP     #16
                BNE     _c99_gaps3_L6
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #12
                STA     1,S   ; fccstk d=0 b=1
_c99_gaps3_L6
                LDA     #16
                TAX
                CMP     #16
                BNE     _c99_gaps3_L7
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #3
                STA     1,S   ; fccstk d=0 b=1
_c99_gaps3_L7
                LDA     #0
                STA     _fcc_img18
_c99_gaps3_L8
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img18
                TAX
                SEC
                SBC     #10
                BVC     _c99_gaps3_L11
                EOR     #$8000
_c99_gaps3_L11
                BMI     *+5
                BRL     _c99_gaps3_L10
                LDA     #0
                STA     _fcc_img19
_c99_gaps3_L12
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img19
                TAX
                SEC
                SBC     #2
                BVC     _c99_gaps3_L15
                EOR     #$8000
_c99_gaps3_L15
                BMI     *+5
                BRL     _c99_gaps3_L14
                LDA     _fcc_img18
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     #_c99_gaps3_jys+130
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_img19
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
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
                STA     [_fcc_fpr0]
                LDA     _fcc_img18
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     #_c99_gaps3_jys+130
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_img19
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_fpr0
                CLC
                ADC     #4
                STA     _fcc_fpr0
                LDA     _fcc_img18
                CLC
                ADC     _fcc_img19
                AND     #$00FF
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
_c99_gaps3_L13
                INC     _fcc_img19
                BRL     _c99_gaps3_L12
_c99_gaps3_L14
_c99_gaps3_L9
                INC     _fcc_img18
                BRL     _c99_gaps3_L8
_c99_gaps3_L10
                LDA     #126
                CLC
                ADC     #_c99_gaps3_jys
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #77
                LDY     #124
                STA     [_fcc_fpr0],Y
                LDA     #7
                STA     _fcc_img18
                LDA     #1
                STA     _fcc_img19
                LDA     _fcc_fpr0
                CLC
                ADC     #4
                STA     _fcc_fpr0
                LDA     _fcc_img18
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img17
                LDA     _fcc_fpr0
                STA     _fcc_img16
                LDA     _c99_gaps3_jp+2
                STA     _fcc_fpr0+2
                LDA     _c99_gaps3_jp
                STA     _fcc_fpr0
                LDA     #126
                CLC
                ADC     _fcc_fpr0
                CLC
                ADC     #4
                STA     _fcc_fpr0
                LDA     _fcc_img18
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_img19
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                TAX
                CMP     #71
                BEQ     *+5
                BRL     _c99_gaps3_L16
                LDA     #126
                CLC
                ADC     #_c99_gaps3_jys
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0
                CLC
                ADC     #4
                CLC
                ADC     #36
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                TAX
                CMP     #30
                BEQ     *+5
                BRL     _c99_gaps3_L16
                LDA     _c99_gaps3_jp+2
                STA     _fcc_fpr0+2
                LDA     _c99_gaps3_jp
                STA     _fcc_fpr0
                LDA     #126
                CLC
                ADC     _fcc_fpr0
                CLC
                ADC     #4
                CLC
                ADC     #108
                CLC
                ADC     #6
                CLC
                ADC     #4
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                TAX
                CMP     #10
                BEQ     *+5
                BRL     _c99_gaps3_L16
                LDA     _fcc_img17
                STA     _fcc_fpr0+2
                LDA     _fcc_img16
                STA     _fcc_fpr0
                LDA     #1
                ASL
                INC
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                TAX
                CMP     #71
                BNE     _c99_gaps3_L16
                LDA     _fcc_img16
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #_c99_gaps3_jys+214
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_img16
                CMP     _fcc_fpr1
                BNE     _c99_gaps3_L16
                SEP     #$20
                MX      %10
                LDA     _fcc_img17
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BNE     _c99_gaps3_L16
                LDA     #126
                CLC
                ADC     #_c99_gaps3_jys
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDY     #124
                LDA     [_fcc_fpr0],Y
                TAX
                CMP     #77
                BNE     _c99_gaps3_L16
                LDA     #0
                CLC
                ADC     #_c99_gaps3_jys
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0
                CLC
                ADC     #4
                CLC
                ADC     #108
                CLC
                ADC     #6
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                BNE     _c99_gaps3_L16
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #3
                STA     1,S   ; fccstk d=0 b=1
_c99_gaps3_L16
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
main_FRAMESIZE   EQU     108
main_STKGUARD    EQU     1
                FGX2_RELOC_COUNT 5
