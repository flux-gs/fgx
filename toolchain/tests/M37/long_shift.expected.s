                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from long_shift.c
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
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$0001
                STA     a
                TAY
                LDA     _fcc_long_hi
                STA     a+2
                TYA
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                ASL
                ROL     _fcc_long_hi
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
                BNE     _long_shift_L1
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_shift_L0
_long_shift_L1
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
_long_shift_L0
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$0001
                STA     a
                TAY
                LDA     _fcc_long_hi
                STA     a+2
                TYA
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                ASL
                ROL     _fcc_long_hi
                ASL
                ROL     _fcc_long_hi
                ASL
                ROL     _fcc_long_hi
                ASL
                ROL     _fcc_long_hi
                ASL
                ROL     _fcc_long_hi
                ASL
                ROL     _fcc_long_hi
                ASL
                ROL     _fcc_long_hi
                ASL
                ROL     _fcc_long_hi
                ASL
                ROL     _fcc_long_hi
                ASL
                ROL     _fcc_long_hi
                ASL
                ROL     _fcc_long_hi
                ASL
                ROL     _fcc_long_hi
                ASL
                ROL     _fcc_long_hi
                ASL
                ROL     _fcc_long_hi
                ASL
                ROL     _fcc_long_hi
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                TYA
                LDA     r+2
                STA     _fcc_long_hi
                LDA     r
                LDX     #32768
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _long_shift_L3
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_shift_L2
_long_shift_L3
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
_long_shift_L2
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$1234
                STA     a
                TAY
                LDA     _fcc_long_hi
                STA     a+2
                TYA
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                ASL
                ROL     _fcc_long_hi
                ASL
                ROL     _fcc_long_hi
                ASL
                ROL     _fcc_long_hi
                ASL
                ROL     _fcc_long_hi
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                TYA
                LDA     r+2
                STA     _fcc_long_hi
                LDA     r
                LDX     #9024
                STX     _fcc_long_b_lo
                LDX     #1
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _long_shift_L5
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_shift_L4
_long_shift_L5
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
_long_shift_L4
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$8000
                STA     a
                TAY
                LDA     _fcc_long_hi
                STA     a+2
                TYA
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                ASL
                ROL     _fcc_long_hi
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
                LDX     #1
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _long_shift_L7
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_shift_L6
_long_shift_L7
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
_long_shift_L6
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$0001
                JSR     _fcc_long_neg
                STA     a
                TAY
                LDA     _fcc_long_hi
                STA     a+2
                TYA
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                ASL
                ROL     _fcc_long_hi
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
                BNE     _long_shift_L9
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_shift_L8
_long_shift_L9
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
_long_shift_L8
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$0001
                STA     a
                TAY
                LDA     _fcc_long_hi
                STA     a+2
                TYA
                LDA     a
                STA     _fcc_long_hi
                LDA     #0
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
                LDX     #1
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _long_shift_L11
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_shift_L10
_long_shift_L11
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
_long_shift_L10
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$1234
                STA     a
                TAY
                LDA     _fcc_long_hi
                STA     a+2
                TYA
                LDA     a
                STA     _fcc_long_hi
                LDA     #0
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
                LDX     #4660
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _long_shift_L13
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_shift_L12
_long_shift_L13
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
_long_shift_L12
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$0001
                STA     a
                TAY
                LDA     _fcc_long_hi
                STA     a+2
                TYA
                LDA     a
                ASL
                STA     _fcc_long_hi
                LDA     #0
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
                LDX     #2
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _long_shift_L15
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_shift_L14
_long_shift_L15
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
_long_shift_L14
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$0001
                STA     a
                TAY
                LDA     _fcc_long_hi
                STA     a+2
                TYA
                LDA     a
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                STA     _fcc_long_hi
                LDA     #0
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
                LDX     #32768
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _long_shift_L17
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_shift_L16
_long_shift_L17
                LDA     #9
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_long_shift_L16
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$2340
                STA     ua
                TAY
                LDA     _fcc_long_hi
                STA     ua+2
                TYA
                LDA     ua+2
                STA     _fcc_long_hi
                LDA     ua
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
                STA     _fcc_long_hi
                LDA     _fcc_long_b_hi
                STA     ur
                TAY
                LDA     _fcc_long_hi
                STA     ur+2
                TYA
                LDA     ur+2
                STA     _fcc_long_hi
                LDA     ur
                LDX     #4660
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _long_shift_L19
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_shift_L18
_long_shift_L19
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
_long_shift_L18
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$0000
                STA     ua
                TAY
                LDA     _fcc_long_hi
                STA     ua+2
                TYA
                LDA     ua+2
                STA     _fcc_long_hi
                LDA     ua
                STA     _fcc_long_b_hi
                LDA     _fcc_long_hi
                LSR
                ROR     _fcc_long_b_hi
                STA     _fcc_long_hi
                LDA     _fcc_long_b_hi
                STA     ur
                TAY
                LDA     _fcc_long_hi
                STA     ur+2
                TYA
                LDA     ur+2
                STA     _fcc_long_hi
                LDA     ur
                LDX     #32768
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _long_shift_L21
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_shift_L20
_long_shift_L21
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
_long_shift_L20
                LDA     #$0003
                STA     _fcc_long_hi
                LDA     #$0000
                STA     ua
                TAY
                LDA     _fcc_long_hi
                STA     ua+2
                TYA
                LDA     ua+2
                STA     _fcc_long_hi
                LDA     ua
                STA     _fcc_long_b_hi
                LDA     _fcc_long_hi
                LSR
                ROR     _fcc_long_b_hi
                STA     _fcc_long_hi
                LDA     _fcc_long_b_hi
                STA     ur
                TAY
                LDA     _fcc_long_hi
                STA     ur+2
                TYA
                LDA     ur+2
                STA     _fcc_long_hi
                LDA     ur
                LDX     #32768
                STX     _fcc_long_b_lo
                LDX     #1
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _long_shift_L23
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_shift_L22
_long_shift_L23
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
_long_shift_L22
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFF
                STA     ua
                TAY
                LDA     _fcc_long_hi
                STA     ua+2
                TYA
                LDA     ua+2
                STA     _fcc_long_hi
                LDA     ua
                LDX     #15
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_shru
                STA     ur
                TAY
                LDA     _fcc_long_hi
                STA     ur+2
                TYA
                LDA     ur+2
                STA     _fcc_long_hi
                LDA     ur
                LDX     #65535
                STX     _fcc_long_b_lo
                LDX     #1
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _long_shift_L25
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_shift_L24
_long_shift_L25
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
_long_shift_L24
                LDA     #$1234
                STA     _fcc_long_hi
                LDA     #$5678
                STA     ua
                TAY
                LDA     _fcc_long_hi
                STA     ua+2
                TYA
                LDA     ua+2
                STA     _fcc_long_hi
                LDA     _fcc_long_hi
                STZ     _fcc_long_hi
                STA     ur
                TAY
                LDA     _fcc_long_hi
                STA     ur+2
                TYA
                LDA     ur+2
                STA     _fcc_long_hi
                LDA     ur
                LDX     #4660
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _long_shift_L27
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_shift_L26
_long_shift_L27
                LDA     #14
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_long_shift_L26
                LDA     #$1234
                STA     _fcc_long_hi
                LDA     #$5678
                STA     ua
                TAY
                LDA     _fcc_long_hi
                STA     ua+2
                TYA
                LDA     ua+2
                STA     _fcc_long_hi
                LDA     _fcc_long_hi
                LSR
                LSR
                LSR
                LSR
                STZ     _fcc_long_hi
                STA     ur
                TAY
                LDA     _fcc_long_hi
                STA     ur+2
                TYA
                LDA     ur+2
                STA     _fcc_long_hi
                LDA     ur
                LDX     #291
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _long_shift_L29
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_shift_L28
_long_shift_L29
                LDA     #15
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_long_shift_L28
                LDA     #$FFFF
                STA     _fcc_long_hi
                LDA     #$FFFF
                STA     ua
                TAY
                LDA     _fcc_long_hi
                STA     ua+2
                TYA
                LDA     ua+2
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
                STA     ur
                TAY
                LDA     _fcc_long_hi
                STA     ur+2
                TYA
                LDA     ur+2
                STA     _fcc_long_hi
                LDA     ur
                LDX     #1
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _long_shift_L31
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_shift_L30
_long_shift_L31
                LDA     #16
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_long_shift_L30
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$2340
                STA     a
                TAY
                LDA     _fcc_long_hi
                STA     a+2
                TYA
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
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
                CPX     #$8000
                BCC     _long_shift_L32
                ORA     #$F000
_long_shift_L32
                STA     _fcc_long_hi
                LDA     _fcc_long_b_hi
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                TYA
                LDA     r+2
                STA     _fcc_long_hi
                LDA     r
                LDX     #4660
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _long_shift_L34
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_shift_L33
_long_shift_L34
                LDA     #17
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_long_shift_L33
                LDA     #$1234
                STA     _fcc_long_hi
                LDA     #$5678
                STA     a
                TAY
                LDA     _fcc_long_hi
                STA     a+2
                TYA
                LDA     a+2
                STA     _fcc_long_hi
                LDA     _fcc_long_hi
                LDX     #0
                CMP     #$8000
                BCC     _long_shift_L35
                LDX     #$FFFF
_long_shift_L35
                STX     _fcc_long_hi
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                TYA
                LDA     r+2
                STA     _fcc_long_hi
                LDA     r
                LDX     #4660
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _long_shift_L37
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_shift_L36
_long_shift_L37
                LDA     #18
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_long_shift_L36
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$0001
                JSR     _fcc_long_neg
                STA     a
                TAY
                LDA     _fcc_long_hi
                STA     a+2
                TYA
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                LDX     _fcc_long_hi
                STA     _fcc_long_b_hi
                LDA     _fcc_long_hi
                LSR
                ROR     _fcc_long_b_hi
                CPX     #$8000
                BCC     _long_shift_L38
                ORA     #$8000
_long_shift_L38
                STA     _fcc_long_hi
                LDA     _fcc_long_b_hi
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                TYA
                LDA     r+2
                STA     _fcc_long_hi
                LDA     r
                LDX     #65535
                STX     _fcc_long_b_lo
                LDX     #65535
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _long_shift_L40
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_shift_L39
_long_shift_L40
                LDA     #19
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_long_shift_L39
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$0002
                JSR     _fcc_long_neg
                STA     a
                TAY
                LDA     _fcc_long_hi
                STA     a+2
                TYA
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                LDX     _fcc_long_hi
                STA     _fcc_long_b_hi
                LDA     _fcc_long_hi
                LSR
                ROR     _fcc_long_b_hi
                CPX     #$8000
                BCC     _long_shift_L41
                ORA     #$8000
_long_shift_L41
                STA     _fcc_long_hi
                LDA     _fcc_long_b_hi
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                TYA
                LDA     r+2
                STA     _fcc_long_hi
                LDA     r
                LDX     #65535
                STX     _fcc_long_b_lo
                LDX     #65535
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _long_shift_L43
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_shift_L42
_long_shift_L43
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
_long_shift_L42
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$0400
                JSR     _fcc_long_neg
                STA     a
                TAY
                LDA     _fcc_long_hi
                STA     a+2
                TYA
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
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
                LSR
                ROR     _fcc_long_b_hi
                CPX     #$8000
                BCC     _long_shift_L44
                ORA     #$FFC0
_long_shift_L44
                STA     _fcc_long_hi
                LDA     _fcc_long_b_hi
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                TYA
                LDA     r+2
                STA     _fcc_long_hi
                LDA     r
                LDX     #65535
                STX     _fcc_long_b_lo
                LDX     #65535
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _long_shift_L46
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_shift_L45
_long_shift_L46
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
_long_shift_L45
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$0401
                JSR     _fcc_long_neg
                STA     a
                TAY
                LDA     _fcc_long_hi
                STA     a+2
                TYA
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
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
                LSR
                ROR     _fcc_long_b_hi
                CPX     #$8000
                BCC     _long_shift_L47
                ORA     #$FFC0
_long_shift_L47
                STA     _fcc_long_hi
                LDA     _fcc_long_b_hi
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
                BNE     _long_shift_L49
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_shift_L48
_long_shift_L49
                LDA     #22
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_long_shift_L48
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$0000
                JSR     _fcc_long_neg
                STA     a
                TAY
                LDA     _fcc_long_hi
                STA     a+2
                TYA
                LDA     a+2
                STA     _fcc_long_hi
                LDA     _fcc_long_hi
                LDX     #0
                CMP     #$8000
                BCC     _long_shift_L50
                LDX     #$FFFF
_long_shift_L50
                STX     _fcc_long_hi
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                TYA
                LDA     r+2
                STA     _fcc_long_hi
                LDA     r
                LDX     #65535
                STX     _fcc_long_b_lo
                LDX     #65535
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _long_shift_L52
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_shift_L51
_long_shift_L52
                LDA     #23
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_long_shift_L51
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$0001
                JSR     _fcc_long_neg
                STA     a
                TAY
                LDA     _fcc_long_hi
                STA     a+2
                TYA
                LDA     a+2
                STA     _fcc_long_hi
                LDA     _fcc_long_hi
                LDX     #0
                CMP     #$8000
                BCC     _long_shift_L53
                LDX     #$FFFF
_long_shift_L53
                STX     _fcc_long_hi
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
                BNE     _long_shift_L55
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_shift_L54
_long_shift_L55
                LDA     #24
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_long_shift_L54
                LDA     #$8000
                STA     _fcc_long_hi
                LDA     #$0000
                JSR     _fcc_long_neg
                STA     a
                TAY
                LDA     _fcc_long_hi
                STA     a+2
                TYA
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                LDX     #31
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_shr
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                TYA
                LDA     r+2
                STA     _fcc_long_hi
                LDA     r
                LDX     #65535
                STX     _fcc_long_b_lo
                LDX     #65535
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _long_shift_L57
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_shift_L56
_long_shift_L57
                LDA     #25
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_long_shift_L56
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$8000
                JSR     _fcc_long_neg
                STA     a
                TAY
                LDA     _fcc_long_hi
                STA     a+2
                TYA
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                LDX     #15
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_shr
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                TYA
                LDA     r+2
                STA     _fcc_long_hi
                LDA     r
                LDX     #65535
                STX     _fcc_long_b_lo
                LDX     #65535
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _long_shift_L59
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_shift_L58
_long_shift_L59
                LDA     #26
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_long_shift_L58
                LDA     #$8000
                STA     _fcc_long_hi
                LDA     #$0000
                JSR     _fcc_long_neg
                STA     a
                TAY
                LDA     _fcc_long_hi
                STA     a+2
                TYA
                LDA     a+2
                STA     _fcc_long_hi
                LDA     _fcc_long_hi
                LDX     #0
                CMP     #$8000
                BCC     _long_shift_L60
                LDX     #$FFFF
_long_shift_L60
                STX     _fcc_long_hi
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                TYA
                LDA     r+2
                STA     _fcc_long_hi
                LDA     r
                LDX     #32768
                STX     _fcc_long_b_lo
                LDX     #65535
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _long_shift_L62
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_shift_L61
_long_shift_L62
                LDA     #27
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_long_shift_L61
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$0003
                STA     a
                TAY
                LDA     _fcc_long_hi
                STA     a+2
                TYA
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                ASL
                ROL     _fcc_long_hi
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                TYA
                LDA     r+2
                STA     _fcc_long_hi
                LDA     r
                LDX     #6
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _long_shift_L64
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_shift_L63
_long_shift_L64
                LDA     #28
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_long_shift_L63
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$8000
                STA     a
                TAY
                LDA     _fcc_long_hi
                STA     a+2
                TYA
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                ASL
                ROL     _fcc_long_hi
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
                LDX     #1
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _long_shift_L66
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_shift_L65
_long_shift_L66
                LDA     #29
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_long_shift_L65
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$0003
                JSR     _fcc_long_neg
                STA     a
                TAY
                LDA     _fcc_long_hi
                STA     a+2
                TYA
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                ASL
                ROL     _fcc_long_hi
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                TYA
                LDA     r+2
                STA     _fcc_long_hi
                LDA     r
                LDX     #65530
                STX     _fcc_long_b_lo
                LDX     #65535
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _long_shift_L68
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_shift_L67
_long_shift_L68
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
_long_shift_L67
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$0005
                STA     a
                TAY
                LDA     _fcc_long_hi
                STA     a+2
                TYA
                LDA     a
                STA     _fcc_long_hi
                LDA     #0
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
                LDX     #5
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _long_shift_L70
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_shift_L69
_long_shift_L70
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
_long_shift_L69
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$0007
                STA     a
                TAY
                LDA     _fcc_long_hi
                STA     a+2
                TYA
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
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
                BNE     _long_shift_L72
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_shift_L71
_long_shift_L72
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
_long_shift_L71
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$0064
                STA     a
                TAY
                LDA     _fcc_long_hi
                STA     a+2
                TYA
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                LDX     #3
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_mul
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                TYA
                LDA     r+2
                STA     _fcc_long_hi
                LDA     r
                LDX     #300
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _long_shift_L74
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_shift_L73
_long_shift_L74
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
_long_shift_L73
                LDA     #$1234
                STA     _fcc_long_hi
                LDA     #$5678
                STA     a
                TAY
                LDA     _fcc_long_hi
                STA     a+2
                TYA
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                TYA
                LDA     r+2
                STA     _fcc_long_hi
                LDA     r
                LDX     #22136
                STX     _fcc_long_b_lo
                LDX     #4660
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _long_shift_L76
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_shift_L75
_long_shift_L76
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
_long_shift_L75
                LDA     #$1234
                STA     _fcc_long_hi
                LDA     #$5678
                STA     a
                TAY
                LDA     _fcc_long_hi
                STA     a+2
                TYA
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                TYA
                LDA     r+2
                STA     _fcc_long_hi
                LDA     r
                LDX     #22136
                STX     _fcc_long_b_lo
                LDX     #4660
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _long_shift_L78
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_shift_L77
_long_shift_L78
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
_long_shift_L77
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$0001
                STA     a
                TAY
                LDA     _fcc_long_hi
                STA     a+2
                TYA
                LDA     a+2
                STA     _fcc_long_hi
                LDA     a
                ASL
                ROL     _fcc_long_hi
                ASL
                ROL     _fcc_long_hi
                ASL
                ROL     _fcc_long_hi
                ASL
                ROL     _fcc_long_hi
                STA     r
                TAY
                LDA     _fcc_long_hi
                STA     r+2
                TYA
                LDA     r+2
                STA     _fcc_long_hi
                LDA     r
                LDX     #16
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _long_shift_L80
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_shift_L79
_long_shift_L80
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
_long_shift_L79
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
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
