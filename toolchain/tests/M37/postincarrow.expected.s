                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from postincarrow.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT _postincarrow_two
_postincarrow_two            ENT
                PEI     _fcc_fb
                TSC
                DO      _postincarrow_two_STKGUARD
                BCC     _postincarrow_two_stkovf
                CMP     _fcc_stkfloor
                BCS     _postincarrow_two_stkok
_postincarrow_two_stkovf       JMP     _fcc_stkoflow
                FIN
_postincarrow_two_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+_postincarrow_two_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+_postincarrow_two_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+_postincarrow_two_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                TAX
                DO      8+_postincarrow_two_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+_postincarrow_two_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+_postincarrow_two_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_tmp_b
                TXA
                CLC
                ADC     _fcc_tmp_b
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_postincarrow_two_FRAMESIZE   EQU     0
_postincarrow_two_STKGUARD    EQU     0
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
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #v
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0+2
                STA     3,S   ; fccstk d=0 b=3
                LDA     _fcc_fpr0
                STA     1,S   ; fccstk d=0 b=1
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #v+30
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0+2
                STA     7,S   ; fccstk d=0 b=7
                LDA     _fcc_fpr0
                STA     5,S   ; fccstk d=0 b=5
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #26
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img17
                LDA     _fcc_fpr0
                STA     _fcc_img16
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #12
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     21,S   ; fccstk d=0 b=21
                LDA     _fcc_fpr0
                STA     19,S   ; fccstk d=0 b=19
                LDA     #0
                STA     23,S   ; fccstk d=0 b=23
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #v
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0+2
                STA     _fcc_ptr+2
                LDA     _fcc_fpr0
                STA     _fcc_tmp_b
                STA     27,S   ; fccstk d=0 b=27
                LDA     _fcc_ptr+2
                STA     29,S   ; fccstk d=0 b=29
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #26
                CLC
                ADC     #4
                CLC
                ADC     #4
                STA     _fcc_fpr0
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #v+10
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
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #12
                PHA
                LDA     #0
                ASL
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
                STZ     _fcc_ptr+2
                TYA
                STA     [_fcc_ptr]
                PLA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #12
                PHA
                LDA     #1
                ASL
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
                STZ     _fcc_ptr+2
                TYA
                STA     [_fcc_ptr]
                PLA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #12
                PHA
                LDA     #2
                ASL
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
                STZ     _fcc_ptr+2
                TYA
                STA     [_fcc_ptr]
                PLA
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_ptr+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                CLC
                ADC     #10
                STA     1,S   ; fccstk d=0 b=1
                LDA     [_fcc_fpr0]
                STA     25,S   ; fccstk d=0 b=25
                CMP     #1
                BNE     _postincarrow_L0
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #v+10
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BNE     _postincarrow_L0
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BNE     _postincarrow_L0
                LDA     23,S   ; fccstk d=0 b=23
                CLC
                ADC     #6
                STA     23,S   ; fccstk d=0 b=23
_postincarrow_L0
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_ptr+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                CLC
                ADC     #10
                STA     1,S   ; fccstk d=0 b=1
                LDA     [_fcc_fpr0]
                PHA
                LDA     9,S   ; fccstk d=2 b=7
                STA     _fcc_ptr+2
                LDA     7,S   ; fccstk d=2 b=5
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                SEC
                SBC     #10
                STA     7,S   ; fccstk d=2 b=5
                LDA     [_fcc_fpr0]
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     25,S   ; fccstk d=0 b=25
                CMP     #6
                BNE     _postincarrow_L1
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_fpr1+2
                LDA     5,S   ; fccstk d=0 b=5
                STA     _fcc_fpr1
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BNE     _postincarrow_L1
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BNE     _postincarrow_L1
                LDA     23,S   ; fccstk d=0 b=23
                CLC
                ADC     #6
                STA     23,S   ; fccstk d=0 b=23
_postincarrow_L1
                LDA     [_fcc_img16]
                STA     _fcc_tmp_b
                CLC
                ADC     #10
                STA     [_fcc_img16]
                LDY     #2
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                LDA     _fcc_tmp_b
                CLC
                ADC     #6
                STA     _fcc_fpr0
                LDA     #1
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                CMP     #98
                BEQ     *+5
                BRL     _postincarrow_L2
                LDA     _fcc_img17
                STA     _fcc_fpr0+2
                LDA     _fcc_img16
                CLC
                ADC     #4
                CLC
                ADC     #4
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                STA     _fcc_tmp_b
                CLC
                ADC     #10
                STA     [_fcc_fpr0]
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                LDA     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                CMP     #2
                BNE     _postincarrow_L2
                LDA     29,S   ; fccstk d=0 b=29
                STA     _fcc_fpr0+2
                LDA     27,S   ; fccstk d=0 b=27
                STA     _fcc_fpr0
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #v+10
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BNE     _postincarrow_L2
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BNE     _postincarrow_L2
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #26
                CLC
                ADC     #4
                CLC
                ADC     #4
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                PHA
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #v+20
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BNE     _postincarrow_L2
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BNE     _postincarrow_L2
                LDA     23,S   ; fccstk d=0 b=23
                CLC
                ADC     #6
                STA     23,S   ; fccstk d=0 b=23
_postincarrow_L2
                LDA     g+2
                STA     _fcc_fpr0+2
                LDA     g
                STA     _fcc_fpr0
                CLC
                ADC     #10
                STA     g
                LDA     #9
                STA     [_fcc_fpr0]
                LDA     g+2
                STA     _fcc_fpr0+2
                LDA     g
                STA     _fcc_fpr0
                CLC
                ADC     #10
                STA     g
                LDA     [_fcc_fpr0]
                CLC
                ADC     #5
                STA     [_fcc_fpr0]
                LDA     #0
                ASL
                ASL
                CLC
                ADC     #0
                ASL
                CLC
                ADC     #v
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     [_fcc_fpr0]
                TAX
                CMP     #9
                BNE     _postincarrow_L3
                LDA     #1
                ASL
                ASL
                INC
                ASL
                CLC
                ADC     #v
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     [_fcc_fpr0]
                TAX
                CMP     #7
                BNE     _postincarrow_L3
                LDA     g
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #v+20
                STA     _fcc_fpr1
                PLA
                LDA     g
                CMP     _fcc_fpr1
                BNE     _postincarrow_L3
                SEP     #$20
                MX      %10
                LDA     g+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BNE     _postincarrow_L3
                LDA     23,S   ; fccstk d=0 b=23
                TAX
                CLC
                ADC     #6
                STA     23,S   ; fccstk d=0 b=23
_postincarrow_L3
                LDA     21,S   ; fccstk d=0 b=21
                STA     _fcc_ptr+2
                LDA     19,S   ; fccstk d=0 b=19
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                INC
                INC
                STA     19,S   ; fccstk d=0 b=19
                LDA     #1
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                PHA
                LDA     g+2
                STA     _fcc_fpr0+2
                LDA     g
                STA     _fcc_fpr0
                CLC
                ADC     #10
                STA     g
                LDA     [_fcc_fpr0]
                PHA
                FGX2_FARCALL _postincarrow_two
                PLY
                PLY
                CMP     #36
                BNE     _postincarrow_L4
                LDA     21,S   ; fccstk d=0 b=21
                STA     _fcc_fpr0+2
                LDA     19,S   ; fccstk d=0 b=19
                STA     _fcc_fpr0
                STZ     _fcc_fpr1+2
                LDA     _fcc_fb
                CLC
                ADC     #12
                INC
                INC
                STA     _fcc_fpr1
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BNE     _postincarrow_L4
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BNE     _postincarrow_L4
                LDA     23,S   ; fccstk d=0 b=23
                CLC
                ADC     #6
                STA     23,S   ; fccstk d=0 b=23
_postincarrow_L4
                LDA     #3
                ASL
                ASL
                CLC
                ADC     #3
                ASL
                CLC
                ADC     #v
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
                LDA     #v
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr1
                LDY     #2
                STA     [_fcc_fpr0],Y
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr1+2
                LDY     #4
                STA     [_fcc_fpr0],Y
                REP     #$20
                MX      %00
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_ptr+2
                LDA     5,S   ; fccstk d=0 b=5
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                CLC
                ADC     #10
                STA     5,S   ; fccstk d=0 b=5
                LDA     [_fcc_fpr0]
                TAX
                CMP     #3
                BNE     _postincarrow_L5
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_fpr0+2
                LDA     5,S   ; fccstk d=0 b=5
                STA     _fcc_fpr0
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_tmp_b
                CLC
                ADC     #10
                STA     [_fcc_fpr0],Y
                LDY     #4
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                LDA     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                TAX
                CMP     #9
                BNE     _postincarrow_L5
                LDA     #3
                ASL
                ASL
                CLC
                ADC     #3
                ASL
                CLC
                ADC     #v
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDY     #2
                LDA     [_fcc_fpr0],Y
                PHA
                INY
                INY
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #v+10
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BNE     _postincarrow_L5
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BNE     _postincarrow_L5
                LDA     23,S   ; fccstk d=0 b=23
                TAX
                CLC
                ADC     #6
                STA     23,S   ; fccstk d=0 b=23
_postincarrow_L5
_postincarrow_L6
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_ptr+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                SEC
                SBC     #10
                STA     1,S   ; fccstk d=0 b=1
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #v
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr1
                CMP     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr1+2
                SBC     _fcc_fpr0+2
                REP     #$20
                MX      %00
                BCS     _postincarrow_L7
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                TAX
                CMP     #9
                BEQ     _postincarrow_L7
                BRA     _postincarrow_L6
_postincarrow_L7
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_ptr+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                CLC
                ADC     #10
                STA     1,S   ; fccstk d=0 b=1
                LDA     [_fcc_fpr0]
                TAX
                CMP     #9
                BNE     _postincarrow_L8
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #v+10
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BNE     _postincarrow_L8
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BNE     _postincarrow_L8
                LDA     23,S   ; fccstk d=0 b=23
                TAX
                CLC
                ADC     #6
                STA     23,S   ; fccstk d=0 b=23
_postincarrow_L8
                LDA     23,S   ; fccstk d=0 b=23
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
main_FRAMESIZE   EQU     42
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 4
