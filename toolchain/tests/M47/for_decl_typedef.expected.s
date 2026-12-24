                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from for_decl_typedef.c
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
                LDA     #100
                STA     1,S   ; fccstk d=0 b=1
                LDA     #7
                STA     _fcc_img6
                STZ     _fcc_img0
                LDA     #0
                STA     _fcc_img9
                TAY
                JSR     _fcc_long_from_int
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     #0
                STA     _fcc_img11
                TAY
                JSR     _fcc_long_from_int
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
_for_decl_typedef_L0
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img12
                STA     _fcc_long_hi
                LDA     _fcc_img11
                LDX     #4
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                LDA     _fcc_long_hi
                SBC     _fcc_long_b_hi
                BCS     _for_decl_typedef_L2
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                PEI     _fcc_long_hi
                PHA
                LDA     _fcc_img12
                STA     _fcc_long_hi
                LDA     _fcc_img11
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
_for_decl_typedef_L1
                LDA     #1
                JSR     _fcc_long_from_int
                STA     _fcc_long_b_lo
                LDA     _fcc_long_hi
                STA     _fcc_long_b_hi
                LDA     _fcc_img12
                STA     _fcc_long_hi
                LDA     _fcc_img11
                JSR     _fcc_long_add
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                BRA     _for_decl_typedef_L0
_for_decl_typedef_L2
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                LDX     #6
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _for_decl_typedef_L3
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _for_decl_typedef_L3
                LDA     _fcc_img0
                TAX
                CLC
                ADC     #5
                STA     _fcc_img0
_for_decl_typedef_L3
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$1170
                STA     _fcc_img13
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img14
                TYA
_for_decl_typedef_L4
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img14
                STA     _fcc_long_hi
                LDA     _fcc_img13
                LDX     #4466
                STX     _fcc_long_b_lo
                LDX     #1
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                LDA     _fcc_long_hi
                SBC     _fcc_long_b_hi
                BCS     _for_decl_typedef_L6
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                LDX     #1
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_add
                STA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
_for_decl_typedef_L5
                LDA     #1
                JSR     _fcc_long_from_int
                STA     _fcc_long_b_lo
                LDA     _fcc_long_hi
                STA     _fcc_long_b_hi
                LDA     _fcc_img14
                STA     _fcc_long_hi
                LDA     _fcc_img13
                JSR     _fcc_long_add
                STA     _fcc_img13
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img14
                TYA
                BRA     _for_decl_typedef_L4
_for_decl_typedef_L6
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                LDX     #8
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _for_decl_typedef_L7
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _for_decl_typedef_L7
                LDA     _fcc_img0
                TAX
                CLC
                ADC     #5
                STA     _fcc_img0
_for_decl_typedef_L7
                LDA     #250
                STA     _fcc_img1
_for_decl_typedef_L8
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img1
                AND     #$00FF
                TAX
                CMP     #2
                BEQ     _for_decl_typedef_L10
                INC     _fcc_img6
_for_decl_typedef_L9
                LDA     _fcc_img1
                AND     #$00FF
                CLC
                ADC     #1
                STA     _fcc_img1
                BRA     _for_decl_typedef_L8
_for_decl_typedef_L10
                LDA     _fcc_img6
                TAX
                CMP     #15
                BNE     _for_decl_typedef_L11
                LDA     _fcc_img0
                TAX
                CLC
                ADC     #5
                STA     _fcc_img0
_for_decl_typedef_L11
                STZ     _fcc_img2
                LDA     #10
                STA     _fcc_img5
_for_decl_typedef_L12
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDX     _fcc_img2
                LDA     _fcc_img5
                STA     _fcc_tmp_b
                TXA
                CMP     _fcc_tmp_b
                BCS     _for_decl_typedef_L14
                LDA     _fcc_img0
                INC
                STA     _fcc_img0
_for_decl_typedef_L13
                LDA     _fcc_img2
                TAX
                CLC
                ADC     #5
                STA     _fcc_img2
                BRA     _for_decl_typedef_L12
_for_decl_typedef_L14
                LDA     #$FFFD
                STA     _fcc_img3
_for_decl_typedef_L15
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img3
                CMP     #0
                BPL     _for_decl_typedef_L17
                LDA     _fcc_img0
                TAX
                CLC
                ADC     #1
                STA     _fcc_img0
_for_decl_typedef_L16
                INC     _fcc_img3
                BRA     _for_decl_typedef_L15
_for_decl_typedef_L17
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #word
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0+2
                STA     _fcc_img8
                LDA     _fcc_fpr0
                STA     _fcc_img7
_for_decl_typedef_L18
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     [_fcc_img7]
                AND     #$00FF
                CMP     #0
                BEQ     _for_decl_typedef_L20
                LDA     _fcc_img0
                TAX
                INC
                STA     _fcc_img0
_for_decl_typedef_L19
                LDA     _fcc_img8
                STA     _fcc_ptr+2
                LDA     _fcc_img7
                CLC
                ADC     #1
                STA     _fcc_img7
                BRA     _for_decl_typedef_L18
_for_decl_typedef_L20
                LDA     #0
                STA     _fcc_img4
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #pts
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0+2
                STA     35,S   ; fccstk d=0 b=35
                LDA     _fcc_fpr0
                STA     33,S   ; fccstk d=0 b=33
_for_decl_typedef_L21
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     35,S   ; fccstk d=0 b=35
                STA     _fcc_fpr0+2
                LDA     33,S   ; fccstk d=0 b=33
                STA     _fcc_fpr0
                LDA     #3
                ASL
                ASL
                CLC
                ADC     #pts
                STA     _fcc_fpr1
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                SBC     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BCS     _for_decl_typedef_L23
                LDA     _fcc_img4
                PHA
                LDY     #2
                LDA     [_fcc_fpr0],Y
                PHA
                LDA     [_fcc_fpr0]
                STA     _fcc_tmp_b
                PLA
                SEC
                SBC     _fcc_tmp_b
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     _fcc_img4
_for_decl_typedef_L22
                LDA     35,S   ; fccstk d=0 b=35
                STA     _fcc_ptr+2
                LDA     33,S   ; fccstk d=0 b=33
                CLC
                ADC     #4
                STA     33,S   ; fccstk d=0 b=33
                BRA     _for_decl_typedef_L21
_for_decl_typedef_L23
                LDA     _fcc_img4
                CMP     #3
                BNE     _for_decl_typedef_L24
                LDA     _fcc_img0
                CLC
                ADC     #5
                STA     _fcc_img0
_for_decl_typedef_L24
                LDA     1,S   ; fccstk d=0 b=1
                CMP     #100
                BNE     _for_decl_typedef_L25
                LDA     _fcc_img0
                CLC
                ADC     #5
                STA     _fcc_img0
_for_decl_typedef_L25
                LDA     _fcc_img6
                TAX
                CMP     #15
                BNE     _for_decl_typedef_L26
                LDA     _fcc_img0
                TAX
                CLC
                ADC     #9
                STA     _fcc_img0
_for_decl_typedef_L26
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
main_FRAMESIZE   EQU     36
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
