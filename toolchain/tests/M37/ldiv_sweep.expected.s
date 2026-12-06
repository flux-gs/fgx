                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from ldiv_sweep.c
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
                STA     _fcc_img2
                LDA     #0
                STA     _fcc_img0
_ldiv_sweep_L0
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img0
                TAX
                SEC
                SBC     #14
                BVC     _ldiv_sweep_L3
                EOR     #$8000
_ldiv_sweep_L3
                BMI     *+5
                BRL     _ldiv_sweep_L2
                LDA     #0
                STA     _fcc_img1
_ldiv_sweep_L4
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img1
                TAX
                SEC
                SBC     #14
                BVC     _ldiv_sweep_L7
                EOR     #$8000
_ldiv_sweep_L7
                BMI     *+5
                BRL     _ldiv_sweep_L6
                LDA     _fcc_img0
                ASL
                ASL
                TAX
                LDA:    un+2,X
                STA     _fcc_long_hi
                LDA:    un,X
                STA     _fcc_img11
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img12
                TYA
                LDA     _fcc_img1
                ASL
                ASL
                TAX
                LDA:    ud+2,X
                STA     _fcc_long_hi
                LDA:    ud,X
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     _fcc_img12
                STA     _fcc_long_hi
                LDA     _fcc_img11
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
                JSR     _fcc_long_divu
                STA     15,S   ; fccstk d=0 b=15
                TAY
                LDA     _fcc_long_hi
                STA     17,S   ; fccstk d=0 b=17
                TYA
                LDA     _fcc_img12
                STA     _fcc_long_hi
                LDA     _fcc_img11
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
                JSR     _fcc_long_modu
                STA     _fcc_img13
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img14
                TYA
                LDA     17,S   ; fccstk d=0 b=17
                STA     _fcc_long_hi
                LDA     15,S   ; fccstk d=0 b=15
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
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img14
                STA     _fcc_long_hi
                LDA     _fcc_img13
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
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
                BNE     _ldiv_sweep_L9
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _ldiv_sweep_L8
_ldiv_sweep_L9
                INC     _fcc_img2
_ldiv_sweep_L8
                LDA     _fcc_img14
                STA     _fcc_long_hi
                LDA     _fcc_img13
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
                CMP     _fcc_long_b_lo
                LDA     _fcc_long_hi
                SBC     _fcc_long_b_hi
                BCC     _ldiv_sweep_L10
                INC     _fcc_img2
_ldiv_sweep_L10
_ldiv_sweep_L5
                INC     _fcc_img1
                BRL     _ldiv_sweep_L4
_ldiv_sweep_L6
_ldiv_sweep_L1
                INC     _fcc_img0
                BRL     _ldiv_sweep_L0
_ldiv_sweep_L2
                LDA     #0
                STA     _fcc_img0
_ldiv_sweep_L11
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img0
                TAX
                SEC
                SBC     #11
                BVC     _ldiv_sweep_L14
                EOR     #$8000
_ldiv_sweep_L14
                BMI     *+5
                BRL     _ldiv_sweep_L13
                LDA     #0
                STA     _fcc_img1
_ldiv_sweep_L15
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img1
                TAX
                SEC
                SBC     #9
                BVC     _ldiv_sweep_L18
                EOR     #$8000
_ldiv_sweep_L18
                BMI     *+5
                BRL     _ldiv_sweep_L17
                LDA     _fcc_img0
                ASL
                ASL
                TAX
                LDA:    sn+2,X
                STA     _fcc_long_hi
                LDA:    sn,X
                STA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img10
                TYA
                LDA     _fcc_img1
                ASL
                ASL
                TAX
                LDA:    sd+2,X
                STA     _fcc_long_hi
                LDA:    sd,X
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_divs
                STA     31,S   ; fccstk d=0 b=31
                TAY
                LDA     _fcc_long_hi
                STA     33,S   ; fccstk d=0 b=33
                TYA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_mods
                STA     _fcc_img7
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img8
                TYA
                LDA     33,S   ; fccstk d=0 b=33
                STA     _fcc_long_hi
                LDA     31,S   ; fccstk d=0 b=31
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_mul
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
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
                CMP     _fcc_long_b_lo
                BNE     _ldiv_sweep_L20
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _ldiv_sweep_L19
_ldiv_sweep_L20
                INC     _fcc_img2
_ldiv_sweep_L19
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                LDX     #0
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _ldiv_sweep_L22
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _ldiv_sweep_L21
_ldiv_sweep_L22
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                LDX     #0
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_lts
                PHA
                LDA     _fcc_img10
                STA     _fcc_long_hi
                LDA     _fcc_img9
                LDX     #0
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_lts
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BEQ     _ldiv_sweep_L21
                INC     _fcc_img2
_ldiv_sweep_L21
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                LDX     #0
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                LDA     _fcc_long_hi
                SBC     _fcc_long_b_hi
                BVC     _ldiv_sweep_L26
                EOR     #$8000
_ldiv_sweep_L26
                BPL     _ldiv_sweep_L24
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
                JSR     _fcc_long_neg
                BRA     _ldiv_sweep_L25
_ldiv_sweep_L24
                LDA     _fcc_img8
                STA     _fcc_long_hi
                LDA     _fcc_img7
_ldiv_sweep_L25
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #0
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                LDA     _fcc_long_hi
                SBC     _fcc_long_b_hi
                BVC     _ldiv_sweep_L29
                EOR     #$8000
_ldiv_sweep_L29
                BPL     _ldiv_sweep_L27
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                JSR     _fcc_long_neg
                BRA     _ldiv_sweep_L28
_ldiv_sweep_L27
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
_ldiv_sweep_L28
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                CMP     _fcc_long_b_lo
                LDA     _fcc_long_hi
                SBC     _fcc_long_b_hi
                BVC     _ldiv_sweep_L30
                EOR     #$8000
_ldiv_sweep_L30
                BMI     _ldiv_sweep_L23
                INC     _fcc_img2
_ldiv_sweep_L23
_ldiv_sweep_L16
                INC     _fcc_img1
                BRL     _ldiv_sweep_L15
_ldiv_sweep_L17
_ldiv_sweep_L12
                INC     _fcc_img0
                BRL     _ldiv_sweep_L11
_ldiv_sweep_L13
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$000A
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFF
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
                JSR     _fcc_long_divu
                LDX     #39321
                STX     _fcc_long_b_lo
                LDX     #6553
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _ldiv_sweep_L32
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _ldiv_sweep_L31
_ldiv_sweep_L32
                INC     _fcc_img2
_ldiv_sweep_L31
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFF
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
                JSR     _fcc_long_modu
                LDX     #5
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _ldiv_sweep_L34
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _ldiv_sweep_L33
_ldiv_sweep_L34
                INC     _fcc_img2
_ldiv_sweep_L33
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$5180
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     #$670E
                STA     _fcc_long_hi
                LDA     #$7240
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
                JSR     _fcc_long_divu
                LDX     #20011
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _ldiv_sweep_L36
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _ldiv_sweep_L35
_ldiv_sweep_L36
                INC     _fcc_img2
_ldiv_sweep_L35
                LDA     #$670E
                STA     _fcc_long_hi
                LDA     #$7240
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
                JSR     _fcc_long_modu
                LDX     #49600
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _ldiv_sweep_L38
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _ldiv_sweep_L37
_ldiv_sweep_L38
                INC     _fcc_img2
_ldiv_sweep_L37
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$003C
                STA     _fcc_img5
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$517F
                JSR     _fcc_long_neg
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_divs
                LDX     #64097
                STX     _fcc_long_b_lo
                LDX     #65535
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _ldiv_sweep_L40
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _ldiv_sweep_L39
_ldiv_sweep_L40
                INC     _fcc_img2
_ldiv_sweep_L39
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$517F
                JSR     _fcc_long_neg
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_mods
                LDX     #65477
                STX     _fcc_long_b_lo
                LDX     #65535
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _ldiv_sweep_L42
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _ldiv_sweep_L41
_ldiv_sweep_L42
                INC     _fcc_img2
_ldiv_sweep_L41
                LDA     _fcc_img2
                BNE     _ldiv_sweep_L43
                LDA     #42
                BRA     _ldiv_sweep_L44
_ldiv_sweep_L43
                LDA     _fcc_img2
_ldiv_sweep_L44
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
