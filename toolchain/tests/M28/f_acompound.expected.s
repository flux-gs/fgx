                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from f_acompound.c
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
                LDA     #lg
                PHA
                LDA     #0
                ASL
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$86A0
                TAY
                LDA     1,S
                TAX
                TYA
                STA:    $0000,X
                LDA     _fcc_long_hi
                STA:    $0002,X
                PLA
                LDA     #lg
                PHA
                LDA     #0
                ASL
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     1,S
                TAX
                LDA:    $0002,X
                STA     _fcc_long_hi
                LDA:    $0000,X
                PEI     _fcc_long_hi
                PHA
                STZ     _fcc_long_hi
                LDA     #$C350
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                TAY
                LDA     1,S
                TAX
                TYA
                STA:    $0000,X
                LDA     _fcc_long_hi
                STA:    $0002,X
                PLA
                LDA     #0
                ASL
                ASL
                TAX
                LDA:    lg+2,X
                STA     _fcc_long_hi
                LDA:    lg,X
                LDX     #18928
                STX     _fcc_long_b_lo
                LDX     #2
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _f_acompound_L1
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _f_acompound_L0
_f_acompound_L1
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
_f_acompound_L0
                LDA     #lg
                PHA
                LDA     #1
                ASL
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #$0003
                STA     _fcc_long_hi
                LDA     #$0D40
                TAY
                LDA     1,S
                TAX
                TYA
                STA:    $0000,X
                LDA     _fcc_long_hi
                STA:    $0002,X
                PLA
                LDA     #lg
                PHA
                LDA     #1
                ASL
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     1,S
                TAX
                LDA:    $0002,X
                STA     _fcc_long_hi
                LDA:    $0000,X
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #5
                JSR     _fcc_long_from_int
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_sub
                TAY
                LDA     1,S
                TAX
                TYA
                STA:    $0000,X
                LDA     _fcc_long_hi
                STA:    $0002,X
                PLA
                LDA     #1
                ASL
                ASL
                TAX
                LDA:    lg+2,X
                STA     _fcc_long_hi
                LDA:    lg,X
                LDX     #3387
                STX     _fcc_long_b_lo
                LDX     #3
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _f_acompound_L3
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _f_acompound_L2
_f_acompound_L3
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
_f_acompound_L2
                LDA     #2
                STA     1,S   ; fccstk d=0 b=1
                LDA     #lg
                PHA
                LDA     3,S   ; fccstk d=2 b=1
                ASL
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                STZ     _fcc_long_hi
                LDA     #$3039
                TAY
                LDA     1,S
                TAX
                TYA
                STA:    $0000,X
                LDA     _fcc_long_hi
                STA:    $0002,X
                PLA
                LDA     #lg
                PHA
                LDA     3,S   ; fccstk d=2 b=1
                ASL
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     1,S
                TAX
                LDA:    $0002,X
                STA     _fcc_long_hi
                LDA:    $0000,X
                PEI     _fcc_long_hi
                PHA
                STZ     _fcc_long_hi
                LDA     #$0005
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                TAY
                LDA     1,S
                TAX
                TYA
                STA:    $0000,X
                LDA     _fcc_long_hi
                STA:    $0002,X
                PLA
                LDA     #2
                ASL
                ASL
                TAX
                LDA:    lg+2,X
                STA     _fcc_long_hi
                LDA:    lg,X
                LDX     #12350
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _f_acompound_L5
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _f_acompound_L4
_f_acompound_L5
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
_f_acompound_L4
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                INC
                INC
                PHA
                LDA     #0
                ASL
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$3880
                TAY
                LDA     1,S
                STA     _fcc_ptr
                STZ     _fcc_ptr+2
                TYA
                STA     [_fcc_ptr]
                LDA     _fcc_ptr
                INC
                INC
                STA     _fcc_ptr
                LDA     _fcc_long_hi
                STA     [_fcc_ptr]
                PLA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                INC
                INC
                PHA
                LDA     #0
                ASL
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     1,S
                TAX
                STX     _fcc_ptr
                STZ     _fcc_ptr+2
                LDA     [_fcc_ptr]
                PHA
                LDA     _fcc_ptr
                CLC
                ADC     #2
                STA     _fcc_ptr
                LDA     [_fcc_ptr]
                STA     _fcc_long_hi
                PLA
                PEI     _fcc_long_hi
                PHA
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$3880
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                TAY
                LDA     1,S
                TAX
                TYA
                STX     _fcc_ptr
                PHA
                STZ     _fcc_ptr+2
                PLA
                STA     [_fcc_ptr]
                LDA     _fcc_ptr
                INC
                INC
                STA     _fcc_ptr
                LDA     _fcc_long_hi
                STA     [_fcc_ptr]
                PLA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                INC
                INC
                PHA
                LDA     #0
                ASL
                ASL
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                STZ     _fcc_ptr+2
                LDA     [_fcc_ptr]
                STA     _fcc_long_b_lo
                LDA     _fcc_ptr
                INC
                INC
                STA     _fcc_ptr
                LDA     [_fcc_ptr]
                STA     _fcc_long_hi
                LDA     _fcc_long_b_lo
                LDX     #28928
                STX     _fcc_long_b_lo
                LDX     #2
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _f_acompound_L7
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _f_acompound_L6
_f_acompound_L7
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
_f_acompound_L6
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                INC
                INC
                PHA
                LDA     #2
                ASL
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$1170
                TAY
                LDA     1,S
                STA     _fcc_ptr
                STZ     _fcc_ptr+2
                TYA
                STA     [_fcc_ptr]
                LDA     _fcc_ptr
                INC
                INC
                STA     _fcc_ptr
                LDA     _fcc_long_hi
                STA     [_fcc_ptr]
                PLA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                INC
                INC
                PHA
                LDA     #2
                ASL
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     1,S
                TAX
                STX     _fcc_ptr
                STZ     _fcc_ptr+2
                LDA     [_fcc_ptr]
                PHA
                LDA     _fcc_ptr
                CLC
                ADC     #2
                STA     _fcc_ptr
                LDA     [_fcc_ptr]
                STA     _fcc_long_hi
                PLA
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #1
                JSR     _fcc_long_from_int
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                TAY
                LDA     1,S
                TAX
                TYA
                STX     _fcc_ptr
                PHA
                STZ     _fcc_ptr+2
                PLA
                STA     [_fcc_ptr]
                LDA     _fcc_ptr
                INC
                INC
                STA     _fcc_ptr
                LDA     _fcc_long_hi
                STA     [_fcc_ptr]
                PLA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                INC
                INC
                PHA
                LDA     #2
                ASL
                ASL
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                STZ     _fcc_ptr+2
                LDA     [_fcc_ptr]
                STA     _fcc_long_b_lo
                LDA     _fcc_ptr
                INC
                INC
                STA     _fcc_ptr
                LDA     [_fcc_ptr]
                STA     _fcc_long_hi
                LDA     _fcc_long_b_lo
                LDX     #4465
                STX     _fcc_long_b_lo
                LDX     #1
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _f_acompound_L9
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _f_acompound_L8
_f_acompound_L9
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
_f_acompound_L8
                LDA     #fg
                PHA
                LDA     #0
                ASL
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #16376
                STA     _fcc_q3
                STZ     _fcc_q2
                STZ     _fcc_long_hi
                LDA     #0
                FGX2_FARCALL _fcc_dtof
                TAY
                LDA     1,S
                TAX
                TYA
                STA:    $0000,X
                LDA     _fcc_long_hi
                STA:    $0002,X
                PLA
                LDA     fg+2
                STA     _fcc_long_hi
                LDA     fg
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #fg
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _fcc_dfromf
                TAY
                PLA
                STA     _fcc_fpr0
                PLA
                STA     _fcc_fpr0+2
                TYA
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
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _fcc_dadd
                TAY
                PLA
                STA     _fcc_fpr0
                PLA
                STA     _fcc_fpr0+2
                TYA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _fcc_dtof
                TAY
                PLA
                STA     _fcc_fpr0
                PLA
                STA     _fcc_fpr0+2
                TYA
                STA     [_fcc_fpr0]
                TAX
                LDA     _fcc_long_hi
                LDY     #2
                STA     [_fcc_fpr0],Y
                TXA
                LDA     #0
                ASL
                ASL
                TAX
                LDA:    fg+2,X
                STA     _fcc_long_hi
                LDA:    fg,X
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
                FGX2_FARCALL _fcc_dmul
                FGX2_FARCALL _fcc_dtol
                TAX
                CMP     #7
                BEQ     _f_acompound_L10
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
_f_acompound_L10
                LDA     #fg
                PHA
                LDA     #1
                ASL
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #16420
                STA     _fcc_q3
                STZ     _fcc_q2
                STZ     _fcc_long_hi
                LDA     #0
                FGX2_FARCALL _fcc_dtof
                TAY
                LDA     1,S
                TAX
                TYA
                STA:    $0000,X
                LDA     _fcc_long_hi
                STA:    $0002,X
                PLA
                LDA     fg+6
                STA     _fcc_long_hi
                LDA     fg+4
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #fg+4
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _fcc_dfromf
                TAY
                PLA
                STA     _fcc_fpr0
                PLA
                STA     _fcc_fpr0+2
                TYA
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
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _fcc_dsub
                TAY
                PLA
                STA     _fcc_fpr0
                PLA
                STA     _fcc_fpr0+2
                TYA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _fcc_dtof
                TAY
                PLA
                STA     _fcc_fpr0
                PLA
                STA     _fcc_fpr0+2
                TYA
                STA     [_fcc_fpr0]
                TAX
                LDA     _fcc_long_hi
                LDY     #2
                STA     [_fcc_fpr0],Y
                TXA
                LDA     #1
                ASL
                ASL
                TAX
                LDA:    fg+2,X
                STA     _fcc_long_hi
                LDA:    fg,X
                JSR     _fcc_ftoi
                TAX
                CMP     #7
                BEQ     _f_acompound_L11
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
_f_acompound_L11
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #14
                PHA
                LDA     #0
                ASL
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #16384
                STA     _fcc_q3
                STZ     _fcc_q2
                STZ     _fcc_long_hi
                LDA     #0
                FGX2_FARCALL _fcc_dtof
                TAY
                LDA     1,S
                STA     _fcc_ptr
                STZ     _fcc_ptr+2
                TYA
                STA     [_fcc_ptr]
                LDA     _fcc_ptr
                INC
                INC
                STA     _fcc_ptr
                LDA     _fcc_long_hi
                STA     [_fcc_ptr]
                PLA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #14
                STA     _fcc_fpr0
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_long_hi
                LDA     [_fcc_fpr0]
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _fcc_dfromf
                TAY
                PLA
                STA     _fcc_fpr0
                PLA
                STA     _fcc_fpr0+2
                TYA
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
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _fcc_dmul
                TAY
                PLA
                STA     _fcc_fpr0
                PLA
                STA     _fcc_fpr0+2
                TYA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _fcc_dtof
                TAY
                PLA
                STA     _fcc_fpr0
                PLA
                STA     _fcc_fpr0+2
                TYA
                STA     [_fcc_fpr0]
                TAX
                LDA     _fcc_long_hi
                LDY     #2
                STA     [_fcc_fpr0],Y
                TXA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #14
                PHA
                LDA     #0
                ASL
                ASL
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                STZ     _fcc_ptr+2
                LDA     [_fcc_ptr]
                STA     _fcc_long_b_lo
                LDA     _fcc_ptr
                CLC
                ADC     #2
                STA     _fcc_ptr
                LDA     [_fcc_ptr]
                STA     _fcc_long_hi
                LDA     _fcc_long_b_lo
                JSR     _fcc_ftoi
                TAX
                CMP     #6
                BEQ     _f_acompound_L12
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
_f_acompound_L12
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #14
                PHA
                LDA     #1
                ASL
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #16404
                STA     _fcc_q3
                STZ     _fcc_q2
                STZ     _fcc_long_hi
                LDA     #0
                FGX2_FARCALL _fcc_dtof
                TAY
                LDA     1,S
                STA     _fcc_ptr
                STZ     _fcc_ptr+2
                TYA
                STA     [_fcc_ptr]
                LDA     _fcc_ptr
                INC
                INC
                STA     _fcc_ptr
                LDA     _fcc_long_hi
                STA     [_fcc_ptr]
                PLA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #14
                PHA
                LDA     #1
                ASL
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     1,S
                TAX
                STX     _fcc_ptr
                STZ     _fcc_ptr+2
                LDA     [_fcc_ptr]
                PHA
                LDA     _fcc_ptr
                CLC
                ADC     #2
                STA     _fcc_ptr
                LDA     [_fcc_ptr]
                STA     _fcc_long_hi
                PLA
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #3
                JSR     _fcc_itof
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_fadd
                TAY
                LDA     1,S
                TAX
                TYA
                STX     _fcc_ptr
                PHA
                STZ     _fcc_ptr+2
                PLA
                STA     [_fcc_ptr]
                LDA     _fcc_ptr
                INC
                INC
                STA     _fcc_ptr
                LDA     _fcc_long_hi
                STA     [_fcc_ptr]
                PLA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #14
                PHA
                LDA     #1
                ASL
                ASL
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                STZ     _fcc_ptr+2
                LDA     [_fcc_ptr]
                STA     _fcc_long_b_lo
                LDA     _fcc_ptr
                CLC
                ADC     #2
                STA     _fcc_ptr
                LDA     [_fcc_ptr]
                STA     _fcc_long_hi
                LDA     _fcc_long_b_lo
                JSR     _fcc_ftoi
                TAX
                CMP     #8
                BEQ     _f_acompound_L13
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
_f_acompound_L13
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
main_FRAMESIZE   EQU     26
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 18
