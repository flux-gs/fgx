                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from cond_unsigned.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
                TSC
                SEC
                SBC     #main_FRAMESIZE
main_stkok        TCS
                STZ     _fcc_img0
                LDA     #1
                STA     _fcc_img1
                STZ     _fcc_img2
                LDA     _fcc_img1
                BEQ     _cond_unsigned_L0
                LDA     #49152
                BRA     _cond_unsigned_L1
_cond_unsigned_L0
                LDA     #24576
_cond_unsigned_L1
                STA     _fcc_img3
                TAY
                STZ     _fcc_img4
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                LDX     #49152
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _cond_unsigned_L3
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _cond_unsigned_L2
_cond_unsigned_L3
                LDA     _fcc_img0
                ORA     #1
                STA     _fcc_img0
_cond_unsigned_L2
                LDA     _fcc_img2
                BEQ     _cond_unsigned_L4
                LDA     #24576
                BRA     _cond_unsigned_L5
_cond_unsigned_L4
                LDA     u
_cond_unsigned_L5
                STA     _fcc_img3
                TAY
                STZ     _fcc_img4
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                LDX     #49152
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _cond_unsigned_L7
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _cond_unsigned_L6
_cond_unsigned_L7
                LDA     _fcc_img0
                ORA     #2
                STA     _fcc_img0
_cond_unsigned_L6
                LDA     _fcc_img1
                BEQ     _cond_unsigned_L8
                LDA     u
                BRA     _cond_unsigned_L9
_cond_unsigned_L8
                LDA     #5
_cond_unsigned_L9
                STA     _fcc_img3
                TAY
                STZ     _fcc_img4
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                LDX     #49152
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _cond_unsigned_L11
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _cond_unsigned_L10
_cond_unsigned_L11
                LDA     _fcc_img0
                TAX
                ORA     #4
                STA     _fcc_img0
_cond_unsigned_L10
                LDA     _fcc_img1
                CMP     #0
                BEQ     _cond_unsigned_L12
                LDA     neg
                BRA     _cond_unsigned_L13
_cond_unsigned_L12
                LDA     #3
_cond_unsigned_L13
                STA     _fcc_img5
                TAY
                JSR     _fcc_long_from_int
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #65534
                STX     _fcc_long_b_lo
                LDX     #65535
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _cond_unsigned_L15
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _cond_unsigned_L14
_cond_unsigned_L15
                LDA     _fcc_img0
                TAX
                ORA     #8
                STA     _fcc_img0
_cond_unsigned_L14
                LDA     _fcc_img1
                CMP     #0
                BEQ     _cond_unsigned_L16
                LDA     neg
                BRA     _cond_unsigned_L17
_cond_unsigned_L16
                LDA     ch
                AND     #$00FF
_cond_unsigned_L17
                STA     _fcc_img5
                TAY
                JSR     _fcc_long_from_int
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #65534
                STX     _fcc_long_b_lo
                LDX     #65535
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _cond_unsigned_L19
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _cond_unsigned_L18
_cond_unsigned_L19
                LDA     _fcc_img0
                TAX
                ORA     #16
                STA     _fcc_img0
_cond_unsigned_L18
                LDA     _fcc_img2
                CMP     #0
                BEQ     _cond_unsigned_L20
                LDA     neg
                BRA     _cond_unsigned_L21
_cond_unsigned_L20
                LDA     ch
                AND     #$00FF
_cond_unsigned_L21
                STA     _fcc_img5
                TAY
                JSR     _fcc_long_from_int
                LDA     _fcc_long_hi
                STA     _fcc_img6
                TYA
                LDA     _fcc_img6
                STA     _fcc_long_hi
                LDA     _fcc_img5
                LDX     #7
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _cond_unsigned_L23
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _cond_unsigned_L22
_cond_unsigned_L23
                LDA     _fcc_img0
                ORA     #32
                STA     _fcc_img0
_cond_unsigned_L22
                LDA     _fcc_img1
                BEQ     _cond_unsigned_L25
                LDA     neg
                BRA     _cond_unsigned_L26
_cond_unsigned_L25
                LDA     u
_cond_unsigned_L26
                TAX
                CMP     #5
                BCS     _cond_unsigned_L24
                LDA     _fcc_img0
                TAX
                ORA     #64
                STA     _fcc_img0
_cond_unsigned_L24
                LDA     #18
                JSR     _fcc_long_from_int
                STA     _fcc_long_hi
                LDA     #0
                PEI     _fcc_long_hi
                PHA
                LDA     _fcc_img1
                CMP     #0
                BEQ     _cond_unsigned_L27
                LDA     #49152
                BRA     _cond_unsigned_L28
_cond_unsigned_L27
                LDA     #24576
_cond_unsigned_L28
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
                JSR     _fcc_long_or
                STA     _fcc_img3
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img4
                TYA
                LDA     _fcc_img4
                STA     _fcc_long_hi
                LDA     _fcc_img3
                LDX     #49152
                STX     _fcc_long_b_lo
                LDX     #18
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _cond_unsigned_L30
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _cond_unsigned_L29
_cond_unsigned_L30
                LDA     _fcc_img0
                ORA     #128
                STA     _fcc_img0
_cond_unsigned_L29
                LDA     _fcc_img0
                BEQ     _cond_unsigned_L31
                LDA     _fcc_img0
                BRA     _cond_unsigned_L32
_cond_unsigned_L31
                LDA     #255
_cond_unsigned_L32
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                TYA
                RTL
main_FRAMESIZE   EQU     14
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
