                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from float_array_init.c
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
                STA     1,S   ; fccstk d=0 b=1
                LDA     #0
                ASL
                ASL
                TAX
                LDA:    full+2,X
                STA     _fcc_long_hi
                LDA:    full,X
                FGX2_FARCALL _fcc_dfromf
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #16368
                STA     _fcc_q3
                STZ     _fcc_q2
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
                BEQ     _float_array_init_L1
                LDA     #0
                BRA     _float_array_init_L2
_float_array_init_L1
                LDA     #1
_float_array_init_L2
                CMP     #0
                BNE     *+5
                BRL     _float_array_init_L0
                LDA     #1
                ASL
                ASL
                TAX
                LDA:    full+2,X
                STA     _fcc_long_hi
                LDA:    full,X
                FGX2_FARCALL _fcc_dfromf
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #16388
                STA     _fcc_q3
                STZ     _fcc_q2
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
                BEQ     _float_array_init_L3
                LDA     #0
                BRA     _float_array_init_L4
_float_array_init_L3
                LDA     #1
_float_array_init_L4
                CMP     #0
                BEQ     _float_array_init_L0
                LDA     #2
                ASL
                ASL
                TAX
                LDA:    full+2,X
                STA     _fcc_long_hi
                LDA:    full,X
                FGX2_FARCALL _fcc_dfromf
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #16392
                STA     _fcc_q3
                STZ     _fcc_q2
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
                BEQ     _float_array_init_L5
                LDA     #0
                BRA     _float_array_init_L6
_float_array_init_L5
                LDA     #1
_float_array_init_L6
                CMP     #0
                BEQ     _float_array_init_L0
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #10
                STA     1,S   ; fccstk d=0 b=1
_float_array_init_L0
                LDA     #0
                ASL
                ASL
                TAX
                LDA:    part+2,X
                STA     _fcc_long_hi
                LDA:    part,X
                FGX2_FARCALL _fcc_dfromf
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #16352
                STA     _fcc_q3
                STZ     _fcc_q2
                STZ     _fcc_long_hi
                LDA     #0
                TAY
                LDA     _fcc_q3
                EOR     #$8000
                STA     _fcc_q3
                TYA
                STA     _fcc_long_b_lo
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
                BEQ     _float_array_init_L8
                LDA     #0
                BRA     _float_array_init_L9
_float_array_init_L8
                LDA     #1
_float_array_init_L9
                CMP     #0
                BNE     *+5
                BRL     _float_array_init_L7
                LDA     #1
                ASL
                ASL
                TAX
                LDA:    part+2,X
                STA     _fcc_long_hi
                LDA:    part,X
                FGX2_FARCALL _fcc_dfromf
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                STZ     _fcc_q3
                STZ     _fcc_q2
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
                BEQ     _float_array_init_L10
                LDA     #0
                BRA     _float_array_init_L11
_float_array_init_L10
                LDA     #1
_float_array_init_L11
                CMP     #0
                BNE     *+5
                BRL     _float_array_init_L7
                LDA     #2
                ASL
                ASL
                TAX
                LDA:    part+2,X
                STA     _fcc_long_hi
                LDA:    part,X
                FGX2_FARCALL _fcc_dfromf
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                STZ     _fcc_q3
                STZ     _fcc_q2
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
                BEQ     _float_array_init_L12
                LDA     #0
                BRA     _float_array_init_L13
_float_array_init_L12
                LDA     #1
_float_array_init_L13
                CMP     #0
                BEQ     _float_array_init_L7
                LDA     #3
                ASL
                ASL
                TAX
                LDA:    part+2,X
                STA     _fcc_long_hi
                LDA:    part,X
                FGX2_FARCALL _fcc_dfromf
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                STZ     _fcc_q3
                STZ     _fcc_q2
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
                BEQ     _float_array_init_L14
                LDA     #0
                BRA     _float_array_init_L15
_float_array_init_L14
                LDA     #1
_float_array_init_L15
                CMP     #0
                BEQ     _float_array_init_L7
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #10
                STA     1,S   ; fccstk d=0 b=1
_float_array_init_L7
                LDA     #0
                ASL
                ASL
                TAX
                LDA:    unsz+2,X
                STA     _fcc_long_hi
                LDA:    unsz,X
                FGX2_FARCALL _fcc_dfromf
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #16412
                STA     _fcc_q3
                STZ     _fcc_q2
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
                BEQ     _float_array_init_L17
                LDA     #0
                BRA     _float_array_init_L18
_float_array_init_L17
                LDA     #1
_float_array_init_L18
                CMP     #0
                BNE     *+5
                BRL     _float_array_init_L16
                LDA     #1
                ASL
                ASL
                TAX
                LDA:    unsz+2,X
                STA     _fcc_long_hi
                LDA:    unsz,X
                FGX2_FARCALL _fcc_dfromf
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #16416
                STA     _fcc_q3
                LDA     #32768
                STA     _fcc_q2
                STZ     _fcc_long_hi
                LDA     #0
                TAY
                LDA     _fcc_q3
                EOR     #$8000
                STA     _fcc_q3
                TYA
                STA     _fcc_long_b_lo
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
                BEQ     _float_array_init_L19
                LDA     #0
                BRA     _float_array_init_L20
_float_array_init_L19
                LDA     #1
_float_array_init_L20
                CMP     #0
                BEQ     _float_array_init_L16
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #11
                STA     1,S   ; fccstk d=0 b=1
_float_array_init_L16
                LDA     #8
                TAX
                CMP     #8
                BNE     _float_array_init_L21
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #11
                STA     1,S   ; fccstk d=0 b=1
_float_array_init_L21
                LDA     1,S   ; fccstk d=0 b=1
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     2
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 20
