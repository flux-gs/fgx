                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from shiftops.c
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
                STA     _fcc_img11
                TAY
                JSR     _fcc_long_from_int
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     #0
                STA     _fcc_img13
                TAY
                JSR     _fcc_long_from_int
                LDA     _fcc_long_hi
                STA     _fcc_img14
                TYA
                LDA     #0
                STA     9,S   ; fccstk d=0 b=9
                TAY
                JSR     _fcc_long_from_int
                LDA     _fcc_long_hi
                STA     11,S   ; fccstk d=0 b=11
                TYA
                LDA     #0
                STA     _fcc_img7
                TAY
                JSR     _fcc_long_from_int
                LDA     _fcc_long_hi
                STA     _fcc_img8
                TYA
                LDA     #0
                STA     _fcc_img4
                LDA     #0
                STA     _fcc_img6
                LDA     #0
                STA     _fcc_img5
_shiftops_L0
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img5
                TAX
                SEC
                SBC     #8
                BVC     _shiftops_L3
                EOR     #$8000
_shiftops_L3
                BMI     *+5
                BRL     _shiftops_L2
                LDA     #0
                STA     _fcc_img1
_shiftops_L4
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img1
                TAX
                SEC
                SBC     #32
                BVC     _shiftops_L7
                EOR     #$8000
_shiftops_L7
                BMI     *+5
                BRL     _shiftops_L6
                LDA     _fcc_img5
                ASL
                ASL
                TAX
                LDA:    vals+2,X
                STA     _fcc_long_hi
                LDA:    vals,X
                STA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img5
                ASL
                ASL
                TAX
                LDA:    vals+2,X
                STA     _fcc_long_hi
                LDA:    vals,X
                STA     21,S   ; fccstk d=0 b=21
                TAY
                LDA     _fcc_long_hi
                STA     23,S   ; fccstk d=0 b=23
                TYA
                LDA     _fcc_img12
                STA     _fcc_long_hi
                LDA     _fcc_img11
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
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img1
                JSR     _fcc_long_from_int
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_shl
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
                LDA     _fcc_img14
                STA     _fcc_long_hi
                LDA     _fcc_img13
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
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img1
                JSR     _fcc_long_from_int
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_shr
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img13
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img14
                TYA
                LDA     11,S   ; fccstk d=0 b=11
                STA     _fcc_long_hi
                LDA     9,S   ; fccstk d=0 b=9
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
                LDA     27,S   ; fccstk d=4 b=23
                STA     _fcc_long_hi
                LDA     25,S   ; fccstk d=4 b=21
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img1
                JSR     _fcc_long_from_int
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_shru
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     9,S   ; fccstk d=0 b=9
                TAY
                LDA     _fcc_long_hi
                STA     11,S   ; fccstk d=0 b=11
                TYA
_shiftops_L5
                INC     _fcc_img1
                BRL     _shiftops_L4
_shiftops_L6
_shiftops_L1
                INC     _fcc_img5
                BRL     _shiftops_L0
_shiftops_L2
                LDA     _fcc_img12
                STA     _fcc_long_hi
                LDA     _fcc_img11
                LDX     #38580
                STX     _fcc_long_b_lo
                LDX     #4428
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _shiftops_L8
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _shiftops_L8
                LDA     _fcc_img6
                CLC
                ADC     #8
                STA     _fcc_img6
_shiftops_L8
                LDA     _fcc_img14
                STA     _fcc_long_hi
                LDA     _fcc_img13
                LDX     #54747
                STX     _fcc_long_b_lo
                LDX     #28240
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _shiftops_L9
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _shiftops_L9
                LDA     _fcc_img6
                CLC
                ADC     #8
                STA     _fcc_img6
_shiftops_L9
                LDA     11,S   ; fccstk d=0 b=11
                STA     _fcc_long_hi
                LDA     9,S   ; fccstk d=0 b=9
                LDX     #44339
                STX     _fcc_long_b_lo
                LDX     #18475
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _shiftops_L10
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _shiftops_L10
                LDA     _fcc_img6
                TAX
                CLC
                ADC     #8
                STA     _fcc_img6
_shiftops_L10
                LDA     #0
                STA     _fcc_img5
_shiftops_L11
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img5
                SEC
                SBC     #10
                BVC     _shiftops_L14
                EOR     #$8000
_shiftops_L14
                BMI     *+5
                BRL     _shiftops_L13
                LDA     _fcc_img5
                ASL
                TAX
                LDA:    iv,X
                STA     _fcc_img2
                CMP     #$8000
                ROR
                STA     _fcc_img0
                LDA     #1
                STA     _fcc_img1
                LDA     _fcc_img2
                TAX
                LDA     _fcc_img1
                STA     _fcc_tmp_b
                TXA
                JSR     _fcc_shrs16
                STA     _fcc_img3
                LDA     _fcc_img0
                TAX
                LDA     _fcc_img3
                STA     _fcc_tmp_b
                TXA
                CMP     _fcc_tmp_b
                BEQ     _shiftops_L15
                INC     _fcc_img4
_shiftops_L15
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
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
                LDA     _fcc_img0
                LDX     #0
                STX     _fcc_long_hi
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img8
                TYA
                LDA     _fcc_img2
                CMP     #$8000
                ROR
                CMP     #$8000
                ROR
                STA     _fcc_img0
                LDA     #2
                STA     _fcc_img1
                LDA     _fcc_img2
                TAX
                LDA     _fcc_img1
                STA     _fcc_tmp_b
                TXA
                JSR     _fcc_shrs16
                STA     _fcc_img3
                LDA     _fcc_img0
                TAX
                LDA     _fcc_img3
                STA     _fcc_tmp_b
                TXA
                CMP     _fcc_tmp_b
                BEQ     _shiftops_L16
                INC     _fcc_img4
_shiftops_L16
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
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
                LDA     _fcc_img0
                LDX     #0
                STX     _fcc_long_hi
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img8
                TYA
                LDA     _fcc_img2
                CMP     #$8000
                ROR
                CMP     #$8000
                ROR
                CMP     #$8000
                ROR
                STA     _fcc_img0
                LDA     #3
                STA     _fcc_img1
                LDA     _fcc_img2
                TAX
                LDA     _fcc_img1
                STA     _fcc_tmp_b
                TXA
                JSR     _fcc_shrs16
                STA     _fcc_img3
                LDA     _fcc_img0
                TAX
                LDA     _fcc_img3
                STA     _fcc_tmp_b
                TXA
                CMP     _fcc_tmp_b
                BEQ     _shiftops_L17
                INC     _fcc_img4
_shiftops_L17
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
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
                LDA     _fcc_img0
                LDX     #0
                STX     _fcc_long_hi
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img8
                TYA
                LDA     _fcc_img2
                CMP     #$8000
                ROR
                CMP     #$8000
                ROR
                CMP     #$8000
                ROR
                CMP     #$8000
                ROR
                STA     _fcc_img0
                LDA     #4
                STA     _fcc_img1
                LDA     _fcc_img2
                TAX
                LDA     _fcc_img1
                STA     _fcc_tmp_b
                TXA
                JSR     _fcc_shrs16
                STA     _fcc_img3
                LDA     _fcc_img0
                TAX
                LDA     _fcc_img3
                STA     _fcc_tmp_b
                TXA
                CMP     _fcc_tmp_b
                BEQ     _shiftops_L18
                INC     _fcc_img4
_shiftops_L18
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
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
                LDA     _fcc_img0
                LDX     #0
                STX     _fcc_long_hi
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img8
                TYA
                LDA     _fcc_img2
                CMP     #$8000
                ROR
                CMP     #$8000
                ROR
                CMP     #$8000
                ROR
                CMP     #$8000
                ROR
                CMP     #$8000
                ROR
                STA     _fcc_img0
                LDA     #5
                STA     _fcc_img1
                LDA     _fcc_img2
                TAX
                LDA     _fcc_img1
                STA     _fcc_tmp_b
                TXA
                JSR     _fcc_shrs16
                STA     _fcc_img3
                LDA     _fcc_img0
                TAX
                LDA     _fcc_img3
                STA     _fcc_tmp_b
                TXA
                CMP     _fcc_tmp_b
                BEQ     _shiftops_L19
                INC     _fcc_img4
_shiftops_L19
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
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
                LDA     _fcc_img0
                LDX     #0
                STX     _fcc_long_hi
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img8
                TYA
                LDA     _fcc_img2
                CMP     #$8000
                ROR
                CMP     #$8000
                ROR
                CMP     #$8000
                ROR
                CMP     #$8000
                ROR
                CMP     #$8000
                ROR
                CMP     #$8000
                ROR
                STA     _fcc_img0
                LDA     #6
                STA     _fcc_img1
                LDA     _fcc_img2
                TAX
                LDA     _fcc_img1
                STA     _fcc_tmp_b
                TXA
                JSR     _fcc_shrs16
                STA     _fcc_img3
                LDA     _fcc_img0
                TAX
                LDA     _fcc_img3
                STA     _fcc_tmp_b
                TXA
                CMP     _fcc_tmp_b
                BEQ     _shiftops_L20
                INC     _fcc_img4
_shiftops_L20
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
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
                LDA     _fcc_img0
                LDX     #0
                STX     _fcc_long_hi
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img8
                TYA
                LDA     _fcc_img2
                CMP     #$8000
                ROR
                CMP     #$8000
                ROR
                CMP     #$8000
                ROR
                CMP     #$8000
                ROR
                CMP     #$8000
                ROR
                CMP     #$8000
                ROR
                CMP     #$8000
                ROR
                STA     _fcc_img0
                LDA     #7
                STA     _fcc_img1
                LDA     _fcc_img2
                TAX
                LDA     _fcc_img1
                STA     _fcc_tmp_b
                TXA
                JSR     _fcc_shrs16
                STA     _fcc_img3
                LDA     _fcc_img0
                TAX
                LDA     _fcc_img3
                STA     _fcc_tmp_b
                TXA
                CMP     _fcc_tmp_b
                BEQ     _shiftops_L21
                INC     _fcc_img4
_shiftops_L21
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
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
                LDA     _fcc_img0
                LDX     #0
                STX     _fcc_long_hi
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img8
                TYA
                LDA     _fcc_img2
                XBA
                AND     #$00FF
                EOR     #$0080
                SEC
                SBC     #$0080
                STA     _fcc_img0
                LDA     #8
                STA     _fcc_img1
                LDA     _fcc_img2
                TAX
                LDA     _fcc_img1
                STA     _fcc_tmp_b
                TXA
                JSR     _fcc_shrs16
                STA     _fcc_img3
                LDA     _fcc_img0
                TAX
                LDA     _fcc_img3
                STA     _fcc_tmp_b
                TXA
                CMP     _fcc_tmp_b
                BEQ     _shiftops_L22
                INC     _fcc_img4
_shiftops_L22
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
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
                LDA     _fcc_img0
                LDX     #0
                STX     _fcc_long_hi
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img8
                TYA
                LDA     _fcc_img2
                XBA
                AND     #$00FF
                EOR     #$0080
                SEC
                SBC     #$0080
                CMP     #$8000
                ROR
                STA     _fcc_img0
                LDA     #9
                STA     _fcc_img1
                LDA     _fcc_img2
                TAX
                LDA     _fcc_img1
                STA     _fcc_tmp_b
                TXA
                JSR     _fcc_shrs16
                STA     _fcc_img3
                LDA     _fcc_img0
                TAX
                LDA     _fcc_img3
                STA     _fcc_tmp_b
                TXA
                CMP     _fcc_tmp_b
                BEQ     _shiftops_L23
                INC     _fcc_img4
_shiftops_L23
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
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
                LDA     _fcc_img0
                LDX     #0
                STX     _fcc_long_hi
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img8
                TYA
                LDA     _fcc_img2
                XBA
                AND     #$00FF
                EOR     #$0080
                SEC
                SBC     #$0080
                CMP     #$8000
                ROR
                CMP     #$8000
                ROR
                STA     _fcc_img0
                LDA     #10
                STA     _fcc_img1
                LDA     _fcc_img2
                TAX
                LDA     _fcc_img1
                STA     _fcc_tmp_b
                TXA
                JSR     _fcc_shrs16
                STA     _fcc_img3
                LDA     _fcc_img0
                TAX
                LDA     _fcc_img3
                STA     _fcc_tmp_b
                TXA
                CMP     _fcc_tmp_b
                BEQ     _shiftops_L24
                INC     _fcc_img4
_shiftops_L24
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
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
                LDA     _fcc_img0
                LDX     #0
                STX     _fcc_long_hi
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img8
                TYA
                LDA     _fcc_img2
                XBA
                AND     #$00FF
                EOR     #$0080
                SEC
                SBC     #$0080
                CMP     #$8000
                ROR
                CMP     #$8000
                ROR
                CMP     #$8000
                ROR
                STA     _fcc_img0
                LDA     #11
                STA     _fcc_img1
                LDA     _fcc_img2
                TAX
                LDA     _fcc_img1
                STA     _fcc_tmp_b
                TXA
                JSR     _fcc_shrs16
                STA     _fcc_img3
                LDA     _fcc_img0
                TAX
                LDA     _fcc_img3
                STA     _fcc_tmp_b
                TXA
                CMP     _fcc_tmp_b
                BEQ     _shiftops_L25
                INC     _fcc_img4
_shiftops_L25
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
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
                LDA     _fcc_img0
                LDX     #0
                STX     _fcc_long_hi
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img8
                TYA
                LDA     _fcc_img2
                XBA
                AND     #$00FF
                EOR     #$0080
                SEC
                SBC     #$0080
                CMP     #$8000
                ROR
                CMP     #$8000
                ROR
                CMP     #$8000
                ROR
                CMP     #$8000
                ROR
                STA     _fcc_img0
                LDA     #12
                STA     _fcc_img1
                LDA     _fcc_img2
                TAX
                LDA     _fcc_img1
                STA     _fcc_tmp_b
                TXA
                JSR     _fcc_shrs16
                STA     _fcc_img3
                LDA     _fcc_img0
                TAX
                LDA     _fcc_img3
                STA     _fcc_tmp_b
                TXA
                CMP     _fcc_tmp_b
                BEQ     _shiftops_L26
                INC     _fcc_img4
_shiftops_L26
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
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
                LDA     _fcc_img0
                LDX     #0
                STX     _fcc_long_hi
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img8
                TYA
                LDA     _fcc_img2
                XBA
                AND     #$00FF
                EOR     #$0080
                SEC
                SBC     #$0080
                CMP     #$8000
                ROR
                CMP     #$8000
                ROR
                CMP     #$8000
                ROR
                CMP     #$8000
                ROR
                CMP     #$8000
                ROR
                STA     _fcc_img0
                LDA     #13
                STA     _fcc_img1
                LDA     _fcc_img2
                TAX
                LDA     _fcc_img1
                STA     _fcc_tmp_b
                TXA
                JSR     _fcc_shrs16
                STA     _fcc_img3
                LDA     _fcc_img0
                TAX
                LDA     _fcc_img3
                STA     _fcc_tmp_b
                TXA
                CMP     _fcc_tmp_b
                BEQ     _shiftops_L27
                INC     _fcc_img4
_shiftops_L27
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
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
                LDA     _fcc_img0
                LDX     #0
                STX     _fcc_long_hi
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img8
                TYA
                LDA     _fcc_img2
                XBA
                AND     #$00FF
                EOR     #$0080
                SEC
                SBC     #$0080
                CMP     #$8000
                ROR
                CMP     #$8000
                ROR
                CMP     #$8000
                ROR
                CMP     #$8000
                ROR
                CMP     #$8000
                ROR
                CMP     #$8000
                ROR
                STA     _fcc_img0
                LDA     #14
                STA     _fcc_img1
                LDA     _fcc_img2
                TAX
                LDA     _fcc_img1
                STA     _fcc_tmp_b
                TXA
                JSR     _fcc_shrs16
                STA     _fcc_img3
                LDA     _fcc_img0
                TAX
                LDA     _fcc_img3
                STA     _fcc_tmp_b
                TXA
                CMP     _fcc_tmp_b
                BEQ     _shiftops_L28
                INC     _fcc_img4
_shiftops_L28
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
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
                LDA     _fcc_img0
                LDX     #0
                STX     _fcc_long_hi
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img8
                TYA
                LDA     _fcc_img2
                XBA
                AND     #$00FF
                EOR     #$0080
                SEC
                SBC     #$0080
                CMP     #$8000
                ROR
                CMP     #$8000
                ROR
                CMP     #$8000
                ROR
                CMP     #$8000
                ROR
                CMP     #$8000
                ROR
                CMP     #$8000
                ROR
                CMP     #$8000
                ROR
                STA     _fcc_img0
                LDA     #15
                STA     _fcc_img1
                LDA     _fcc_img2
                TAX
                LDA     _fcc_img1
                STA     _fcc_tmp_b
                TXA
                JSR     _fcc_shrs16
                STA     _fcc_img3
                LDA     _fcc_img0
                TAX
                LDA     _fcc_img3
                STA     _fcc_tmp_b
                TXA
                CMP     _fcc_tmp_b
                BEQ     _shiftops_L29
                INC     _fcc_img4
_shiftops_L29
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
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
                LDA     _fcc_img0
                LDX     #0
                STX     _fcc_long_hi
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img8
                TYA
_shiftops_L12
                INC     _fcc_img5
                BRL     _shiftops_L11
_shiftops_L13
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                LDX     #24370
                STX     _fcc_long_b_lo
                LDX     #61102
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _shiftops_L30
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _shiftops_L30
                LDA     _fcc_img6
                TAX
                CLC
                ADC     #8
                STA     _fcc_img6
_shiftops_L30
                LDA     _fcc_img4
                BNE     _shiftops_L31
                LDA     _fcc_img6
                TAX
                CLC
                ADC     #6
                STA     _fcc_img6
_shiftops_L31
                LDA     #$FC18
                STA     _fcc_img5
                LDA     #$8000
                STA     _fcc_long_hi
                LDA     #$1234
                STA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     #$8000
                STA     _fcc_long_hi
                LDA     #$1234
                STA     21,S   ; fccstk d=0 b=21
                TAY
                LDA     _fcc_long_hi
                STA     23,S   ; fccstk d=0 b=23
                TYA
                LDA     _fcc_img5
                CMP     #$8000
                ROR
                CMP     #$8000
                ROR
                CMP     #$8000
                ROR
                CMP     #$FF83
                BEQ     *+5
                BRL     _shiftops_L32
                LDA     _fcc_img5
                XBA
                AND     #$00FF
                EOR     #$0080
                SEC
                SBC     #$0080
                CMP     #$8000
                ROR
                CMP     #$FFFE
                BEQ     *+5
                BRL     _shiftops_L32
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                LDX     _fcc_long_hi
                STA     _fcc_long_b_hi
                LDA     _fcc_long_hi
                LSR
                ROR     _fcc_long_b_hi
                LSR
                ROR     _fcc_long_b_hi
                LSR
                ROR     _fcc_long_b_hi
                LSR
                ROR     _fcc_long_b_hi
                LSR
                ROR     _fcc_long_b_hi
                LSR
                ROR     _fcc_long_b_hi
                LSR
                ROR     _fcc_long_b_hi
                LSR
                ROR     _fcc_long_b_hi
                LSR
                ROR     _fcc_long_b_hi
                CPX     #$8000
                BCC     _shiftops_L33
                ORA     #$FF80
_shiftops_L33
                STA     _fcc_long_hi
                LDA     _fcc_long_b_hi
                LDX     #9
                STX     _fcc_long_b_lo
                LDX     #65472
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _shiftops_L32
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _shiftops_L32
                LDA     23,S   ; fccstk d=0 b=23
                STA     _fcc_long_hi
                LDA     21,S   ; fccstk d=0 b=21
                STA     _fcc_long_b_hi
                LDA     _fcc_long_hi
                LSR
                ROR     _fcc_long_b_hi
                LSR
                ROR     _fcc_long_b_hi
                LSR
                ROR     _fcc_long_b_hi
                LSR
                ROR     _fcc_long_b_hi
                LSR
                ROR     _fcc_long_b_hi
                LSR
                ROR     _fcc_long_b_hi
                LSR
                ROR     _fcc_long_b_hi
                LSR
                ROR     _fcc_long_b_hi
                LSR
                ROR     _fcc_long_b_hi
                STA     _fcc_long_hi
                LDA     _fcc_long_b_hi
                LDX     #9
                STX     _fcc_long_b_lo
                LDX     #64
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _shiftops_L32
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _shiftops_L32
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                ASL
                ROL     _fcc_long_hi
                ASL
                ROL     _fcc_long_hi
                ASL
                ROL     _fcc_long_hi
                LDX     #37280
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _shiftops_L32
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _shiftops_L32
                LDA     _fcc_img6
                TAX
                CLC
                ADC     #4
                STA     _fcc_img6
_shiftops_L32
                LDA     _fcc_img6
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     38
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
