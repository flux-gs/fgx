                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from sizeof_paren_postfix.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT row
row            ENT
                PEI     _fcc_fb
                TSC
                DO      row_STKGUARD
                BCC     row_stkovf
                CMP     _fcc_stkfloor
                BCS     row_stkok
row_stkovf       JMP     _fcc_stkoflow
                FIN
row_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #6
                TAX
                CMP     #6
                BNE     _sizeof_paren_postfix_L1
                LDA     #6
                TAX
                CMP     #6
                BEQ     _sizeof_paren_postfix_L0
_sizeof_paren_postfix_L1
                LDA     #1
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_sizeof_paren_postfix_L0
                LDA     #4
                TAX
                CMP     #4
                BEQ     _sizeof_paren_postfix_L2
                LDA     #1
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_sizeof_paren_postfix_L2
                LDA     #0
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
row_FRAMESIZE   EQU     0
row_STKGUARD    EQU     0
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
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #4
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     3,S   ; fccstk d=0 b=3
                LDA     _fcc_fpr0
                STA     1,S   ; fccstk d=0 b=1
                LDA     #16
                TAX
                CMP     #16
                BNE     _sizeof_paren_postfix_L4
                LDA     #16
                TAX
                CMP     #16
                BEQ     _sizeof_paren_postfix_L3
_sizeof_paren_postfix_L4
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
_sizeof_paren_postfix_L3
                LDA     #16
                TAX
                CMP     #16
                BNE     _sizeof_paren_postfix_L6
                LDA     #16
                TAX
                CMP     #16
                BEQ     _sizeof_paren_postfix_L5
_sizeof_paren_postfix_L6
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
_sizeof_paren_postfix_L5
                LDA     #30
                TAX
                CMP     #30
                BNE     _sizeof_paren_postfix_L8
                LDA     #10
                TAX
                CMP     #10
                BEQ     _sizeof_paren_postfix_L7
_sizeof_paren_postfix_L8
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
_sizeof_paren_postfix_L7
                LDA     #10
                TAX
                CMP     #10
                BNE     _sizeof_paren_postfix_L10
                LDA     #10
                TAX
                CMP     #10
                BEQ     _sizeof_paren_postfix_L9
_sizeof_paren_postfix_L10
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
_sizeof_paren_postfix_L9
                LDA     #2
                TAX
                CMP     #2
                BEQ     _sizeof_paren_postfix_L11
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
_sizeof_paren_postfix_L11
                LDA     #16
                TAX
                CMP     #16
                BNE     _sizeof_paren_postfix_L13
                LDA     #10
                TAX
                CMP     #10
                BEQ     _sizeof_paren_postfix_L12
_sizeof_paren_postfix_L13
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
_sizeof_paren_postfix_L12
                LDA     #16
                TAX
                CMP     #16
                BNE     _sizeof_paren_postfix_L15
                LDA     #30
                TAX
                CMP     #30
                BEQ     _sizeof_paren_postfix_L14
_sizeof_paren_postfix_L15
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
_sizeof_paren_postfix_L14
                LDA     #96
                TAX
                CMP     #96
                BNE     _sizeof_paren_postfix_L17
                LDA     #48
                TAX
                CMP     #48
                BEQ     _sizeof_paren_postfix_L16
_sizeof_paren_postfix_L17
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
_sizeof_paren_postfix_L16
                LDA     #14
                TAX
                CMP     #14
                BNE     _sizeof_paren_postfix_L19
                LDA     #56
                TAX
                CMP     #56
                BEQ     _sizeof_paren_postfix_L18
_sizeof_paren_postfix_L19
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
_sizeof_paren_postfix_L18
                LDA     #20
                TAX
                CMP     #20
                BNE     _sizeof_paren_postfix_L21
                LDA     #4
                TAX
                CMP     #4
                BEQ     _sizeof_paren_postfix_L20
_sizeof_paren_postfix_L21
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
_sizeof_paren_postfix_L20
                LDA     #0
                STA     _fcc_fpr0
                STZ     _fcc_fpr0+2
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL row
                PLY
                PLY
                CMP     #0
                BEQ     _sizeof_paren_postfix_L22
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
_sizeof_paren_postfix_L22
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #4
                STA     _fcc_fpr0
                LDA     #3
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     #9
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #4
                CLC
                ADC     #15
                STA     _fcc_fpr0
                LDA     #5
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #4
                CLC
                ADC     #15
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                TAX
                CMP     #5
                BNE     _sizeof_paren_postfix_L24
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #4
                CLC
                ADC     #3
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                TAX
                CMP     #9
                BEQ     _sizeof_paren_postfix_L23
_sizeof_paren_postfix_L24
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
_sizeof_paren_postfix_L23
                LDA     #16
                TAX
                CMP     #16
                BEQ     _sizeof_paren_postfix_L25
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
_sizeof_paren_postfix_L25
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
main_FRAMESIZE   EQU     194
main_STKGUARD    EQU     1
                FGX2_RELOC_COUNT 4
