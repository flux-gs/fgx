                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from mul_var.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT _mul_var_iv
_mul_var_iv            ENT
                PEI     _fcc_fb
                TSC
_mul_var_iv_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     6+_mul_var_iv_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_mul_var_iv_FRAMESIZE   EQU     0
_mul_var_iv_STKGUARD    EQU     0
                FGX2_EXPORT _mul_var_uv
_mul_var_uv            ENT
                PEI     _fcc_fb
                TSC
_mul_var_uv_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     6+_mul_var_uv_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_mul_var_uv_FRAMESIZE   EQU     0
_mul_var_uv_STKGUARD    EQU     0
                FGX2_EXPORT _mul_var_lv
_mul_var_lv            ENT
                PEI     _fcc_fb
                TSC
_mul_var_lv_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     8+_mul_var_lv_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_long_hi
                LDA     6+_mul_var_lv_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_mul_var_lv_FRAMESIZE   EQU     0
_mul_var_lv_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
main_stkok
                LDA     #0
                PHA
                FGX2_FARCALL _mul_var_iv
                PLY
                PHA
                LDA     #1234
                PHA
                FGX2_FARCALL _mul_var_iv
                PLY
                STA     _fcc_tmp_b
                PLA
                JSR     _fcc_mul16
                CMP     #0
                BEQ     _mul_var_L0
                LDA     #1
                RTL
_mul_var_L0
                LDA     #1234
                PHA
                FGX2_FARCALL _mul_var_iv
                PLY
                PHA
                LDA     #0
                PHA
                FGX2_FARCALL _mul_var_iv
                PLY
                STA     _fcc_tmp_b
                PLA
                JSR     _fcc_mul16
                CMP     #0
                BEQ     _mul_var_L1
                LDA     #2
                RTL
_mul_var_L1
                LDA     #1
                PHA
                FGX2_FARCALL _mul_var_iv
                PLY
                PHA
                LDA     #$FFF9
                PHA
                FGX2_FARCALL _mul_var_iv
                PLY
                STA     _fcc_tmp_b
                PLA
                JSR     _fcc_mul16
                CMP     #$FFF9
                BEQ     _mul_var_L2
                LDA     #3
                RTL
_mul_var_L2
                LDA     #$FFF9
                PHA
                FGX2_FARCALL _mul_var_iv
                PLY
                PHA
                LDA     #1
                PHA
                FGX2_FARCALL _mul_var_iv
                PLY
                STA     _fcc_tmp_b
                PLA
                JSR     _fcc_mul16
                CMP     #$FFF9
                BEQ     _mul_var_L3
                LDA     #4
                RTL
_mul_var_L3
                LDA     #300
                PHA
                FGX2_FARCALL _mul_var_iv
                PLY
                PHA
                LDA     #300
                PHA
                FGX2_FARCALL _mul_var_iv
                PLY
                STA     _fcc_tmp_b
                PLA
                JSR     _fcc_mul16
                CMP     #24464
                BEQ     _mul_var_L4
                LDA     #5
                RTL
_mul_var_L4
                LDA     #$FFFF
                PHA
                FGX2_FARCALL _mul_var_iv
                PLY
                PHA
                LDA     #$FFFF
                PHA
                FGX2_FARCALL _mul_var_iv
                PLY
                STA     _fcc_tmp_b
                PLA
                JSR     _fcc_mul16
                CMP     #1
                BEQ     _mul_var_L5
                LDA     #6
                RTL
_mul_var_L5
                LDA     #$FFFD
                PHA
                FGX2_FARCALL _mul_var_iv
                PLY
                PHA
                LDA     #7
                PHA
                FGX2_FARCALL _mul_var_iv
                PLY
                STA     _fcc_tmp_b
                PLA
                JSR     _fcc_mul16
                CMP     #$FFEB
                BEQ     _mul_var_L6
                LDA     #7
                RTL
_mul_var_L6
                LDA     #7
                PHA
                FGX2_FARCALL _mul_var_iv
                PLY
                PHA
                LDA     #$FFFD
                PHA
                FGX2_FARCALL _mul_var_iv
                PLY
                STA     _fcc_tmp_b
                PLA
                JSR     _fcc_mul16
                CMP     #$FFEB
                BEQ     _mul_var_L7
                LDA     #8
                RTL
_mul_var_L7
                LDA     #65535
                PHA
                FGX2_FARCALL _mul_var_uv
                PLY
                PHA
                LDA     #65535
                PHA
                FGX2_FARCALL _mul_var_uv
                PLY
                STA     _fcc_tmp_b
                PLA
                JSR     _fcc_mul16
                CMP     #1
                BEQ     _mul_var_L8
                LDA     #9
                RTL
_mul_var_L8
                LDA     #12345
                PHA
                FGX2_FARCALL _mul_var_uv
                PLY
                PHA
                STZ     _fcc_long_hi
                LDA     #$D431
                PHA
                FGX2_FARCALL _mul_var_uv
                PLY
                STA     _fcc_tmp_b
                PLA
                JSR     _fcc_mul16
                CMP     #28393
                BEQ     _mul_var_L9
                LDA     #10
                RTL
_mul_var_L9
                STZ     _fcc_long_hi
                LDA     #$D431
                PHA
                FGX2_FARCALL _mul_var_uv
                PLY
                PHA
                LDA     #12345
                PHA
                FGX2_FARCALL _mul_var_uv
                PLY
                STA     _fcc_tmp_b
                PLA
                JSR     _fcc_mul16
                CMP     #28393
                BEQ     _mul_var_L10
                LDA     #11
                RTL
_mul_var_L10
                LDA     #32768
                PHA
                FGX2_FARCALL _mul_var_uv
                PLY
                PHA
                LDA     #2
                PHA
                FGX2_FARCALL _mul_var_uv
                PLY
                STA     _fcc_tmp_b
                PLA
                JSR     _fcc_mul16
                CMP     #0
                BEQ     _mul_var_L11
                LDA     #12
                RTL
_mul_var_L11
                LDA     #2
                PHA
                FGX2_FARCALL _mul_var_uv
                PLY
                PHA
                LDA     #32768
                PHA
                FGX2_FARCALL _mul_var_uv
                PLY
                STA     _fcc_tmp_b
                PLA
                JSR     _fcc_mul16
                CMP     #0
                BEQ     _mul_var_L12
                LDA     #13
                RTL
_mul_var_L12
                LDA     #255
                PHA
                FGX2_FARCALL _mul_var_uv
                PLY
                PHA
                LDA     #255
                PHA
                FGX2_FARCALL _mul_var_uv
                PLY
                STA     _fcc_tmp_b
                PLA
                JSR     _fcc_mul16
                CMP     #65025
                BEQ     _mul_var_L13
                LDA     #14
                RTL
_mul_var_L13
                LDA     #181
                PHA
                FGX2_FARCALL _mul_var_iv
                PLY
                PHA
                LDA     #181
                PHA
                FGX2_FARCALL _mul_var_iv
                PLY
                STA     _fcc_tmp_b
                PLA
                JSR     _fcc_mul16
                CMP     #32761
                BEQ     _mul_var_L14
                LDA     #15
                RTL
_mul_var_L14
                LDA     #32767
                PHA
                FGX2_FARCALL _mul_var_iv
                PLY
                PHA
                LDA     #3
                PHA
                FGX2_FARCALL _mul_var_iv
                PLY
                STA     _fcc_tmp_b
                PLA
                JSR     _fcc_mul16
                CMP     #32765
                BEQ     _mul_var_L15
                LDA     #16
                RTL
_mul_var_L15
                STZ     _fcc_long_hi
                LDA     #$9C40
                PHA
                FGX2_FARCALL _mul_var_uv
                PLY
                PHA
                STZ     _fcc_long_hi
                LDA     #$9C40
                PHA
                FGX2_FARCALL _mul_var_uv
                PLY
                STA     _fcc_tmp_b
                PLA
                JSR     _fcc_mul16
                CMP     #4096
                BEQ     _mul_var_L16
                LDA     #17
                RTL
_mul_var_L16
                STZ     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                FGX2_FARCALL _mul_var_lv
                PLY
                PLY
                PEI     _fcc_long_hi
                PHA
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$E240
                PEI     _fcc_long_hi
                PHA
                FGX2_FARCALL _mul_var_lv
                PLY
                PLY
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_mul
                LDX     #0
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _mul_var_L18
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _mul_var_L17
_mul_var_L18
                LDA     #18
                RTL
_mul_var_L17
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$E240
                PEI     _fcc_long_hi
                PHA
                FGX2_FARCALL _mul_var_lv
                PLY
                PLY
                PEI     _fcc_long_hi
                PHA
                STZ     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                FGX2_FARCALL _mul_var_lv
                PLY
                PLY
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_mul
                LDX     #0
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _mul_var_L20
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _mul_var_L19
_mul_var_L20
                LDA     #19
                RTL
_mul_var_L19
                STZ     _fcc_long_hi
                LDA     #$0001
                JSR     _fcc_long_neg
                PEI     _fcc_long_hi
                PHA
                FGX2_FARCALL _mul_var_lv
                PLY
                PLY
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                STZ     _fcc_long_hi
                LDA     #$0001
                JSR     _fcc_long_neg
                PEI     _fcc_long_hi
                PHA
                FGX2_FARCALL _mul_var_lv
                PLY
                PLY
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_mul
                LDX     #1
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _mul_var_L22
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _mul_var_L21
_mul_var_L22
                LDA     #20
                RTL
_mul_var_L21
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$86A0
                PEI     _fcc_long_hi
                PHA
                FGX2_FARCALL _mul_var_lv
                PLY
                PLY
                PEI     _fcc_long_hi
                PHA
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$86A0
                PEI     _fcc_long_hi
                PHA
                FGX2_FARCALL _mul_var_lv
                PLY
                PLY
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_mul
                LDX     #58368
                STX     _fcc_long_b_lo
                LDX     #21515
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _mul_var_L24
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _mul_var_L23
_mul_var_L24
                LDA     #21
                RTL
_mul_var_L23
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$1170
                JSR     _fcc_long_neg
                PEI     _fcc_long_hi
                PHA
                FGX2_FARCALL _mul_var_lv
                PLY
                PLY
                PEI     _fcc_long_hi
                PHA
                STZ     _fcc_long_hi
                LDA     #$0003
                PEI     _fcc_long_hi
                PHA
                FGX2_FARCALL _mul_var_lv
                PLY
                PLY
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_mul
                LDX     #52144
                STX     _fcc_long_b_lo
                LDX     #65532
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _mul_var_L26
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _mul_var_L25
_mul_var_L26
                LDA     #22
                RTL
_mul_var_L25
                STZ     _fcc_long_hi
                LDA     #$0003
                PEI     _fcc_long_hi
                PHA
                FGX2_FARCALL _mul_var_lv
                PLY
                PLY
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$1170
                JSR     _fcc_long_neg
                PEI     _fcc_long_hi
                PHA
                FGX2_FARCALL _mul_var_lv
                PLY
                PLY
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_mul
                LDX     #52144
                STX     _fcc_long_b_lo
                LDX     #65532
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _mul_var_L28
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _mul_var_L27
_mul_var_L28
                LDA     #23
                RTL
_mul_var_L27
                LDA     #$1234
                STA     _fcc_long_hi
                LDA     #$5678
                PEI     _fcc_long_hi
                PHA
                FGX2_FARCALL _mul_var_lv
                PLY
                PLY
                PEI     _fcc_long_hi
                PHA
                LDA     #$0123
                STA     _fcc_long_hi
                LDA     #$4567
                PEI     _fcc_long_hi
                PHA
                FGX2_FARCALL _mul_var_lv
                PLY
                PLY
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_mul
                LDX     #8776
                STX     _fcc_long_b_lo
                LDX     #47301
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _mul_var_L30
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _mul_var_L29
_mul_var_L30
                LDA     #24
                RTL
_mul_var_L29
                LDA     #$0123
                STA     _fcc_long_hi
                LDA     #$4567
                PEI     _fcc_long_hi
                PHA
                FGX2_FARCALL _mul_var_lv
                PLY
                PLY
                PEI     _fcc_long_hi
                PHA
                LDA     #$1234
                STA     _fcc_long_hi
                LDA     #$5678
                PEI     _fcc_long_hi
                PHA
                FGX2_FARCALL _mul_var_lv
                PLY
                PLY
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_mul
                LDX     #8776
                STX     _fcc_long_b_lo
                LDX     #47301
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _mul_var_L32
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _mul_var_L31
_mul_var_L32
                LDA     #25
                RTL
_mul_var_L31
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                FGX2_FARCALL _mul_var_lv
                PLY
                PLY
                PEI     _fcc_long_hi
                PHA
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                FGX2_FARCALL _mul_var_lv
                PLY
                PLY
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_mul
                LDX     #0
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _mul_var_L34
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _mul_var_L33
_mul_var_L34
                LDA     #26
                RTL
_mul_var_L33
                STZ     _fcc_long_hi
                LDA     #$0001
                PEI     _fcc_long_hi
                PHA
                FGX2_FARCALL _mul_var_lv
                PLY
                PLY
                PEI     _fcc_long_hi
                PHA
                LDA     #$7FFF
                STA     _fcc_long_hi
                LDA     #$FFFF
                PEI     _fcc_long_hi
                PHA
                FGX2_FARCALL _mul_var_lv
                PLY
                PLY
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_mul
                LDX     #65535
                STX     _fcc_long_b_lo
                LDX     #32767
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _mul_var_L36
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _mul_var_L35
_mul_var_L36
                LDA     #27
                RTL
_mul_var_L35
                STZ     _fcc_long_hi
                LDA     #$B505
                JSR     _fcc_long_neg
                PEI     _fcc_long_hi
                PHA
                FGX2_FARCALL _mul_var_lv
                PLY
                PLY
                PEI     _fcc_long_hi
                PHA
                STZ     _fcc_long_hi
                LDA     #$B505
                PEI     _fcc_long_hi
                PHA
                FGX2_FARCALL _mul_var_lv
                PLY
                PLY
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_mul
                LDX     #60903
                STX     _fcc_long_b_lo
                LDX     #32767
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _mul_var_L38
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _mul_var_L37
_mul_var_L38
                LDA     #28
                RTL
_mul_var_L37
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                FGX2_FARCALL _mul_var_lv
                PLY
                PLY
                PEI     _fcc_long_hi
                PHA
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$86A0
                PEI     _fcc_long_hi
                PHA
                FGX2_FARCALL _mul_var_lv
                PLY
                PLY
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_mul
                LDX     #0
                STX     _fcc_long_b_lo
                LDX     #34464
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _mul_var_L40
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _mul_var_L39
_mul_var_L40
                LDA     #29
                RTL
_mul_var_L39
                LDA     #42
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 63
