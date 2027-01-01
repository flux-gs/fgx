                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from init_md_elide.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT _init_md_elide_sl
_init_md_elide_sl            ENT
_init_md_elide_sl_stkok
                PEA     0
                LDA     #0
                CLC
                ADC     1,S
                STA     1,S
                PLA
                TAX
                LDA:    _init_md_elide_sl_sl_wday,X
                AND     #$00FF
                CMP     #83
                BNE     _init_md_elide_L1
                PEA     0
                LDA     #2
                CLC
                ADC     1,S
                STA     1,S
                PLA
                TAX
                LDA:    _init_md_elide_sl_sl_wday,X
                AND     #$00FF
                CMP     #110
                BNE     _init_md_elide_L1
                PEA     3
                LDA     #0
                CLC
                ADC     1,S
                STA     1,S
                PLA
                TAX
                LDA:    _init_md_elide_sl_sl_wday,X
                AND     #$00FF
                CMP     #77
                BEQ     _init_md_elide_L0
_init_md_elide_L1
                LDA     #13
                RTL
_init_md_elide_L0
                PEA     18
                LDA     #0
                CLC
                ADC     1,S
                STA     1,S
                PLA
                TAX
                LDA:    _init_md_elide_sl_sl_wday,X
                AND     #$00FF
                CMP     #83
                BNE     _init_md_elide_L3
                PEA     18
                LDA     #1
                CLC
                ADC     1,S
                STA     1,S
                PLA
                TAX
                LDA:    _init_md_elide_sl_sl_wday,X
                AND     #$00FF
                CMP     #97
                BNE     _init_md_elide_L3
                PEA     18
                LDA     #2
                CLC
                ADC     1,S
                STA     1,S
                PLA
                TAX
                LDA:    _init_md_elide_sl_sl_wday,X
                AND     #$00FF
                CMP     #116
                BEQ     _init_md_elide_L2
_init_md_elide_L3
                LDA     #14
                RTL
_init_md_elide_L2
                PEA     6
                LDA     #0
                CLC
                ADC     1,S
                STA     1,S
                PLA
                TAX
                LDA:    _init_md_elide_sl_sl_dm,X
                CMP     #4
                BNE     _init_md_elide_L5
                PEA     6
                LDA     #2
                CLC
                ADC     1,S
                STA     1,S
                PLA
                TAX
                LDA:    _init_md_elide_sl_sl_dm,X
                CMP     #0
                BNE     _init_md_elide_L5
                PEA     6
                LDA     #4
                CLC
                ADC     1,S
                STA     1,S
                PLA
                TAX
                LDA:    _init_md_elide_sl_sl_dm,X
                CMP     #0
                BEQ     _init_md_elide_L4
_init_md_elide_L5
                LDA     #15
                RTL
_init_md_elide_L4
                LDA     #8
                CMP     #8
                BNE     _init_md_elide_L7
                PEA     4
                LDA     #0
                CLC
                ADC     1,S
                STA     1,S
                PLA
                TAX
                LDA:    _init_md_elide_sl_sl_sz,X
                CMP     #3
                BNE     _init_md_elide_L7
                PEA     4
                LDA     #2
                CLC
                ADC     1,S
                STA     1,S
                PLA
                TAX
                LDA:    _init_md_elide_sl_sl_sz,X
                CMP     #0
                BEQ     _init_md_elide_L6
_init_md_elide_L7
                LDA     #16
                RTL
_init_md_elide_L6
                LDA     #0
                RTL
_init_md_elide_sl_FRAMESIZE   EQU     0
_init_md_elide_sl_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PHA
main_stkok
                PEA     0
                LDA     #0
                CLC
                ADC     1,S
                STA     1,S
                PLA
                TAX
                LDA:    y+2,X
                STA     _fcc_long_hi
                LDA:    y,X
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
                BNE     _init_md_elide_L10
                LDA     #0
                BRA     _init_md_elide_L11
_init_md_elide_L10
                LDA     #1
_init_md_elide_L11
                CMP     #0
                BEQ     *+5
                BRL     _init_md_elide_L9
                PEA     0
                LDA     #8
                CLC
                ADC     1,S
                STA     1,S
                PLA
                TAX
                LDA:    y+2,X
                STA     _fcc_long_hi
                LDA:    y,X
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
                LDA     #16404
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
                BNE     _init_md_elide_L12
                LDA     #0
                BRA     _init_md_elide_L13
_init_md_elide_L12
                LDA     #1
_init_md_elide_L13
                CMP     #0
                BNE     _init_md_elide_L9
                PEA     12
                LDA     #0
                CLC
                ADC     1,S
                STA     1,S
                PLA
                TAX
                LDA:    y+2,X
                STA     _fcc_long_hi
                LDA:    y,X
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
                LDA     #16384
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
                BNE     _init_md_elide_L14
                LDA     #0
                BRA     _init_md_elide_L15
_init_md_elide_L14
                LDA     #1
_init_md_elide_L15
                CMP     #0
                BEQ     _init_md_elide_L8
_init_md_elide_L9
                LDA     #1
                PLX
                RTL
_init_md_elide_L8
                PEA     24
                LDA     #8
                CLC
                ADC     1,S
                STA     1,S
                PLA
                TAX
                LDA:    y+2,X
                STA     _fcc_long_hi
                LDA:    y,X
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
                BNE     _init_md_elide_L18
                LDA     #0
                BRA     _init_md_elide_L19
_init_md_elide_L18
                LDA     #1
_init_md_elide_L19
                CMP     #0
                BEQ     *+5
                BRL     _init_md_elide_L17
                PEA     36
                LDA     #0
                CLC
                ADC     1,S
                STA     1,S
                PLA
                TAX
                LDA:    y+2,X
                STA     _fcc_long_hi
                LDA:    y,X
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
                BNE     _init_md_elide_L20
                LDA     #0
                BRA     _init_md_elide_L21
_init_md_elide_L20
                LDA     #1
_init_md_elide_L21
                CMP     #0
                BNE     _init_md_elide_L17
                PEA     36
                LDA     #8
                CLC
                ADC     1,S
                STA     1,S
                PLA
                TAX
                LDA:    y+2,X
                STA     _fcc_long_hi
                LDA:    y,X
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
                BNE     _init_md_elide_L22
                LDA     #0
                BRA     _init_md_elide_L23
_init_md_elide_L22
                LDA     #1
_init_md_elide_L23
                CMP     #0
                BEQ     _init_md_elide_L16
_init_md_elide_L17
                LDA     #2
                PLX
                RTL
_init_md_elide_L16
                PEA     0
                LDA     #2
                CLC
                ADC     1,S
                STA     1,S
                PLA
                TAX
                LDA:    ml,X
                CMP     #28
                BNE     _init_md_elide_L25
                PEA     24
                LDA     #2
                CLC
                ADC     1,S
                STA     1,S
                PLA
                TAX
                LDA:    ml,X
                CMP     #29
                BNE     _init_md_elide_L25
                PEA     24
                LDA     #22
                CLC
                ADC     1,S
                STA     1,S
                PLA
                TAX
                LDA:    ml,X
                CMP     #31
                BEQ     _init_md_elide_L24
_init_md_elide_L25
                LDA     #3
                PLX
                RTL
_init_md_elide_L24
                PEA     0
                LDA     #2
                CLC
                ADC     1,S
                STA     1,S
                PLA
                TAX
                LDA:    mix,X
                CMP     #2
                BNE     _init_md_elide_L27
                PEA     4
                LDA     #0
                CLC
                ADC     1,S
                STA     1,S
                PLA
                TAX
                LDA:    mix,X
                CMP     #3
                BNE     _init_md_elide_L27
                PEA     4
                LDA     #2
                CLC
                ADC     1,S
                STA     1,S
                PLA
                TAX
                LDA:    mix,X
                CMP     #4
                BEQ     _init_md_elide_L26
_init_md_elide_L27
                LDA     #4
                PLX
                RTL
_init_md_elide_L26
                PEA     8
                LDA     #0
                CLC
                ADC     1,S
                STA     1,S
                PLA
                TAX
                LDA:    mix,X
                CMP     #5
                BNE     _init_md_elide_L29
                PEA     8
                LDA     #2
                CLC
                ADC     1,S
                STA     1,S
                PLA
                TAX
                LDA:    mix,X
                CMP     #0
                BEQ     _init_md_elide_L28
_init_md_elide_L29
                LDA     #5
                PLX
                RTL
_init_md_elide_L28
                LDA     #12
                CMP     #12
                BEQ     _init_md_elide_L30
                LDA     #6
                PLX
                RTL
_init_md_elide_L30
                PEA     6
                LDA     #0
                CLC
                ADC     1,S
                STA     1,S
                PLA
                TAX
                LDA:    unsized,X
                CMP     #4
                BNE     _init_md_elide_L32
                PEA     6
                LDA     #2
                CLC
                ADC     1,S
                STA     1,S
                PLA
                TAX
                LDA:    unsized,X
                CMP     #0
                BNE     _init_md_elide_L32
                PEA     6
                LDA     #4
                CLC
                ADC     1,S
                STA     1,S
                PLA
                TAX
                LDA:    unsized,X
                CMP     #0
                BEQ     _init_md_elide_L31
_init_md_elide_L32
                LDA     #7
                PLX
                RTL
_init_md_elide_L31
                PEA     0
                LDA     #0
                CLC
                ADC     1,S
                STA     1,S
                LDA     #0
                CLC
                ADC     1,S
                STA     1,S
                PLA
                TAX
                LDA:    cube,X
                CMP     #1
                BNE     _init_md_elide_L34
                PEA     0
                LDA     #0
                CLC
                ADC     1,S
                STA     1,S
                LDA     #2
                CLC
                ADC     1,S
                STA     1,S
                PLA
                TAX
                LDA:    cube,X
                CMP     #2
                BEQ     _init_md_elide_L33
_init_md_elide_L34
                LDA     #8
                PLX
                RTL
_init_md_elide_L33
                PEA     0
                LDA     #4
                CLC
                ADC     1,S
                STA     1,S
                LDA     #0
                CLC
                ADC     1,S
                STA     1,S
                PLA
                TAX
                LDA:    cube,X
                CMP     #3
                BNE     _init_md_elide_L36
                PEA     0
                LDA     #4
                CLC
                ADC     1,S
                STA     1,S
                LDA     #2
                CLC
                ADC     1,S
                STA     1,S
                PLA
                TAX
                LDA:    cube,X
                CMP     #0
                BEQ     _init_md_elide_L35
_init_md_elide_L36
                LDA     #9
                PLX
                RTL
_init_md_elide_L35
                PEA     8
                LDA     #0
                CLC
                ADC     1,S
                STA     1,S
                LDA     #0
                CLC
                ADC     1,S
                STA     1,S
                PLA
                TAX
                LDA:    cube,X
                CMP     #4
                BNE     _init_md_elide_L38
                PEA     8
                LDA     #4
                CLC
                ADC     1,S
                STA     1,S
                LDA     #2
                CLC
                ADC     1,S
                STA     1,S
                PLA
                TAX
                LDA:    cube,X
                CMP     #0
                BEQ     _init_md_elide_L37
_init_md_elide_L38
                LDA     #10
                PLX
                RTL
_init_md_elide_L37
                PEA     0
                LDA     #4
                CLC
                ADC     1,S
                STA     1,S
                PLA
                TAX
                LDA:    wide+2,X
                STA     _fcc_long_hi
                LDA:    wide,X
                LDX     #4464
                STX     _fcc_long_b_lo
                LDX     #1
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _init_md_elide_L40
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _init_md_elide_L40
                PEA     8
                LDA     #0
                CLC
                ADC     1,S
                STA     1,S
                PLA
                TAX
                LDA:    wide+2,X
                STA     _fcc_long_hi
                LDA:    wide,X
                LDX     #65535
                STX     _fcc_long_b_lo
                LDX     #65535
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _init_md_elide_L40
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _init_md_elide_L40
                PEA     8
                LDA     #4
                CLC
                ADC     1,S
                STA     1,S
                PLA
                TAX
                LDA:    wide+2,X
                STA     _fcc_long_hi
                LDA:    wide,X
                LDX     #0
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _init_md_elide_L41
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _init_md_elide_L39
_init_md_elide_L41
_init_md_elide_L40
                LDA     #11
                PLX
                RTL
_init_md_elide_L39
                PEA     4
                LDA     #0
                CLC
                ADC     1,S
                STA     1,S
                PLA
                TAX
                LDA:    trail,X
                CMP     #3
                BNE     _init_md_elide_L43
                PEA     4
                LDA     #2
                CLC
                ADC     1,S
                STA     1,S
                PLA
                TAX
                LDA:    trail,X
                CMP     #0
                BEQ     _init_md_elide_L42
_init_md_elide_L43
                LDA     #12
                PLX
                RTL
_init_md_elide_L42
                FGX2_FARCALL _init_md_elide_sl
                STA     1,S   ; fccstk d=0 b=1
                CMP     #0
                BEQ     _init_md_elide_L44
                LDA     1,S   ; fccstk d=0 b=1
                PLX
                RTL
_init_md_elide_L44
                LDA     #42
                PLX
                RTL
main_FRAMESIZE   EQU     2
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 16
