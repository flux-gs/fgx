                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from ptrtoarr.c
;---------------------------------------

                MX      %00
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
                STA     _fcc_img0
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #ftab
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0
                STA     _ptrtoarr_x_tab
                LDA     _fcc_fpr0+2
                STA     _ptrtoarr_x_tab+2
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #atab
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0
                STA     _ptrtoarr_x_atab
                LDA     _fcc_fpr0+2
                STA     _ptrtoarr_x_atab+2
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #itab
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0
                STA     _ptrtoarr_ip
                LDA     _fcc_fpr0+2
                STA     _ptrtoarr_ip+2
                SEP     #$20
                MX      %10
                LDA     _ptrtoarr_x_tab+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _ptrtoarr_x_tab
                CLC
                ADC     #16
                CLC
                ADC     #5
                STA     _fcc_fpr0
                LDA     #9
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                LDA     _ptrtoarr_x_tab+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _ptrtoarr_x_tab
                CLC
                ADC     #7
                STA     _fcc_fpr0
                LDA     #1
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                LDA     #2
                ASL
                ASL
                ASL
                PHA
                LDA     #5
                CLC
                ADC     1,S
                STA     1,S
                PLA
                TAX
                LDA:    ftab,X
                AND     #$00FF
                CMP     #9
                BNE     _ptrtoarr_L0
                LDA     #0
                ASL
                ASL
                ASL
                PHA
                LDA     #7
                CLC
                ADC     1,S
                STA     1,S
                PLA
                TAX
                LDA:    ftab,X
                AND     #$00FF
                CMP     #1
                BNE     _ptrtoarr_L0
                SEP     #$20
                MX      %10
                LDA     _ptrtoarr_x_tab+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _ptrtoarr_x_tab
                STA     _fcc_fpr0
                LDA     #2
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     #5
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                CMP     #9
                BNE     _ptrtoarr_L0
                LDA     _fcc_img0
                CLC
                ADC     #6
                STA     _fcc_img0
_ptrtoarr_L0
                LDA     #8
                CMP     #8
                BNE     _ptrtoarr_L1
                LDA     #32
                CMP     #32
                BNE     _ptrtoarr_L1
                LDA     #8
                CMP     #8
                BNE     _ptrtoarr_L1
                LDA     _fcc_img0
                CLC
                ADC     #6
                STA     _fcc_img0
_ptrtoarr_L1
                SEP     #$20
                MX      %10
                LDA     _ptrtoarr_x_atab+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _ptrtoarr_x_atab
                CLC
                ADC     #32
                CLC
                ADC     #12
                STA     _fcc_fpr0
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr1+2
                REP     #$20
                MX      %00
                LDA     #s1
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr1
                STA     [_fcc_fpr0]
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr1+2
                LDY     #2
                STA     [_fcc_fpr0],Y
                LDA     _ptrtoarr_x_atab+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _ptrtoarr_x_atab
                STA     _fcc_fpr0
                LDA     #1
                ASL
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     #3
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
                LDA     _fcc_fpr0+2
                STA     _fcc_img4
                LDA     _fcc_fpr0
                STA     _fcc_img3
                LDA     #1
                ASL
                ASL
                ASL
                ASL
                ASL
                PHA
                LDA     #3
                ASL
                ASL
                CLC
                ADC     1,S
                STA     1,S
                PLA
                TAX
                SEP     #$20
                MX      %10
                LDA:    atab+2,X
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA:    atab,X
                STA     _fcc_fpr0
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr1+2
                REP     #$20
                MX      %00
                LDA     #s1
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BNE     _ptrtoarr_L2
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BNE     _ptrtoarr_L2
                LDA     _fcc_img4
                STA     _fcc_ptr+2
                LDA     _fcc_img3
                PHA
                LDA     #1
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                CMP     #110
                BNE     _ptrtoarr_L2
                SEP     #$20
                MX      %10
                LDA     _ptrtoarr_x_atab+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _ptrtoarr_x_atab
                STA     _fcc_fpr0
                LDA     #0
                ASL
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     #3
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
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BNE     _ptrtoarr_L2
                LDA     _fcc_img0
                CLC
                ADC     #6
                STA     _fcc_img0
_ptrtoarr_L2
                LDA     #itab
                PHA
                LDA     #1
                ASL
                ASL
                ASL
                PHA
                LDA     #3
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
                LDA     #10
                TAY
                LDA     1,S
                TAX
                TYA
                STA:    $0000,X
                PLA
                SEP     #$20
                MX      %10
                LDA     _ptrtoarr_ip+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _ptrtoarr_ip
                CLC
                ADC     #16
                INC
                INC
                STA     _fcc_fpr0
                LDA     #1234
                STA     [_fcc_fpr0]
                SEP     #$20
                MX      %10
                LDA     _ptrtoarr_ip+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _ptrtoarr_ip
                CLC
                ADC     #8
                CLC
                ADC     #6
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                CLC
                ADC     #5
                STA     [_fcc_fpr0]
                LDA     #2
                ASL
                ASL
                ASL
                PHA
                LDA     #1
                ASL
                CLC
                ADC     1,S
                STA     1,S
                PLA
                TAX
                LDA:    itab,X
                CMP     #1234
                BNE     _ptrtoarr_L3
                LDA     #1
                ASL
                ASL
                ASL
                PHA
                LDA     #3
                ASL
                CLC
                ADC     1,S
                STA     1,S
                PLA
                TAX
                LDA:    itab,X
                CMP     #15
                BNE     _ptrtoarr_L3
                LDA     _fcc_img0
                CLC
                ADC     #6
                STA     _fcc_img0
_ptrtoarr_L3
                SEP     #$20
                MX      %10
                LDA     _ptrtoarr_ip+2
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
                LDA     _ptrtoarr_ip
                CLC
                ADC     #8
                STA     _ptrtoarr_ip
                TAY
                LDA     _fcc_ptr+2
                STA     _ptrtoarr_ip+2
                TYA
                LDA     _ptrtoarr_ip+2
                STA     _fcc_img6
                LDA     _ptrtoarr_ip
                STA     _fcc_img5
                LDA     #7
                STA     [_fcc_img5]
                SEP     #$20
                MX      %10
                LDA     _ptrtoarr_ip+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _ptrtoarr_ip
                STA     _fcc_fpr0
                LDA     #1
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     #1
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                CMP     #1234
                BNE     _ptrtoarr_L4
                LDA     #1
                ASL
                ASL
                ASL
                PHA
                LDA     #0
                ASL
                CLC
                ADC     1,S
                STA     1,S
                PLA
                TAX
                LDA:    itab,X
                CMP     #7
                BNE     _ptrtoarr_L4
                LDA     _fcc_img0
                CLC
                ADC     #6
                STA     _fcc_img0
_ptrtoarr_L4
                SEP     #$20
                MX      %10
                LDA     _ptrtoarr_ip+2
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
                LDA     _ptrtoarr_ip
                SEC
                SBC     #8
                STA     _ptrtoarr_ip
                TAY
                LDA     _fcc_ptr+2
                STA     _ptrtoarr_ip+2
                TYA
                SEP     #$20
                MX      %10
                LDA     _ptrtoarr_ip+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _ptrtoarr_ip
                STA     _fcc_fpr0
                LDA     #1
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img2
                LDA     _fcc_fpr0
                STA     _fcc_img1
                LDA     _fcc_img2
                STA     _fcc_ptr+2
                LDA     _fcc_img1
                PHA
                LDA     #3
                ASL
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                CMP     #15
                BNE     _ptrtoarr_L5
                LDA     #1
                ASL
                ASL
                ASL
                PHA
                LDA     #0
                ASL
                CLC
                ADC     1,S
                STA     1,S
                PLA
                CLC
                ADC     #itab
                STA     _fcc_fpr1
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr1+2
                REP     #$20
                MX      %00
                LDA     _fcc_img1
                CMP     _fcc_fpr1
                BNE     _ptrtoarr_L5
                SEP     #$20
                MX      %10
                LDA     _fcc_img2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BNE     _ptrtoarr_L5
                LDA     _fcc_img0
                CLC
                ADC     #6
                STA     _fcc_img0
_ptrtoarr_L5
                SEP     #$20
                MX      %10
                LDA     _ptrtoarr_x_tab+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _ptrtoarr_x_tab
                CLC
                ADC     #8
                INC
                INC
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                INC
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                LDA     _ptrtoarr_x_tab+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _ptrtoarr_x_tab
                CLC
                ADC     #8
                INC
                INC
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                INC
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                LDA     #1
                ASL
                ASL
                ASL
                PHA
                LDA     #2
                CLC
                ADC     1,S
                STA     1,S
                PLA
                TAX
                LDA:    ftab,X
                AND     #$00FF
                TAX
                CMP     #2
                BNE     _ptrtoarr_L6
                LDA     _ptrtoarr_x_tab
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr1+2
                REP     #$20
                MX      %00
                LDA     #ftab
                STA     _fcc_fpr1
                PLA
                LDA     _ptrtoarr_x_tab
                CMP     _fcc_fpr1
                BNE     _ptrtoarr_L6
                SEP     #$20
                MX      %10
                LDA     _ptrtoarr_x_tab+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BNE     _ptrtoarr_L6
                LDA     _ptrtoarr_x_tab+2
                AND     #$00FF
                ORA     _ptrtoarr_x_tab
                BEQ     _ptrtoarr_L6
                LDA     _fcc_img0
                TAX
                CLC
                ADC     #6
                STA     _fcc_img0
_ptrtoarr_L6
                LDA     _fcc_img0
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     14
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
