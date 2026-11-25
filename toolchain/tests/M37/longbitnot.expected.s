                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from longbitnot.c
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
                LDA     #$0080
                STA     _fcc_long_hi
                LDA     #$0000
                JSR     _fcc_long_not
                STA     _fcc_img0
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img1
                TYA
                LDA     _fcc_img1
                STA     _fcc_long_hi
                LDA     _fcc_img0
                LDX     #65535
                STX     _fcc_long_b_lo
                LDX     #65407
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _longbitnot_L1
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longbitnot_L0
_longbitnot_L1
                LDA     #1
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_longbitnot_L0
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$0001
                JSR     _fcc_long_not
                STA     _fcc_img0
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img1
                TYA
                LDA     _fcc_img1
                STA     _fcc_long_hi
                LDA     _fcc_img0
                LDX     #65534
                STX     _fcc_long_b_lo
                LDX     #65535
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _longbitnot_L3
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longbitnot_L2
_longbitnot_L3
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
_longbitnot_L2
                LDA     #$0080
                STA     _fcc_long_hi
                LDA     #$0010
                STA     hv
                TAY
                LDA     _fcc_long_hi
                STA     hv+2
                TYA
                LDA     hv+2
                STA     _fcc_long_hi
                LDA     hv
                LDX     #65535
                STX     _fcc_long_b_lo
                LDX     #65407
                STX     _fcc_long_b_hi
                JSR     _fcc_long_and
                STA     hv
                TAY
                LDA     _fcc_long_hi
                STA     hv+2
                TYA
                LDA     hv+2
                STA     _fcc_long_hi
                LDA     hv
                LDX     #16
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _longbitnot_L5
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longbitnot_L4
_longbitnot_L5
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
_longbitnot_L4
                LDA     #$0080
                STA     _fcc_long_hi
                LDA     #$0010
                STA     hv
                TAY
                LDA     _fcc_long_hi
                STA     hv+2
                TYA
                LDA     hv+2
                STA     _fcc_long_hi
                LDA     hv
                LDX     #65535
                STX     _fcc_long_b_lo
                LDX     #65407
                STX     _fcc_long_b_hi
                JSR     _fcc_long_and
                STA     hv
                TAY
                LDA     _fcc_long_hi
                STA     hv+2
                TYA
                LDA     hv+2
                STA     _fcc_long_hi
                LDA     hv
                LDX     #16
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _longbitnot_L7
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longbitnot_L6
_longbitnot_L7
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
_longbitnot_L6
                LDA     #$0080
                STA     _fcc_long_hi
                LDA     #$0010
                STA     lo
                TAY
                LDA     _fcc_long_hi
                STA     lo+2
                TYA
                LDA     lo+2
                STA     _fcc_long_hi
                LDA     lo
                LDX     #65519
                STX     _fcc_long_b_lo
                LDX     #65535
                STX     _fcc_long_b_hi
                JSR     _fcc_long_and
                STA     lo
                TAY
                LDA     _fcc_long_hi
                STA     lo+2
                TYA
                LDA     lo+2
                STA     _fcc_long_hi
                LDA     lo
                LDX     #0
                STX     _fcc_long_b_lo
                LDX     #128
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _longbitnot_L9
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longbitnot_L8
_longbitnot_L9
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
_longbitnot_L8
                LDA     #$0080
                STA     _fcc_long_hi
                LDA     #$0000
                STA     hv
                TAY
                LDA     _fcc_long_hi
                STA     hv+2
                TYA
                LDA     hv+2
                STA     _fcc_long_hi
                LDA     hv
                JSR     _fcc_long_not
                STA     _fcc_img0
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img1
                TYA
                LDA     _fcc_img1
                STA     _fcc_long_hi
                LDA     _fcc_img0
                LDX     #65535
                STX     _fcc_long_b_lo
                LDX     #65407
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _longbitnot_L11
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longbitnot_L10
_longbitnot_L11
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
_longbitnot_L10
                LDA     #$0F0F
                STA     _fcc_long_hi
                LDA     #$0F0F
                STA     hv
                TAY
                LDA     _fcc_long_hi
                STA     hv+2
                TYA
                LDA     hv+2
                STA     _fcc_long_hi
                LDA     hv
                JSR     _fcc_long_not
                STA     _fcc_img0
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img1
                TYA
                LDA     _fcc_img1
                STA     _fcc_long_hi
                LDA     _fcc_img0
                LDX     #61680
                STX     _fcc_long_b_lo
                LDX     #61680
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _longbitnot_L13
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longbitnot_L12
_longbitnot_L13
                LDA     #21
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_longbitnot_L12
                LDA     #$003C
                STA     _fcc_long_hi
                LDA     #$00FF
                STA     hv
                TAY
                LDA     _fcc_long_hi
                STA     hv+2
                TYA
                LDA     hv+2
                STA     _fcc_long_hi
                LDA     hv
                LDX     #65535
                STX     _fcc_long_b_lo
                LDX     #65475
                STX     _fcc_long_b_hi
                JSR     _fcc_long_and
                STA     hv
                TAY
                LDA     _fcc_long_hi
                STA     hv+2
                TYA
                LDA     hv+2
                STA     _fcc_long_hi
                LDA     hv
                LDX     #255
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _longbitnot_L15
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _longbitnot_L14
_longbitnot_L15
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
_longbitnot_L14
                LDA     #240
                STA     sh
                PHA
                LDA     #15
                EOR     #$FFFF
                STA     _fcc_tmp_b
                PLA
                AND     _fcc_tmp_b
                STA     sh
                TAX
                CMP     #240
                BEQ     _longbitnot_L16
                LDA     #40
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_longbitnot_L16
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
main_FRAMESIZE   EQU     4
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
