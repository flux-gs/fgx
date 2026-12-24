                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from ulong_lit_conv.c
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
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFF
                JSR     _fcc_ultof
                STA     1,S   ; fccstk d=0 b=1
                TAY
                LDA     _fcc_long_hi
                STA     3,S   ; fccstk d=0 b=3
                TYA
                LDA     #$8000
                STA     _fcc_long_hi
                LDA     #$0000
                JSR     _fcc_ultof
                PEI     _fcc_long_hi
                PHA
                LDA     #$3F80
                STA     _fcc_long_hi
                STZ     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_fadd
                STA     5,S   ; fccstk d=0 b=5
                TAY
                LDA     _fcc_long_hi
                STA     7,S   ; fccstk d=0 b=7
                TYA
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFF
                FGX2_FARCALL _fcc_dfromul
                STA     9,S   ; fccstk d=0 b=9
                TAY
                LDA     _fcc_long_hi
                STA     11,S   ; fccstk d=0 b=11
                LDA     _fcc_q2
                STA     13,S   ; fccstk d=0 b=13
                LDA     _fcc_q3
                STA     15,S   ; fccstk d=0 b=15
                TYA
                LDA     #$FCAF
                STA     _fcc_long_hi
                LDA     #$6C87
                STA     17,S   ; fccstk d=0 b=17
                TAY
                LDA     _fcc_long_hi
                STA     19,S   ; fccstk d=0 b=19
                TYA
                LDA     19,S   ; fccstk d=0 b=19
                STA     _fcc_long_hi
                LDA     17,S   ; fccstk d=0 b=17
                JSR     _fcc_ultof
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFF
                JSR     _fcc_ultof
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_fdiv
                STA     21,S   ; fccstk d=0 b=21
                TAY
                LDA     _fcc_long_hi
                STA     23,S   ; fccstk d=0 b=23
                TYA
                LDA     #0
                STA     25,S   ; fccstk d=0 b=25
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_long_hi
                LDA     1,S   ; fccstk d=0 b=1
                PEI     _fcc_long_hi
                PHA
                LDA     #$4F6E
                STA     _fcc_long_hi
                LDA     #$6B28
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_fgt
                CMP     #0
                BNE     _ulong_lit_conv_L0
                LDA     25,S   ; fccstk d=0 b=25
                ORA     #1
                STA     25,S   ; fccstk d=0 b=25
_ulong_lit_conv_L0
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_long_hi
                LDA     5,S   ; fccstk d=0 b=5
                PEI     _fcc_long_hi
                PHA
                LDA     #$4EEE
                STA     _fcc_long_hi
                LDA     #$6B28
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_fgt
                CMP     #0
                BNE     _ulong_lit_conv_L1
                LDA     25,S   ; fccstk d=0 b=25
                ORA     #2
                STA     25,S   ; fccstk d=0 b=25
_ulong_lit_conv_L1
                LDA     15,S   ; fccstk d=0 b=15
                STA     _fcc_q3
                LDA     13,S   ; fccstk d=0 b=13
                STA     _fcc_q2
                LDA     11,S   ; fccstk d=0 b=11
                STA     _fcc_long_hi
                LDA     9,S   ; fccstk d=0 b=9
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #16877
                STA     _fcc_q3
                LDA     #52581
                STA     _fcc_q2
                STZ     _fcc_long_hi
                STZ     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                LDX     _fcc_q2
                STX     _fcc_qb2
                LDX     _fcc_q3
                STX     _fcc_qb3
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_dcmp
                CMP     #1
                BEQ     _ulong_lit_conv_L3
                LDA     #0
                BRA     _ulong_lit_conv_L4
_ulong_lit_conv_L3
                LDA     #1
_ulong_lit_conv_L4
                CMP     #0
                BNE     _ulong_lit_conv_L2
                LDA     25,S   ; fccstk d=0 b=25
                ORA     #4
                STA     25,S   ; fccstk d=0 b=25
_ulong_lit_conv_L2
                LDA     23,S   ; fccstk d=0 b=23
                STA     _fcc_long_hi
                LDA     21,S   ; fccstk d=0 b=21
                PEI     _fcc_long_hi
                PHA
                LDA     #$3F7A
                STA     _fcc_long_hi
                LDA     #$E148
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_fgt
                CMP     #0
                BEQ     _ulong_lit_conv_L6
                LDA     23,S   ; fccstk d=0 b=23
                STA     _fcc_long_hi
                LDA     21,S   ; fccstk d=0 b=21
                PEI     _fcc_long_hi
                PHA
                LDA     #$3F7D
                STA     _fcc_long_hi
                LDA     #$70A4
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_flt
                CMP     #0
                BNE     _ulong_lit_conv_L5
_ulong_lit_conv_L6
                LDA     25,S   ; fccstk d=0 b=25
                ORA     #8
                STA     25,S   ; fccstk d=0 b=25
_ulong_lit_conv_L5
                LDA     #$7FFF
                STA     _fcc_long_hi
                LDA     #$FFFF
                LDX     #65535
                STX     _fcc_long_b_lo
                LDX     #32767
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _ulong_lit_conv_L8
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _ulong_lit_conv_L7
_ulong_lit_conv_L8
                LDA     25,S   ; fccstk d=0 b=25
                ORA     #16
                STA     25,S   ; fccstk d=0 b=25
_ulong_lit_conv_L7
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFF
                LDX     #1
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                STA     _fcc_long_gts_tmp_lo
                LDA     _fcc_long_b_lo
                CMP     _fcc_long_gts_tmp_lo
                LDA     _fcc_long_b_hi
                SBC     _fcc_long_hi
                BCC     _ulong_lit_conv_L9
                LDA     25,S   ; fccstk d=0 b=25
                ORA     #32
                STA     25,S   ; fccstk d=0 b=25
_ulong_lit_conv_L9
                LDA     #$8000
                STA     _fcc_long_hi
                LDA     _fcc_long_hi
                LSR
                LSR
                LSR
                LSR
                LSR
                LSR
                LSR
                LSR
                LSR
                LSR
                LSR
                LSR
                LSR
                LSR
                LSR
                STZ     _fcc_long_hi
                LDX     #1
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _ulong_lit_conv_L11
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _ulong_lit_conv_L10
_ulong_lit_conv_L11
                LDA     25,S   ; fccstk d=0 b=25
                TAX
                ORA     #64
                STA     25,S   ; fccstk d=0 b=25
_ulong_lit_conv_L10
                LDA     25,S   ; fccstk d=0 b=25
                BEQ     _ulong_lit_conv_L12
                LDA     25,S   ; fccstk d=0 b=25
                BRA     _ulong_lit_conv_L13
_ulong_lit_conv_L12
                LDA     #42
_ulong_lit_conv_L13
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
                FGX2_RELOC_COUNT 4
