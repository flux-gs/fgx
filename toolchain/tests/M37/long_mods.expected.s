                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from long_mods.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
main_stkok
                STZ     _fcc_long_hi
                LDA     #$0064
                STA     a
                TAY
                LDA     _fcc_long_hi
                STA     a+2
                TYA
                STZ     _fcc_long_hi
                LDA     #$0007
                STA     b
                TAY
                LDA     _fcc_long_hi
                STA     b+2
                TYA
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                PEI     _fcc_long_hi
                PHA
                LDA     b+2
                STA     _fcc_long_hi
                LDA     b
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_mods
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                TYA
                LDA     r+2
                STA     _fcc_long_hi
                LDA     r
                LDX     #2
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _long_mods_L1
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_mods_L0
_long_mods_L1
                LDA     #1
                RTL
_long_mods_L0
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$86A0
                STA     a
                TAY
                LDA     _fcc_long_hi
                STA     a+2
                TYA
                STZ     _fcc_long_hi
                LDA     #$0007
                STA     b
                TAY
                LDA     _fcc_long_hi
                STA     b+2
                TYA
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                PEI     _fcc_long_hi
                PHA
                LDA     b+2
                STA     _fcc_long_hi
                LDA     b
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_mods
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                TYA
                LDA     r+2
                STA     _fcc_long_hi
                LDA     r
                LDX     #5
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _long_mods_L3
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_mods_L2
_long_mods_L3
                LDA     #2
                RTL
_long_mods_L2
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$86A0
                STA     a
                TAY
                LDA     _fcc_long_hi
                STA     a+2
                TYA
                STZ     _fcc_long_hi
                LDA     #$03E8
                STA     b
                TAY
                LDA     _fcc_long_hi
                STA     b+2
                TYA
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                PEI     _fcc_long_hi
                PHA
                LDA     b+2
                STA     _fcc_long_hi
                LDA     b
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_mods
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                TYA
                LDA     r+2
                STA     _fcc_long_hi
                LDA     r
                LDX     #0
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _long_mods_L5
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_mods_L4
_long_mods_L5
                LDA     #3
                RTL
_long_mods_L4
                STZ     _fcc_long_hi
                LDA     #$0007
                STA     a
                TAY
                LDA     _fcc_long_hi
                STA     a+2
                TYA
                STZ     _fcc_long_hi
                LDA     #$0064
                STA     b
                TAY
                LDA     _fcc_long_hi
                STA     b+2
                TYA
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                PEI     _fcc_long_hi
                PHA
                LDA     b+2
                STA     _fcc_long_hi
                LDA     b
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_mods
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                TYA
                LDA     r+2
                STA     _fcc_long_hi
                LDA     r
                LDX     #7
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _long_mods_L7
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_mods_L6
_long_mods_L7
                LDA     #4
                RTL
_long_mods_L6
                STZ     _fcc_long_hi
                LDA     #$0000
                STA     a
                TAY
                LDA     _fcc_long_hi
                STA     a+2
                TYA
                STZ     _fcc_long_hi
                LDA     #$0005
                STA     b
                TAY
                LDA     _fcc_long_hi
                STA     b+2
                TYA
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                PEI     _fcc_long_hi
                PHA
                LDA     b+2
                STA     _fcc_long_hi
                LDA     b
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_mods
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                TYA
                LDA     r+2
                STA     _fcc_long_hi
                LDA     r
                LDX     #0
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _long_mods_L9
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_mods_L8
_long_mods_L9
                LDA     #5
                RTL
_long_mods_L8
                LDA     #$7FFF
                STA     _fcc_long_hi
                LDA     #$FFFF
                STA     a
                TAY
                LDA     _fcc_long_hi
                STA     a+2
                TYA
                STZ     _fcc_long_hi
                LDA     #$03E8
                STA     b
                TAY
                LDA     _fcc_long_hi
                STA     b+2
                TYA
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                PEI     _fcc_long_hi
                PHA
                LDA     b+2
                STA     _fcc_long_hi
                LDA     b
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_mods
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                TYA
                LDA     r+2
                STA     _fcc_long_hi
                LDA     r
                LDX     #647
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _long_mods_L11
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_mods_L10
_long_mods_L11
                LDA     #6
                RTL
_long_mods_L10
                STZ     _fcc_long_hi
                LDA     #$0064
                STA     a
                TAY
                LDA     _fcc_long_hi
                STA     a+2
                TYA
                STZ     _fcc_long_hi
                LDA     #$0007
                JSR     _fcc_long_neg
                STA     b
                TAY
                LDA     _fcc_long_hi
                STA     b+2
                TYA
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                PEI     _fcc_long_hi
                PHA
                LDA     b+2
                STA     _fcc_long_hi
                LDA     b
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_mods
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                TYA
                LDA     r+2
                STA     _fcc_long_hi
                LDA     r
                LDX     #2
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _long_mods_L13
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_mods_L12
_long_mods_L13
                LDA     #7
                RTL
_long_mods_L12
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$86A0
                STA     a
                TAY
                LDA     _fcc_long_hi
                STA     a+2
                TYA
                STZ     _fcc_long_hi
                LDA     #$0007
                JSR     _fcc_long_neg
                STA     b
                TAY
                LDA     _fcc_long_hi
                STA     b+2
                TYA
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                PEI     _fcc_long_hi
                PHA
                LDA     b+2
                STA     _fcc_long_hi
                LDA     b
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_mods
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                TYA
                LDA     r+2
                STA     _fcc_long_hi
                LDA     r
                LDX     #5
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _long_mods_L15
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_mods_L14
_long_mods_L15
                LDA     #8
                RTL
_long_mods_L14
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$86A0
                STA     a
                TAY
                LDA     _fcc_long_hi
                STA     a+2
                TYA
                STZ     _fcc_long_hi
                LDA     #$03E8
                JSR     _fcc_long_neg
                STA     b
                TAY
                LDA     _fcc_long_hi
                STA     b+2
                TYA
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                PEI     _fcc_long_hi
                PHA
                LDA     b+2
                STA     _fcc_long_hi
                LDA     b
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_mods
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                TYA
                LDA     r+2
                STA     _fcc_long_hi
                LDA     r
                LDX     #0
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _long_mods_L17
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_mods_L16
_long_mods_L17
                LDA     #9
                RTL
_long_mods_L16
                STZ     _fcc_long_hi
                LDA     #$0064
                JSR     _fcc_long_neg
                STA     a
                TAY
                LDA     _fcc_long_hi
                STA     a+2
                TYA
                STZ     _fcc_long_hi
                LDA     #$0007
                STA     b
                TAY
                LDA     _fcc_long_hi
                STA     b+2
                TYA
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                PEI     _fcc_long_hi
                PHA
                LDA     b+2
                STA     _fcc_long_hi
                LDA     b
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_mods
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                TYA
                LDA     r+2
                STA     _fcc_long_hi
                LDA     r
                LDX     #65534
                STX     _fcc_long_b_lo
                LDX     #65535
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _long_mods_L19
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_mods_L18
_long_mods_L19
                LDA     #10
                RTL
_long_mods_L18
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$86A0
                JSR     _fcc_long_neg
                STA     a
                TAY
                LDA     _fcc_long_hi
                STA     a+2
                TYA
                STZ     _fcc_long_hi
                LDA     #$0007
                STA     b
                TAY
                LDA     _fcc_long_hi
                STA     b+2
                TYA
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                PEI     _fcc_long_hi
                PHA
                LDA     b+2
                STA     _fcc_long_hi
                LDA     b
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_mods
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                TYA
                LDA     r+2
                STA     _fcc_long_hi
                LDA     r
                LDX     #65531
                STX     _fcc_long_b_lo
                LDX     #65535
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _long_mods_L21
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_mods_L20
_long_mods_L21
                LDA     #11
                RTL
_long_mods_L20
                STZ     _fcc_long_hi
                LDA     #$0007
                JSR     _fcc_long_neg
                STA     a
                TAY
                LDA     _fcc_long_hi
                STA     a+2
                TYA
                STZ     _fcc_long_hi
                LDA     #$0064
                STA     b
                TAY
                LDA     _fcc_long_hi
                STA     b+2
                TYA
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                PEI     _fcc_long_hi
                PHA
                LDA     b+2
                STA     _fcc_long_hi
                LDA     b
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_mods
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                TYA
                LDA     r+2
                STA     _fcc_long_hi
                LDA     r
                LDX     #65529
                STX     _fcc_long_b_lo
                LDX     #65535
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _long_mods_L23
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_mods_L22
_long_mods_L23
                LDA     #12
                RTL
_long_mods_L22
                STZ     _fcc_long_hi
                LDA     #$0064
                JSR     _fcc_long_neg
                STA     a
                TAY
                LDA     _fcc_long_hi
                STA     a+2
                TYA
                STZ     _fcc_long_hi
                LDA     #$0007
                JSR     _fcc_long_neg
                STA     b
                TAY
                LDA     _fcc_long_hi
                STA     b+2
                TYA
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                PEI     _fcc_long_hi
                PHA
                LDA     b+2
                STA     _fcc_long_hi
                LDA     b
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_mods
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                TYA
                LDA     r+2
                STA     _fcc_long_hi
                LDA     r
                LDX     #65534
                STX     _fcc_long_b_lo
                LDX     #65535
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _long_mods_L25
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_mods_L24
_long_mods_L25
                LDA     #13
                RTL
_long_mods_L24
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$86A0
                JSR     _fcc_long_neg
                STA     a
                TAY
                LDA     _fcc_long_hi
                STA     a+2
                TYA
                STZ     _fcc_long_hi
                LDA     #$0007
                JSR     _fcc_long_neg
                STA     b
                TAY
                LDA     _fcc_long_hi
                STA     b+2
                TYA
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                PEI     _fcc_long_hi
                PHA
                LDA     b+2
                STA     _fcc_long_hi
                LDA     b
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_mods
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                TYA
                LDA     r+2
                STA     _fcc_long_hi
                LDA     r
                LDX     #65531
                STX     _fcc_long_b_lo
                LDX     #65535
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _long_mods_L27
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_mods_L26
_long_mods_L27
                LDA     #14
                RTL
_long_mods_L26
                LDA     #$7FFF
                STA     _fcc_long_hi
                LDA     #$FFFF
                JSR     _fcc_long_neg
                STA     a
                TAY
                LDA     _fcc_long_hi
                STA     a+2
                TYA
                STZ     _fcc_long_hi
                LDA     #$03E8
                JSR     _fcc_long_neg
                STA     b
                TAY
                LDA     _fcc_long_hi
                STA     b+2
                TYA
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                PEI     _fcc_long_hi
                PHA
                LDA     b+2
                STA     _fcc_long_hi
                LDA     b
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_mods
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                TYA
                LDA     r+2
                STA     _fcc_long_hi
                LDA     r
                LDX     #64889
                STX     _fcc_long_b_lo
                LDX     #65535
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _long_mods_L29
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_mods_L28
_long_mods_L29
                LDA     #15
                RTL
_long_mods_L28
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$E240
                STA     a
                TAY
                LDA     _fcc_long_hi
                STA     a+2
                TYA
                STZ     _fcc_long_hi
                LDA     #$0315
                STA     b
                TAY
                LDA     _fcc_long_hi
                STA     b+2
                TYA
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                PEI     _fcc_long_hi
                PHA
                LDA     b+2
                STA     _fcc_long_hi
                LDA     b
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_divs
                STA     q
                TAY
                LDA     _fcc_long_hi
                STA     q+2
                TYA
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                PEI     _fcc_long_hi
                PHA
                LDA     b+2
                STA     _fcc_long_hi
                LDA     b
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_mods
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                TYA
                LDA     q+2
                STA     _fcc_long_hi
                LDA     q
                PEI     _fcc_long_hi
                PHA
                LDA     b+2
                STA     _fcc_long_hi
                LDA     b
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_mul
                PEI     _fcc_long_hi
                PHA
                LDA     r+2
                STA     _fcc_long_hi
                LDA     r
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                PEI     _fcc_long_hi
                PHA
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                CMP     _fcc_long_b_lo
                BNE     _long_mods_L31
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_mods_L30
_long_mods_L31
                LDA     #16
                RTL
_long_mods_L30
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$E240
                STA     a
                TAY
                LDA     _fcc_long_hi
                STA     a+2
                TYA
                STZ     _fcc_long_hi
                LDA     #$0315
                JSR     _fcc_long_neg
                STA     b
                TAY
                LDA     _fcc_long_hi
                STA     b+2
                TYA
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                PEI     _fcc_long_hi
                PHA
                LDA     b+2
                STA     _fcc_long_hi
                LDA     b
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_divs
                STA     q
                TAY
                LDA     _fcc_long_hi
                STA     q+2
                TYA
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                PEI     _fcc_long_hi
                PHA
                LDA     b+2
                STA     _fcc_long_hi
                LDA     b
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_mods
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                TYA
                LDA     q+2
                STA     _fcc_long_hi
                LDA     q
                PEI     _fcc_long_hi
                PHA
                LDA     b+2
                STA     _fcc_long_hi
                LDA     b
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_mul
                PEI     _fcc_long_hi
                PHA
                LDA     r+2
                STA     _fcc_long_hi
                LDA     r
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                PEI     _fcc_long_hi
                PHA
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                CMP     _fcc_long_b_lo
                BNE     _long_mods_L33
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_mods_L32
_long_mods_L33
                LDA     #17
                RTL
_long_mods_L32
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$E240
                JSR     _fcc_long_neg
                STA     a
                TAY
                LDA     _fcc_long_hi
                STA     a+2
                TYA
                STZ     _fcc_long_hi
                LDA     #$0315
                STA     b
                TAY
                LDA     _fcc_long_hi
                STA     b+2
                TYA
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                PEI     _fcc_long_hi
                PHA
                LDA     b+2
                STA     _fcc_long_hi
                LDA     b
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_divs
                STA     q
                TAY
                LDA     _fcc_long_hi
                STA     q+2
                TYA
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                PEI     _fcc_long_hi
                PHA
                LDA     b+2
                STA     _fcc_long_hi
                LDA     b
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_mods
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                TYA
                LDA     q+2
                STA     _fcc_long_hi
                LDA     q
                PEI     _fcc_long_hi
                PHA
                LDA     b+2
                STA     _fcc_long_hi
                LDA     b
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_mul
                PEI     _fcc_long_hi
                PHA
                LDA     r+2
                STA     _fcc_long_hi
                LDA     r
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                PEI     _fcc_long_hi
                PHA
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                CMP     _fcc_long_b_lo
                BNE     _long_mods_L35
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_mods_L34
_long_mods_L35
                LDA     #18
                RTL
_long_mods_L34
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$E240
                JSR     _fcc_long_neg
                STA     a
                TAY
                LDA     _fcc_long_hi
                STA     a+2
                TYA
                STZ     _fcc_long_hi
                LDA     #$0315
                JSR     _fcc_long_neg
                STA     b
                TAY
                LDA     _fcc_long_hi
                STA     b+2
                TYA
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                PEI     _fcc_long_hi
                PHA
                LDA     b+2
                STA     _fcc_long_hi
                LDA     b
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_divs
                STA     q
                TAY
                LDA     _fcc_long_hi
                STA     q+2
                TYA
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                PEI     _fcc_long_hi
                PHA
                LDA     b+2
                STA     _fcc_long_hi
                LDA     b
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_mods
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                TYA
                LDA     q+2
                STA     _fcc_long_hi
                LDA     q
                PEI     _fcc_long_hi
                PHA
                LDA     b+2
                STA     _fcc_long_hi
                LDA     b
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_mul
                PEI     _fcc_long_hi
                PHA
                LDA     r+2
                STA     _fcc_long_hi
                LDA     r
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                PEI     _fcc_long_hi
                PHA
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                CMP     _fcc_long_b_lo
                BNE     _long_mods_L37
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_mods_L36
_long_mods_L37
                LDA     #19
                RTL
_long_mods_L36
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$E240
                JSR     _fcc_long_neg
                STA     a
                TAY
                LDA     _fcc_long_hi
                STA     a+2
                TYA
                STZ     _fcc_long_hi
                LDA     #$0315
                JSR     _fcc_long_neg
                STA     b
                TAY
                LDA     _fcc_long_hi
                STA     b+2
                TYA
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                PEI     _fcc_long_hi
                PHA
                LDA     b+2
                STA     _fcc_long_hi
                LDA     b
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_mods
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                TYA
                LDA     r+2
                STA     _fcc_long_hi
                LDA     r
                LDX     #64747
                STX     _fcc_long_b_lo
                LDX     #65535
                STX     _fcc_long_b_hi
                STA     _fcc_long_gts_tmp_lo
                LDA     _fcc_long_b_lo
                CMP     _fcc_long_gts_tmp_lo
                LDA     _fcc_long_b_hi
                SBC     _fcc_long_hi
                BVC     _long_mods_L40
                EOR     #$8000
_long_mods_L40
                BPL     _long_mods_L39
                LDA     r+2
                STA     _fcc_long_hi
                LDA     r
                LDX     #0
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                STA     _fcc_long_gts_tmp_lo
                LDA     _fcc_long_b_lo
                CMP     _fcc_long_gts_tmp_lo
                LDA     _fcc_long_b_hi
                SBC     _fcc_long_hi
                BVC     _long_mods_L41
                EOR     #$8000
_long_mods_L41
                BPL     _long_mods_L38
_long_mods_L39
                LDA     #20
                RTL
_long_mods_L38
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$E240
                STA     a
                TAY
                LDA     _fcc_long_hi
                STA     a+2
                TYA
                STZ     _fcc_long_hi
                LDA     #$0315
                JSR     _fcc_long_neg
                STA     b
                TAY
                LDA     _fcc_long_hi
                STA     b+2
                TYA
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                PEI     _fcc_long_hi
                PHA
                LDA     b+2
                STA     _fcc_long_hi
                LDA     b
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_mods
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                TYA
                LDA     r+2
                STA     _fcc_long_hi
                LDA     r
                LDX     #789
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                LDA     _fcc_long_hi
                SBC     _fcc_long_b_hi
                BVC     _long_mods_L44
                EOR     #$8000
_long_mods_L44
                BPL     _long_mods_L43
                LDA     r+2
                STA     _fcc_long_hi
                LDA     r
                LDX     #0
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                LDA     _fcc_long_hi
                SBC     _fcc_long_b_hi
                BVC     _long_mods_L45
                EOR     #$8000
_long_mods_L45
                BPL     _long_mods_L42
_long_mods_L43
                LDA     #21
                RTL
_long_mods_L42
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$E240
                STA     a
                TAY
                LDA     _fcc_long_hi
                STA     a+2
                TYA
                STZ     _fcc_long_hi
                LDA     #$0001
                STA     b
                TAY
                LDA     _fcc_long_hi
                STA     b+2
                TYA
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                PEI     _fcc_long_hi
                PHA
                LDA     b+2
                STA     _fcc_long_hi
                LDA     b
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_mods
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                TYA
                LDA     r+2
                STA     _fcc_long_hi
                LDA     r
                LDX     #0
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _long_mods_L47
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_mods_L46
_long_mods_L47
                LDA     #22
                RTL
_long_mods_L46
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$E240
                JSR     _fcc_long_neg
                STA     a
                TAY
                LDA     _fcc_long_hi
                STA     a+2
                TYA
                STZ     _fcc_long_hi
                LDA     #$0001
                STA     b
                TAY
                LDA     _fcc_long_hi
                STA     b+2
                TYA
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                PEI     _fcc_long_hi
                PHA
                LDA     b+2
                STA     _fcc_long_hi
                LDA     b
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_mods
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                TYA
                LDA     r+2
                STA     _fcc_long_hi
                LDA     r
                LDX     #0
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _long_mods_L49
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_mods_L48
_long_mods_L49
                LDA     #23
                RTL
_long_mods_L48
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$E240
                STA     a
                TAY
                LDA     _fcc_long_hi
                STA     a+2
                TYA
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$E240
                STA     b
                TAY
                LDA     _fcc_long_hi
                STA     b+2
                TYA
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                PEI     _fcc_long_hi
                PHA
                LDA     b+2
                STA     _fcc_long_hi
                LDA     b
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_mods
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                TYA
                LDA     r+2
                STA     _fcc_long_hi
                LDA     r
                LDX     #0
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _long_mods_L51
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_mods_L50
_long_mods_L51
                LDA     #24
                RTL
_long_mods_L50
                STZ     _fcc_long_hi
                LDA     #$3039
                STA     a
                TAY
                LDA     _fcc_long_hi
                STA     a+2
                TYA
                STZ     _fcc_long_hi
                LDA     #$0000
                STA     b
                TAY
                LDA     _fcc_long_hi
                STA     b+2
                TYA
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                PEI     _fcc_long_hi
                PHA
                LDA     b+2
                STA     _fcc_long_hi
                LDA     b
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_mods
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                TYA
                LDA     r+2
                STA     _fcc_long_hi
                LDA     r
                LDX     #12345
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _long_mods_L53
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_mods_L52
_long_mods_L53
                LDA     #25
                RTL
_long_mods_L52
                LDA     #42
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
