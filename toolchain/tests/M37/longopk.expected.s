                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from longopk.c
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
                STA     _fcc_img5
                TAY
                JSR     _fcc_long_from_int
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     #0
                STA     _fcc_img0
                LDA     #0
                STA     _fcc_img2
                LDA     #0
                STA     _fcc_img1
_longopk_L0
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img1
                SEC
                SBC     #10
                BVC     _longopk_L3
                EOR     #$8000
_longopk_L3
                BMI     *+5
                BRL     _longopk_L2
                LDA     _fcc_img1
                ASL
                ASL
                TAX
                LDA:    vals+2,X
                STA     _fcc_long_hi
                LDA:    vals,X
                STA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img8
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                AND     #32
                STZ     _fcc_long_hi
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$0020
                STA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_and
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L5
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L4
_longopk_L5
                INC     _fcc_img0
_longopk_L4
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                ORA     #32
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$0020
                STA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_or
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L7
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L6
_longopk_L7
                INC     _fcc_img0
_longopk_L6
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                EOR     #32
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$0020
                STA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_xor
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L9
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L8
_longopk_L9
                INC     _fcc_img0
_longopk_L8
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                CLC
                ADC     #32
                BCC     _longopk_L10
                INC     _fcc_long_hi
_longopk_L10
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$0020
                STA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L12
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L11
_longopk_L12
                INC     _fcc_img0
_longopk_L11
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                SEC
                SBC     #32
                BCS     _longopk_L13
                DEC     _fcc_long_hi
_longopk_L13
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$0020
                STA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_sub
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L15
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L14
_longopk_L15
                INC     _fcc_img0
_longopk_L14
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                AND     #65503
                STZ     _fcc_long_hi
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$FFDF
                STA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_and
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L17
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L16
_longopk_L17
                INC     _fcc_img0
_longopk_L16
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                ORA     #65503
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$FFDF
                STA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_or
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L19
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L18
_longopk_L19
                INC     _fcc_img0
_longopk_L18
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                EOR     #65503
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$FFDF
                STA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_xor
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L21
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L20
_longopk_L21
                INC     _fcc_img0
_longopk_L20
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                CLC
                ADC     #65503
                BCC     _longopk_L22
                INC     _fcc_long_hi
_longopk_L22
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$FFDF
                STA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L24
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L23
_longopk_L24
                INC     _fcc_img0
_longopk_L23
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                SEC
                SBC     #65503
                BCS     _longopk_L25
                DEC     _fcc_long_hi
_longopk_L25
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$FFDF
                STA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_sub
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L27
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L26
_longopk_L27
                INC     _fcc_img0
_longopk_L26
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                AND     #0
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$0000
                STA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_and
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L29
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L28
_longopk_L29
                INC     _fcc_img0
_longopk_L28
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAX
                LDA     _fcc_long_hi
                ORA     #65535
                STA     _fcc_long_hi
                TXA
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$0000
                STA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_or
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L31
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L30
_longopk_L31
                INC     _fcc_img0
_longopk_L30
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAX
                LDA     _fcc_long_hi
                EOR     #65535
                STA     _fcc_long_hi
                TXA
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$0000
                STA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_xor
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L33
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L32
_longopk_L33
                INC     _fcc_img0
_longopk_L32
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                CLC
                ADC     #0
                TAX
                LDA     _fcc_long_hi
                ADC     #65535
                STA     _fcc_long_hi
                TXA
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$0000
                STA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L35
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L34
_longopk_L35
                INC     _fcc_img0
_longopk_L34
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                SEC
                SBC     #0
                TAX
                LDA     _fcc_long_hi
                SBC     #65535
                STA     _fcc_long_hi
                TXA
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$0000
                STA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_sub
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L37
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L36
_longopk_L37
                INC     _fcc_img0
_longopk_L36
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                AND     #65503
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFDF
                STA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_and
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L39
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L38
_longopk_L39
                INC     _fcc_img0
_longopk_L38
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                ORA     #65503
                TAX
                LDA     _fcc_long_hi
                ORA     #65535
                STA     _fcc_long_hi
                TXA
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFDF
                STA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_or
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L41
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L40
_longopk_L41
                INC     _fcc_img0
_longopk_L40
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                EOR     #65503
                TAX
                LDA     _fcc_long_hi
                EOR     #65535
                STA     _fcc_long_hi
                TXA
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFDF
                STA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_xor
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L43
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L42
_longopk_L43
                INC     _fcc_img0
_longopk_L42
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                CLC
                ADC     #65503
                TAX
                LDA     _fcc_long_hi
                ADC     #65535
                STA     _fcc_long_hi
                TXA
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFDF
                STA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L45
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L44
_longopk_L45
                INC     _fcc_img0
_longopk_L44
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                SEC
                SBC     #65503
                TAX
                LDA     _fcc_long_hi
                SBC     #65535
                STA     _fcc_long_hi
                TXA
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFDF
                STA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_sub
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L47
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L46
_longopk_L47
                INC     _fcc_img0
_longopk_L46
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                AND     #255
                TAX
                LDA     _fcc_long_hi
                AND     #255
                STA     _fcc_long_hi
                TXA
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$00FF
                STA     _fcc_long_hi
                LDA     #$00FF
                STA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_and
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L49
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L48
_longopk_L49
                INC     _fcc_img0
_longopk_L48
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                ORA     #255
                TAX
                LDA     _fcc_long_hi
                ORA     #255
                STA     _fcc_long_hi
                TXA
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$00FF
                STA     _fcc_long_hi
                LDA     #$00FF
                STA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_or
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L51
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L50
_longopk_L51
                INC     _fcc_img0
_longopk_L50
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                EOR     #255
                TAX
                LDA     _fcc_long_hi
                EOR     #255
                STA     _fcc_long_hi
                TXA
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$00FF
                STA     _fcc_long_hi
                LDA     #$00FF
                STA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_xor
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L53
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L52
_longopk_L53
                INC     _fcc_img0
_longopk_L52
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                CLC
                ADC     #255
                TAX
                LDA     _fcc_long_hi
                ADC     #255
                STA     _fcc_long_hi
                TXA
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$00FF
                STA     _fcc_long_hi
                LDA     #$00FF
                STA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L55
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L54
_longopk_L55
                INC     _fcc_img0
_longopk_L54
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                SEC
                SBC     #255
                TAX
                LDA     _fcc_long_hi
                SBC     #255
                STA     _fcc_long_hi
                TXA
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$00FF
                STA     _fcc_long_hi
                LDA     #$00FF
                STA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_sub
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L57
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L56
_longopk_L57
                INC     _fcc_img0
_longopk_L56
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                AND     #0
                STZ     _fcc_long_hi
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$0000
                STA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_and
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L59
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L58
_longopk_L59
                INC     _fcc_img0
_longopk_L58
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$0000
                STA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_or
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L61
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L60
_longopk_L61
                INC     _fcc_img0
_longopk_L60
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$0000
                STA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_xor
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L63
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L62
_longopk_L63
                INC     _fcc_img0
_longopk_L62
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$0000
                STA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L65
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L64
_longopk_L65
                INC     _fcc_img0
_longopk_L64
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$0000
                STA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_sub
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L67
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L66
_longopk_L67
                INC     _fcc_img0
_longopk_L66
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                AND     #1
                STZ     _fcc_long_hi
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$0001
                STA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_and
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L69
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L68
_longopk_L69
                INC     _fcc_img0
_longopk_L68
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                ORA     #1
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$0001
                STA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_or
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L71
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L70
_longopk_L71
                INC     _fcc_img0
_longopk_L70
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                EOR     #1
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$0001
                STA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_xor
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L73
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L72
_longopk_L73
                INC     _fcc_img0
_longopk_L72
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                CLC
                ADC     #1
                BCC     _longopk_L74
                INC     _fcc_long_hi
_longopk_L74
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$0001
                STA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L76
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L75
_longopk_L76
                INC     _fcc_img0
_longopk_L75
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                SEC
                SBC     #1
                BCS     _longopk_L77
                DEC     _fcc_long_hi
_longopk_L77
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$0001
                STA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_sub
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L79
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L78
_longopk_L79
                INC     _fcc_img0
_longopk_L78
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                STZ     _fcc_long_hi
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$FFFF
                STA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_and
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L81
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L80
_longopk_L81
                INC     _fcc_img0
_longopk_L80
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                ORA     #65535
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$FFFF
                STA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_or
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L83
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L82
_longopk_L83
                INC     _fcc_img0
_longopk_L82
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                EOR     #65535
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$FFFF
                STA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_xor
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L85
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L84
_longopk_L85
                INC     _fcc_img0
_longopk_L84
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                CLC
                ADC     #65535
                BCC     _longopk_L86
                INC     _fcc_long_hi
_longopk_L86
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$FFFF
                STA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L88
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L87
_longopk_L88
                INC     _fcc_img0
_longopk_L87
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                SEC
                SBC     #65535
                BCS     _longopk_L89
                DEC     _fcc_long_hi
_longopk_L89
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$FFFF
                STA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_sub
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L91
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L90
_longopk_L91
                INC     _fcc_img0
_longopk_L90
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                AND     #0
                TAX
                LDA     _fcc_long_hi
                AND     #1
                STA     _fcc_long_hi
                TXA
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$0000
                STA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_and
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L93
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L92
_longopk_L93
                INC     _fcc_img0
_longopk_L92
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAX
                LDA     _fcc_long_hi
                ORA     #1
                STA     _fcc_long_hi
                TXA
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$0000
                STA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_or
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L95
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L94
_longopk_L95
                INC     _fcc_img0
_longopk_L94
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAX
                LDA     _fcc_long_hi
                EOR     #1
                STA     _fcc_long_hi
                TXA
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$0000
                STA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_xor
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L97
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L96
_longopk_L97
                INC     _fcc_img0
_longopk_L96
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                CLC
                ADC     #0
                TAX
                LDA     _fcc_long_hi
                ADC     #1
                STA     _fcc_long_hi
                TXA
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$0000
                STA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L99
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L98
_longopk_L99
                INC     _fcc_img0
_longopk_L98
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                SEC
                SBC     #0
                TAX
                LDA     _fcc_long_hi
                SBC     #1
                STA     _fcc_long_hi
                TXA
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$0000
                STA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_sub
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L101
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L100
_longopk_L101
                INC     _fcc_img0
_longopk_L100
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                AND     #32768
                TAX
                LDA     _fcc_long_hi
                AND     #4660
                STA     _fcc_long_hi
                TXA
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$1234
                STA     _fcc_long_hi
                LDA     #$8000
                STA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_and
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L103
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L102
_longopk_L103
                INC     _fcc_img0
_longopk_L102
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                ORA     #32768
                TAX
                LDA     _fcc_long_hi
                ORA     #4660
                STA     _fcc_long_hi
                TXA
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$1234
                STA     _fcc_long_hi
                LDA     #$8000
                STA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_or
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L105
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L104
_longopk_L105
                INC     _fcc_img0
_longopk_L104
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                EOR     #32768
                TAX
                LDA     _fcc_long_hi
                EOR     #4660
                STA     _fcc_long_hi
                TXA
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$1234
                STA     _fcc_long_hi
                LDA     #$8000
                STA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_xor
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L107
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L106
_longopk_L107
                INC     _fcc_img0
_longopk_L106
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                CLC
                ADC     #32768
                TAX
                LDA     _fcc_long_hi
                ADC     #4660
                STA     _fcc_long_hi
                TXA
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$1234
                STA     _fcc_long_hi
                LDA     #$8000
                STA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L109
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L108
_longopk_L109
                INC     _fcc_img0
_longopk_L108
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                SEC
                SBC     #32768
                TAX
                LDA     _fcc_long_hi
                SBC     #4660
                STA     _fcc_long_hi
                TXA
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$1234
                STA     _fcc_long_hi
                LDA     #$8000
                STA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_sub
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L111
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L110
_longopk_L111
                INC     _fcc_img0
_longopk_L110
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                AND     #65534
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$FFFE
                STA     _fcc_img9
                TAY
                JSR     _fcc_long_from_int
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_and
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L113
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L112
_longopk_L113
                INC     _fcc_img0
_longopk_L112
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                ORA     #65534
                TAX
                LDA     _fcc_long_hi
                ORA     #65535
                STA     _fcc_long_hi
                TXA
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$FFFE
                STA     _fcc_img9
                TAY
                JSR     _fcc_long_from_int
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_or
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L115
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L114
_longopk_L115
                INC     _fcc_img0
_longopk_L114
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                EOR     #65534
                TAX
                LDA     _fcc_long_hi
                EOR     #65535
                STA     _fcc_long_hi
                TXA
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$FFFE
                STA     _fcc_img9
                TAY
                JSR     _fcc_long_from_int
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_xor
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L117
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L116
_longopk_L117
                INC     _fcc_img0
_longopk_L116
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                CLC
                ADC     #65534
                TAX
                LDA     _fcc_long_hi
                ADC     #65535
                STA     _fcc_long_hi
                TXA
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$FFFE
                STA     _fcc_img9
                TAY
                JSR     _fcc_long_from_int
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L119
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L118
_longopk_L119
                INC     _fcc_img0
_longopk_L118
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                SEC
                SBC     #65534
                TAX
                LDA     _fcc_long_hi
                SBC     #65535
                STA     _fcc_long_hi
                TXA
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$FFFE
                STA     _fcc_img9
                TAY
                JSR     _fcc_long_from_int
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_sub
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L121
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L120
_longopk_L121
                INC     _fcc_img0
_longopk_L120
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$FFFF
                STA     _fcc_img9
                TAY
                JSR     _fcc_long_from_int
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_and
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L123
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L122
_longopk_L123
                INC     _fcc_img0
_longopk_L122
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                ORA     #65535
                TAX
                LDA     _fcc_long_hi
                ORA     #65535
                STA     _fcc_long_hi
                TXA
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$FFFF
                STA     _fcc_img9
                TAY
                JSR     _fcc_long_from_int
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_or
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L125
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L124
_longopk_L125
                INC     _fcc_img0
_longopk_L124
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                EOR     #65535
                TAX
                LDA     _fcc_long_hi
                EOR     #65535
                STA     _fcc_long_hi
                TXA
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$FFFF
                STA     _fcc_img9
                TAY
                JSR     _fcc_long_from_int
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_xor
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L127
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L126
_longopk_L127
                INC     _fcc_img0
_longopk_L126
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                CLC
                ADC     #65535
                TAX
                LDA     _fcc_long_hi
                ADC     #65535
                STA     _fcc_long_hi
                TXA
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$FFFF
                STA     _fcc_img9
                TAY
                JSR     _fcc_long_from_int
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L129
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L128
_longopk_L129
                INC     _fcc_img0
_longopk_L128
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                SEC
                SBC     #65535
                TAX
                LDA     _fcc_long_hi
                SBC     #65535
                STA     _fcc_long_hi
                TXA
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$FFFF
                STA     _fcc_img9
                TAY
                JSR     _fcc_long_from_int
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_sub
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L131
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L130
_longopk_L131
                INC     _fcc_img0
_longopk_L130
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                STZ     _fcc_long_hi
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #65535
                STA     _fcc_img9
                TAY
                LDA     #0
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_and
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L133
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L132
_longopk_L133
                INC     _fcc_img0
_longopk_L132
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                ORA     #65535
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #65535
                STA     _fcc_img9
                TAY
                LDA     #0
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_or
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L135
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L134
_longopk_L135
                INC     _fcc_img0
_longopk_L134
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                EOR     #65535
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #65535
                STA     _fcc_img9
                TAY
                LDA     #0
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_xor
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L137
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L136
_longopk_L137
                INC     _fcc_img0
_longopk_L136
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                CLC
                ADC     #65535
                BCC     _longopk_L138
                INC     _fcc_long_hi
_longopk_L138
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #65535
                STA     _fcc_img9
                TAY
                LDA     #0
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L140
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L139
_longopk_L140
                INC     _fcc_img0
_longopk_L139
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                SEC
                SBC     #65535
                BCS     _longopk_L141
                DEC     _fcc_long_hi
_longopk_L141
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #65535
                STA     _fcc_img9
                TAY
                LDA     #0
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_sub
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L143
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L142
_longopk_L143
                INC     _fcc_img0
_longopk_L142
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                AND     #255
                STZ     _fcc_long_hi
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #255
                STA     _fcc_img9
                TAY
                JSR     _fcc_long_from_int
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_and
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L145
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L144
_longopk_L145
                INC     _fcc_img0
_longopk_L144
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                ORA     #255
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #255
                STA     _fcc_img9
                TAY
                JSR     _fcc_long_from_int
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_or
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L147
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L146
_longopk_L147
                INC     _fcc_img0
_longopk_L146
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                EOR     #255
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #255
                STA     _fcc_img9
                TAY
                JSR     _fcc_long_from_int
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_xor
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L149
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L148
_longopk_L149
                INC     _fcc_img0
_longopk_L148
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                CLC
                ADC     #255
                BCC     _longopk_L150
                INC     _fcc_long_hi
_longopk_L150
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #255
                STA     _fcc_img9
                TAY
                JSR     _fcc_long_from_int
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L152
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L151
_longopk_L152
                INC     _fcc_img0
_longopk_L151
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                SEC
                SBC     #255
                BCS     _longopk_L153
                DEC     _fcc_long_hi
_longopk_L153
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #255
                STA     _fcc_img9
                TAY
                JSR     _fcc_long_from_int
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_sub
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L155
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L154
_longopk_L155
                INC     _fcc_img0
_longopk_L154
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                AND     #32768
                STZ     _fcc_long_hi
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$8000
                STA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_and
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L157
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L156
_longopk_L157
                INC     _fcc_img0
_longopk_L156
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                ORA     #32768
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$8000
                STA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_or
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L159
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L158
_longopk_L159
                INC     _fcc_img0
_longopk_L158
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                EOR     #32768
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$8000
                STA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_xor
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L161
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L160
_longopk_L161
                INC     _fcc_img0
_longopk_L160
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                CLC
                ADC     #32768
                BCC     _longopk_L162
                INC     _fcc_long_hi
_longopk_L162
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$8000
                STA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L164
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L163
_longopk_L164
                INC     _fcc_img0
_longopk_L163
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                SEC
                SBC     #32768
                BCS     _longopk_L165
                DEC     _fcc_long_hi
_longopk_L165
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$8000
                STA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_sub
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L167
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L166
_longopk_L167
                INC     _fcc_img0
_longopk_L166
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAX
                LDA     _fcc_long_hi
                AND     #32767
                STA     _fcc_long_hi
                TXA
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$7FFF
                STA     _fcc_long_hi
                LDA     #$FFFF
                STA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_and
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L169
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L168
_longopk_L169
                INC     _fcc_img0
_longopk_L168
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                ORA     #65535
                TAX
                LDA     _fcc_long_hi
                ORA     #32767
                STA     _fcc_long_hi
                TXA
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$7FFF
                STA     _fcc_long_hi
                LDA     #$FFFF
                STA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_or
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L171
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L170
_longopk_L171
                INC     _fcc_img0
_longopk_L170
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                EOR     #65535
                TAX
                LDA     _fcc_long_hi
                EOR     #32767
                STA     _fcc_long_hi
                TXA
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$7FFF
                STA     _fcc_long_hi
                LDA     #$FFFF
                STA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_xor
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L173
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L172
_longopk_L173
                INC     _fcc_img0
_longopk_L172
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                CLC
                ADC     #65535
                TAX
                LDA     _fcc_long_hi
                ADC     #32767
                STA     _fcc_long_hi
                TXA
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$7FFF
                STA     _fcc_long_hi
                LDA     #$FFFF
                STA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L175
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L174
_longopk_L175
                INC     _fcc_img0
_longopk_L174
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                SEC
                SBC     #65535
                TAX
                LDA     _fcc_long_hi
                SBC     #32767
                STA     _fcc_long_hi
                TXA
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$7FFF
                STA     _fcc_long_hi
                LDA     #$FFFF
                STA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_sub
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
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
                CMP     _fcc_long_b_lo
                BNE     _longopk_L177
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longopk_L176
_longopk_L177
                INC     _fcc_img0
_longopk_L176
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
_longopk_L1
                INC     _fcc_img1
                BRL     _longopk_L0
_longopk_L2
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #44572
                STX     _fcc_long_b_lo
                LDX     #58146
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _longopk_L178
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _longopk_L178
                LDA     _fcc_img2
                TAX
                CLC
                ADC     #22
                STA     _fcc_img2
_longopk_L178
                LDA     _fcc_img0
                BNE     _longopk_L179
                LDA     _fcc_img2
                TAX
                CLC
                ADC     #20
                STA     _fcc_img2
_longopk_L179
                LDA     _fcc_img2
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     26
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
