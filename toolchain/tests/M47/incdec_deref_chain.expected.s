                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from incdec_deref_chain.c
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
                STZ     _fcc_img0
                LDA     #1
                STA     3,S   ; fccstk d=0 b=3
                LDA     #0
                ASL
                ASL
                ASL
                CLC
                ADC     #player
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #store
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr1
                STA     [_fcc_fpr0]
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr1+2
                LDY     #2
                STA     [_fcc_fpr0],Y
                REP     #$20
                MX      %00
                LDA     #1
                ASL
                ASL
                ASL
                CLC
                ADC     #player
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #store+1
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr1
                STA     [_fcc_fpr0]
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr1+2
                LDY     #2
                STA     [_fcc_fpr0],Y
                REP     #$20
                MX      %00
                LDA     #0
                ASL
                ASL
                ASL
                CLC
                ADC     #player
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #5
                JSR     _fcc_long_from_int
                LDY     #4
                STA     [_fcc_fpr0],Y
                TAX
                LDA     _fcc_long_hi
                LDY     #6
                STA     [_fcc_fpr0],Y
                TXA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #player+8
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0
                STA     pp
                LDA     _fcc_fpr0+2
                STA     pp+2
                STA     _fcc_fpr0+2
                LDA     pp
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                PHA
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                INC
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                AND     #$00FF
                LDA     #0
                ASL
                ASL
                ASL
                CLC
                ADC     #player
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     [_fcc_fpr0]
                PHA
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                INC
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                AND     #$00FF
                LDA     3,S   ; fccstk d=0 b=3
                ASL
                ASL
                ASL
                CLC
                ADC     #player
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     [_fcc_fpr0]
                PHA
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                INC
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                AND     #$00FF
                LDA     pp+2
                STA     _fcc_fpr0+2
                LDA     pp
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                PHA
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                INC
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                LDA     #0
                ASL
                ASL
                ASL
                CLC
                ADC     #player
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     [_fcc_fpr0]
                PHA
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                DEC
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                LDA     pp+2
                STA     _fcc_fpr0+2
                LDA     pp
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                PHA
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                DEC
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                AND     #$00FF
                LDX     #0
                LDA:    store,X
                AND     #$00FF
                CMP     #10
                BNE     _incdec_deref_chain_L0
                LDA     _fcc_img0
                CLC
                ADC     #7
                STA     _fcc_img0
_incdec_deref_chain_L0
                LDX     #1
                LDA:    store,X
                AND     #$00FF
                CMP     #22
                BNE     _incdec_deref_chain_L1
                LDA     _fcc_img0
                CLC
                ADC     #7
                STA     _fcc_img0
_incdec_deref_chain_L1
                LDA     pp
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #player+8
                STA     _fcc_fpr1
                PLA
                LDA     pp
                CMP     _fcc_fpr1
                BNE     _incdec_deref_chain_L2
                SEP     #$20
                MX      %10
                LDA     pp+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BNE     _incdec_deref_chain_L2
                LDA     #1
                ASL
                ASL
                ASL
                CLC
                ADC     #player
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     [_fcc_fpr0]
                PHA
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #store+1
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BNE     _incdec_deref_chain_L2
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BNE     _incdec_deref_chain_L2
                LDA     _fcc_img0
                CLC
                ADC     #7
                STA     _fcc_img0
_incdec_deref_chain_L2
                LDA     #0
                ASL
                ASL
                ASL
                CLC
                ADC     #player
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDY     #6
                LDA     [_fcc_fpr0],Y
                STA     _fcc_long_hi
                LDY     #4
                LDA     [_fcc_fpr0],Y
                LDX     #5
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _incdec_deref_chain_L3
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _incdec_deref_chain_L3
                LDA     _fcc_img0
                CLC
                ADC     #7
                STA     _fcc_img0
_incdec_deref_chain_L3
                LDA     #1
                ASL
                ASL
                ASL
                CLC
                ADC     #player
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     [_fcc_fpr0]
                PHA
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                STA     _fcc_tmp_b
                DEC
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                LDA     _fcc_tmp_b
                CMP     #22
                BNE     _incdec_deref_chain_L4
                LDX     #1
                LDA:    store,X
                AND     #$00FF
                CMP     #21
                BNE     _incdec_deref_chain_L4
                LDA     _fcc_img0
                CLC
                ADC     #7
                STA     _fcc_img0
_incdec_deref_chain_L4
                LDA     pp+2
                STA     _fcc_fpr0+2
                LDA     pp
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                PHA
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                INC
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                AND     #$00FF
                TAX
                CMP     #22
                BNE     _incdec_deref_chain_L5
                LDA     _fcc_img0
                TAX
                CLC
                ADC     #7
                STA     _fcc_img0
_incdec_deref_chain_L5
                LDA     _fcc_img0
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
