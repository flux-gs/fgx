                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from pptrarrow.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT pp_add
pp_add            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #pp_add_FRAMESIZE
                DO      pp_add_STKGUARD
                BCC     pp_add_stkovf
                CMP     _fcc_stkfloor
                BCS     pp_add_stkok
pp_add_stkovf       JMP     _fcc_stkoflow
                FIN
pp_add_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+pp_add_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+pp_add_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+pp_add_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_img0
                DO      8+pp_add_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+pp_add_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+pp_add_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_img1
                STA     _fcc_fpr0+2
                LDA     _fcc_img0
                STA     _fcc_fpr0
                DO      10+pp_add_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+pp_add_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+pp_add_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                PHA
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     #1
                STA     [_fcc_fpr0]
                LDA     _fcc_img1
                STA     _fcc_fpr0+2
                LDA     _fcc_img0
                STA     _fcc_fpr0
                DO      10+pp_add_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+pp_add_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+pp_add_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                PHA
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                CLC
                ADC     #4
                STA     _fcc_fpr0
                DO      10+pp_add_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+pp_add_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+pp_add_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                CLC
                ADC     #7
                STA     [_fcc_fpr0]
                LDA     _fcc_img1
                STA     _fcc_fpr0+2
                LDA     _fcc_img0
                STA     _fcc_fpr0
                DO      10+pp_add_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+pp_add_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+pp_add_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                PHA
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                CLC
                ADC     #4
                STA     _fcc_fpr0
                LDA     _fcc_img1
                STA     _fcc_ptr+2
                LDA     _fcc_img0
                PHA
                DO      12+pp_add_FRAMESIZE/256
                TSC
                CLC
                ADC     #12+pp_add_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     12+pp_add_FRAMESIZE,S   ; fccstk d=2 b=10 fs
                FIN
                ASL
                ASL
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDY     #2
                LDA     [_fcc_ptr],Y
                AND     #$00FF
                STA     _fcc_fpr1+2
                LDA     [_fcc_ptr]
                STA     _fcc_fpr1
                LDA     [_fcc_fpr1]
                STA     _fcc_tmp_b
                INC
                STA     [_fcc_fpr1]
                LDA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     #3
                STA     [_fcc_fpr0]
                LDA     _fcc_img1
                STA     _fcc_fpr0+2
                LDA     _fcc_img0
                STA     _fcc_fpr0
                DO      10+pp_add_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+pp_add_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+pp_add_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                PHA
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                INC
                INC
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                TAX
                INC
                INC
                STA     [_fcc_fpr0]
                LDA     _fcc_img1
                STA     _fcc_ptr+2
                LDA     _fcc_img0
                PHA
                DO      12+pp_add_FRAMESIZE/256
                TSC
                CLC
                ADC     #12+pp_add_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     12+pp_add_FRAMESIZE,S   ; fccstk d=2 b=10 fs
                FIN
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
                LDA     [_fcc_fpr0]
                TAY
                TSC
                CLC
                ADC     #pp_add_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
pp_add_FRAMESIZE   EQU     0
pp_add_STKGUARD    EQU     0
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
                LDA     #0
                STA     5,S   ; fccstk d=0 b=5
                LDA     #pp_tab
                PHA
                LDA     #0
                ASL
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #pp_m0
                STA     _fcc_fpr0
                PLA
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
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
                LDA     #pp_tab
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
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #pp_m1
                STA     _fcc_fpr0
                PLA
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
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
                LDA     #5
                STA     pp_m1+2
                LDA     #1
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #pp_tab
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL pp_add
                PLY
                PLY
                PLY
                CMP     #2
                BNE     _pptrarrow_L0
                LDA     pp_m1+0
                CMP     #2
                BNE     _pptrarrow_L0
                LDA     pp_m0+0
                BNE     _pptrarrow_L0
                LDA     5,S   ; fccstk d=0 b=5
                CLC
                ADC     #14
                STA     5,S   ; fccstk d=0 b=5
_pptrarrow_L0
                LDA     pp_m1+4
                CMP     #8
                BNE     _pptrarrow_L1
                LDA     pp_m1+6
                CMP     #3
                BNE     _pptrarrow_L1
                LDA     pp_m1+2
                CMP     #7
                BNE     _pptrarrow_L1
                LDA     5,S   ; fccstk d=0 b=5
                CLC
                ADC     #14
                STA     5,S   ; fccstk d=0 b=5
_pptrarrow_L1
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #pp_tab
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0+2
                STA     _fcc_img17
                LDA     _fcc_fpr0
                STA     _fcc_img16
                LDA     [_fcc_img16]
                PHA
                LDY     #2
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     #9
                STA     [_fcc_fpr0]
                LDA     [_fcc_img16]
                PHA
                LDY     #2
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                PLA
                INC
                INC
                STA     _fcc_fpr0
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
                STA     _fcc_fpr1+2
                LDA     [_fcc_ptr]
                STA     _fcc_fpr1
                LDA     [_fcc_fpr1]
                STA     [_fcc_fpr0]
                LDA     pp_m0+0
                TAX
                CMP     #9
                BNE     _pptrarrow_L2
                LDA     pp_m0+2
                TAX
                CMP     #2
                BNE     _pptrarrow_L2
                LDA     pp_m1+0
                TAX
                CMP     #2
                BNE     _pptrarrow_L2
                LDA     5,S   ; fccstk d=0 b=5
                TAX
                CLC
                ADC     #14
                STA     5,S   ; fccstk d=0 b=5
_pptrarrow_L2
                LDA     5,S   ; fccstk d=0 b=5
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
main_FRAMESIZE   EQU     10
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 4
