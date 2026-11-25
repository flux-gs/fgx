                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from addrarrfieldidx.c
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
_addrarrfieldidx_L0
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img0
                TAX
                SEC
                SBC     #3
                BVC     _addrarrfieldidx_L3
                EOR     #$8000
_addrarrfieldidx_L3
                BMI     *+5
                BRL     _addrarrfieldidx_L2
                LDA     _fcc_img0
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     #earr
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #4369
                STA     [_fcc_fpr0]
                LDA     _fcc_img0
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     #earr
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #8738
                LDY     #18
                STA     [_fcc_fpr0],Y
                LDA     #0
                STA     _fcc_img1
_addrarrfieldidx_L4
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img1
                TAX
                SEC
                SBC     #4
                BVC     _addrarrfieldidx_L7
                EOR     #$8000
_addrarrfieldidx_L7
                BPL     _addrarrfieldidx_L6
                LDA     _fcc_img0
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     #earr
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                INC
                INC
                STA     _fcc_fpr0
                LDA     _fcc_img1
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$0000
                STA     [_fcc_fpr0]
                TAX
                LDA     _fcc_long_hi
                LDY     #2
                STA     [_fcc_fpr0],Y
                TXA
_addrarrfieldidx_L5
                INC     _fcc_img1
                BRA     _addrarrfieldidx_L4
_addrarrfieldidx_L6
_addrarrfieldidx_L1
                INC     _fcc_img0
                BRL     _addrarrfieldidx_L0
_addrarrfieldidx_L2
                LDA     #1
                STA     _fcc_img0
                LDA     #2
                STA     _fcc_img1
                LDA     _fcc_img0
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     #earr
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                INC
                INC
                STA     _fcc_fpr0
                LDA     _fcc_img1
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img5
                LDA     _fcc_fpr0
                STA     _fcc_img4
                LDA     #$4433
                STA     _fcc_long_hi
                LDA     #$2211
                STA     [_fcc_img4]
                TAX
                LDA     _fcc_long_hi
                LDY     #2
                STA     [_fcc_img4],Y
                TXA
                LDA     #1
                ASL
                ASL
                INC
                ASL
                ASL
                CLC
                ADC     #earr
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                INC
                INC
                STA     _fcc_fpr0
                LDA     #2
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_long_hi
                LDA     [_fcc_fpr0]
                LDX     #8721
                STX     _fcc_long_b_lo
                LDX     #17459
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _addrarrfieldidx_L9
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _addrarrfieldidx_L8
_addrarrfieldidx_L9
                LDA     #2
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_addrarrfieldidx_L8
                LDA     #1
                ASL
                ASL
                INC
                ASL
                ASL
                CLC
                ADC     #earr
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                INC
                INC
                STA     _fcc_fpr0
                LDA     #0
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_long_hi
                LDA     [_fcc_fpr0]
                LDX     #0
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _addrarrfieldidx_L11
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _addrarrfieldidx_L10
_addrarrfieldidx_L11
                LDA     #3
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_addrarrfieldidx_L10
                LDA     #1
                ASL
                ASL
                INC
                ASL
                ASL
                CLC
                ADC     #earr
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                INC
                INC
                STA     _fcc_fpr0
                LDA     #3
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_long_hi
                LDA     [_fcc_fpr0]
                LDX     #0
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _addrarrfieldidx_L13
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _addrarrfieldidx_L12
_addrarrfieldidx_L13
                LDA     #4
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_addrarrfieldidx_L12
                LDA     #0
                ASL
                ASL
                CLC
                ADC     #0
                ASL
                ASL
                CLC
                ADC     #earr
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                INC
                INC
                STA     _fcc_fpr0
                LDA     #2
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_long_hi
                LDA     [_fcc_fpr0]
                LDX     #0
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _addrarrfieldidx_L15
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _addrarrfieldidx_L14
_addrarrfieldidx_L15
                LDA     #5
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_addrarrfieldidx_L14
                LDA     #2
                ASL
                ASL
                INC
                INC
                ASL
                ASL
                CLC
                ADC     #earr
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                INC
                INC
                STA     _fcc_fpr0
                LDA     #2
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_long_hi
                LDA     [_fcc_fpr0]
                LDX     #0
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _addrarrfieldidx_L17
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _addrarrfieldidx_L16
_addrarrfieldidx_L17
                LDA     #6
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_addrarrfieldidx_L16
                LDA     #1
                ASL
                ASL
                INC
                ASL
                ASL
                CLC
                ADC     #earr
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     [_fcc_fpr0]
                TAX
                CMP     #4369
                BEQ     _addrarrfieldidx_L18
                LDA     #7
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_addrarrfieldidx_L18
                LDA     #1
                ASL
                ASL
                INC
                ASL
                ASL
                CLC
                ADC     #earr
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDY     #18
                LDA     [_fcc_fpr0],Y
                TAX
                CMP     #8738
                BEQ     _addrarrfieldidx_L19
                LDA     #8
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_addrarrfieldidx_L19
                LDA     #0
                STA     _fcc_img0
                LDA     #0
                STA     _fcc_img1
                LDA     _fcc_img0
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     #earr
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                INC
                INC
                STA     _fcc_fpr0
                LDA     _fcc_img1
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img5
                LDA     _fcc_fpr0
                STA     _fcc_img4
                LDA     #$0A0B
                STA     _fcc_long_hi
                LDA     #$0C0D
                STA     [_fcc_img4]
                TAX
                LDA     _fcc_long_hi
                LDY     #2
                STA     [_fcc_img4],Y
                TXA
                LDA     #0
                ASL
                ASL
                CLC
                ADC     #0
                ASL
                ASL
                CLC
                ADC     #earr
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                INC
                INC
                STA     _fcc_fpr0
                LDA     #0
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_long_hi
                LDA     [_fcc_fpr0]
                LDX     #3085
                STX     _fcc_long_b_lo
                LDX     #2571
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _addrarrfieldidx_L21
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _addrarrfieldidx_L20
_addrarrfieldidx_L21
                LDA     #10
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_addrarrfieldidx_L20
                LDA     #0
                ASL
                ASL
                CLC
                ADC     #0
                ASL
                ASL
                CLC
                ADC     #earr
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     [_fcc_fpr0]
                TAX
                CMP     #4369
                BEQ     _addrarrfieldidx_L22
                LDA     #11
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_addrarrfieldidx_L22
                LDA     #2
                STA     _fcc_img0
                LDA     #3
                STA     _fcc_img1
                LDA     _fcc_img0
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     #earr
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                INC
                INC
                STA     _fcc_fpr0
                LDA     _fcc_img1
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img5
                LDA     _fcc_fpr0
                STA     _fcc_img4
                LDA     #$0E0F
                STA     _fcc_long_hi
                LDA     #$1011
                STA     [_fcc_img4]
                TAX
                LDA     _fcc_long_hi
                LDY     #2
                STA     [_fcc_img4],Y
                TXA
                LDA     #2
                ASL
                ASL
                INC
                INC
                ASL
                ASL
                CLC
                ADC     #earr
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                INC
                INC
                STA     _fcc_fpr0
                LDA     #3
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_long_hi
                LDA     [_fcc_fpr0]
                LDX     #4113
                STX     _fcc_long_b_lo
                LDX     #3599
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _addrarrfieldidx_L24
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _addrarrfieldidx_L23
_addrarrfieldidx_L24
                LDA     #12
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_addrarrfieldidx_L23
                LDA     #2
                ASL
                ASL
                INC
                INC
                ASL
                ASL
                CLC
                ADC     #earr
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDY     #18
                LDA     [_fcc_fpr0],Y
                TAX
                CMP     #8738
                BEQ     _addrarrfieldidx_L25
                LDA     #13
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_addrarrfieldidx_L25
                LDA     #1
                STA     _fcc_img0
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     #earr
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0+2
                STA     _fcc_img7
                LDA     _fcc_fpr0
                STA     _fcc_img6
                LDA     _fcc_img0
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     #earr
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                INC
                INC
                STA     _fcc_fpr0
                LDA     #3
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img5
                LDA     _fcc_fpr0
                STA     _fcc_img4
                LDA     _fcc_img5
                STA     _fcc_fpr0+2
                LDA     _fcc_img4
                STA     _fcc_fpr0
                LDA     _fcc_img7
                STA     _fcc_fpr1+2
                LDA     _fcc_img6
                INC
                INC
                STA     _fcc_fpr1
                LDA     #3
                ASL
                ASL
                CLC
                ADC     _fcc_fpr1
                STA     _fcc_fpr1
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BNE     _addrarrfieldidx_L27
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BEQ     _addrarrfieldidx_L26
_addrarrfieldidx_L27
                LDA     #20
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_addrarrfieldidx_L26
                LDA     #0
                STA     _fcc_img0
_addrarrfieldidx_L28
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img0
                TAX
                SEC
                SBC     #2
                BVC     _addrarrfieldidx_L31
                EOR     #$8000
_addrarrfieldidx_L31
                BMI     *+5
                BRL     _addrarrfieldidx_L30
                LDA     _fcc_img0
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     #harr
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #13107
                STA     [_fcc_fpr0]
                LDA     _fcc_img0
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     #harr
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #17476
                LDY     #14
                STA     [_fcc_fpr0],Y
                LDA     #0
                STA     _fcc_img1
_addrarrfieldidx_L32
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img1
                TAX
                SEC
                SBC     #3
                BVC     _addrarrfieldidx_L35
                EOR     #$8000
_addrarrfieldidx_L35
                BPL     _addrarrfieldidx_L34
                LDA     _fcc_img0
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     #harr
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                INC
                INC
                STA     _fcc_fpr0
                LDA     _fcc_img1
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img3
                LDA     _fcc_fpr0
                STA     _fcc_img2
                LDA     #0
                STA     [_fcc_img2]
                LDA     _fcc_img3
                STA     _fcc_fpr0+2
                LDA     _fcc_img2
                STA     _fcc_fpr0
                LDA     #0
                LDY     #2
                STA     [_fcc_fpr0],Y
_addrarrfieldidx_L33
                INC     _fcc_img1
                BRA     _addrarrfieldidx_L32
_addrarrfieldidx_L34
_addrarrfieldidx_L29
                INC     _fcc_img0
                BRL     _addrarrfieldidx_L28
_addrarrfieldidx_L30
                LDA     #1
                STA     _fcc_img0
                LDA     #2
                STA     _fcc_img1
                LDA     _fcc_img0
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     #harr
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                INC
                INC
                STA     _fcc_fpr0
                LDA     _fcc_img1
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img3
                LDA     _fcc_fpr0
                STA     _fcc_img2
                LDA     #21845
                STA     [_fcc_img2]
                LDA     #26214
                LDY     #2
                STA     [_fcc_img2],Y
                LDA     #2
                ASL
                ASL
                CLC
                ADC     #harr+18
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0+2
                STA     _fcc_img3
                LDA     _fcc_fpr0
                STA     _fcc_img2
                LDA     _fcc_img3
                STA     _fcc_fpr0+2
                LDA     _fcc_img2
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                TAX
                CMP     #21845
                BEQ     _addrarrfieldidx_L36
                LDA     #30
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_addrarrfieldidx_L36
                LDA     _fcc_img3
                STA     _fcc_fpr0+2
                LDA     _fcc_img2
                STA     _fcc_fpr0
                LDY     #2
                LDA     [_fcc_fpr0],Y
                TAX
                CMP     #26214
                BEQ     _addrarrfieldidx_L37
                LDA     #31
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_addrarrfieldidx_L37
                LDA     #0
                ASL
                ASL
                CLC
                ADC     #harr+18
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0+2
                STA     _fcc_img3
                LDA     _fcc_fpr0
                STA     _fcc_img2
                LDA     _fcc_img3
                STA     _fcc_fpr0+2
                LDA     _fcc_img2
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                BEQ     _addrarrfieldidx_L38
                LDA     #32
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_addrarrfieldidx_L38
                LDA     #1
                ASL
                ASL
                CLC
                ADC     #harr+18
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0+2
                STA     _fcc_img3
                LDA     _fcc_fpr0
                STA     _fcc_img2
                LDA     _fcc_img3
                STA     _fcc_fpr0+2
                LDA     _fcc_img2
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                BEQ     _addrarrfieldidx_L39
                LDA     #33
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_addrarrfieldidx_L39
                LDA     #2
                ASL
                ASL
                CLC
                ADC     #harr+2
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0+2
                STA     _fcc_img3
                LDA     _fcc_fpr0
                STA     _fcc_img2
                LDA     _fcc_img3
                STA     _fcc_fpr0+2
                LDA     _fcc_img2
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                BEQ     _addrarrfieldidx_L40
                LDA     #34
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_addrarrfieldidx_L40
                LDA     #1
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     #harr
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     [_fcc_fpr0]
                TAX
                CMP     #13107
                BEQ     _addrarrfieldidx_L41
                LDA     #35
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_addrarrfieldidx_L41
                LDA     #1
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     #harr
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDY     #14
                LDA     [_fcc_fpr0],Y
                TAX
                CMP     #17476
                BEQ     _addrarrfieldidx_L42
                LDA     #36
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_addrarrfieldidx_L42
                LDA     #42
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     16
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
