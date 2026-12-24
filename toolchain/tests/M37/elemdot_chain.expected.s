                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from elemdot_chain.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
                PHA
                PHA
main_stkok
                STZ     _fcc_img0
                LDA     #11
                STA     _elemdot_chain_vs
                LDA     #22
                STA     _elemdot_chain_vs+2
                LDA     _elemdot_chain_vs+2
                CMP     #22
                BNE     _elemdot_chain_L0
                LDA     _elemdot_chain_vs
                CMP     #11
                BNE     _elemdot_chain_L0
                LDA     _fcc_img0
                CLC
                ADC     #6
                STA     _fcc_img0
_elemdot_chain_L0
                LDA     #1
                STA     _fcc_img1
                LDA     #33
                STA     _elemdot_chain_vs+8
                LDA     _fcc_img1
                ASL
                ASL
                ASL
                CLC
                ADC     #_elemdot_chain_vs
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #44
                LDY     #2
                STA     [_fcc_fpr0],Y
                LDY     #2
                LDA     [_fcc_fpr0],Y
                CMP     #44
                BNE     _elemdot_chain_L1
                LDA     _elemdot_chain_vs+8
                CMP     #33
                BNE     _elemdot_chain_L1
                LDA     _elemdot_chain_vs+2
                CMP     #22
                BNE     _elemdot_chain_L1
                LDA     _fcc_img0
                CLC
                ADC     #6
                STA     _fcc_img0
_elemdot_chain_L1
                LDY     #2
                LDA     [_fcc_fpr0],Y
                INC
                INC
                LDY     #2
                STA     [_fcc_fpr0],Y
                LDY     #2
                LDA     [_fcc_fpr0],Y
                INC
                LDY     #2
                STA     [_fcc_fpr0],Y
                LDY     #2
                LDA     [_fcc_fpr0],Y
                CMP     #47
                BNE     _elemdot_chain_L2
                LDA     _elemdot_chain_vs+8
                CMP     #33
                BNE     _elemdot_chain_L2
                LDA     _fcc_img0
                CLC
                ADC     #6
                STA     _fcc_img0
_elemdot_chain_L2
                LDA     #_elemdot_chain_vs+8
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0
                CLC
                ADC     #4
                STA     _fcc_fpr0
                LDA     #65
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                LDA     #_elemdot_chain_vs+8
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0
                CLC
                ADC     #4
                INC
                INC
                STA     _fcc_fpr0
                LDA     #67
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                LDA     #_elemdot_chain_vs+8
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0
                CLC
                ADC     #4
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                CMP     #65
                BNE     _elemdot_chain_L3
                LDA     #_elemdot_chain_vs+8
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0
                CLC
                ADC     #4
                INC
                INC
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                CMP     #67
                BNE     _elemdot_chain_L3
                LDA     _elemdot_chain_vs+10
                CMP     #47
                BNE     _elemdot_chain_L3
                LDA     _fcc_img0
                CLC
                ADC     #6
                STA     _fcc_img0
_elemdot_chain_L3
                LDA     #55
                STA     _elemdot_chain_dp+10
                LDA     #66
                STA     _elemdot_chain_dp+12
                LDA     #77
                STA     _elemdot_chain_dp+14
                LDA     _elemdot_chain_dp+14
                CMP     #77
                BNE     _elemdot_chain_L4
                LDA     _elemdot_chain_dp+12
                CMP     #66
                BNE     _elemdot_chain_L4
                LDA     _elemdot_chain_dp+10
                CMP     #55
                BNE     _elemdot_chain_L4
                LDA     _fcc_img0
                CLC
                ADC     #6
                STA     _fcc_img0
_elemdot_chain_L4
                LDA     #88
                STA     _elemdot_chain_valstack
                LDA     #99
                STA     _elemdot_chain_valstack+2
                LDA     #100
                STA     _elemdot_chain_valstack+8
                LDY     #2
                LDA     _elemdot_chain_valstack+2
                TAX
                CMP     #99
                BNE     _elemdot_chain_L5
                LDA     _elemdot_chain_valstack
                TAX
                CMP     #88
                BNE     _elemdot_chain_L5
                LDY     #2
                LDA     _elemdot_chain_valstack+8
                TAX
                CMP     #100
                BNE     _elemdot_chain_L5
                LDA     _fcc_img0
                TAX
                CLC
                ADC     #6
                STA     _fcc_img0
_elemdot_chain_L5
                LDA     #123
                STA     _elemdot_chain_src+0
                LDA     #121
                STA     _elemdot_chain_vs+16
                LDA     #16
                CLC
                ADC     #_elemdot_chain_vs+2
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_ptr+2
                LDA     #_elemdot_chain_src
                STA     _fcc_fpr1
                JSR     _fcc_bank_from_carrier
                STA     _fcc_fpr1+2
                LDA     _fcc_fpr1
                LDY     #4
_elemdot_chain_L6
                LDA     [_fcc_fpr1],Y
                STA     [_fcc_fpr0],Y
                DEY
                DEY
                BPL     _elemdot_chain_L6
                LDA     _elemdot_chain_vs+18
                CMP     #123
                BNE     _elemdot_chain_L7
                LDA     _elemdot_chain_vs+16
                CMP     #121
                BNE     _elemdot_chain_L7
                LDA     _fcc_img0
                CLC
                ADC     #6
                STA     _fcc_img0
_elemdot_chain_L7
                LDA     _fcc_img0
                PLX
                PLX
                RTL
main_FRAMESIZE   EQU     4
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
