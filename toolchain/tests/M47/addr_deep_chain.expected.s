                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from addr_deep_chain.c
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
                STZ     _fcc_img1
                LDA     #0
                STA     _fcc_img0
_addr_deep_chain_L0
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img0
                TAX
                SEC
                SBC     #2
                BVC     _addr_deep_chain_L3
                EOR     #$8000
_addr_deep_chain_L3
                BMI     *+5
                BRL     _addr_deep_chain_L2
                LDA     _fcc_img0
                ASL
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
                CLC
                ADC     #4
                STA     _fcc_fpr0
                LDA     #3
                CLC
                ADC     _fcc_img0
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                LDA     _fcc_img0
                ASL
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
                CLC
                ADC     #4
                CLC
                ADC     #4
                STA     _fcc_fpr0
                LDA     #7
                CLC
                ADC     _fcc_img0
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                LDA     _fcc_img0
                ASL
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
                STA     _fcc_fpr1
                LDA     _fcc_fpr0+2
                STA     _fcc_fpr1+2
                LDA     _fcc_fpr1
                CLC
                ADC     #4
                STA     _fcc_fpr1
                LDA     _fcc_img0
                ASL
                ASL
                CLC
                ADC     _fcc_fpr1
                STA     _fcc_fpr1
                LDY     #12
                STA     [_fcc_fpr0],Y
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr1+2
                LDY     #14
                STA     [_fcc_fpr0],Y
                REP     #$20
                MX      %00
_addr_deep_chain_L1
                INC     _fcc_img0
                BRL     _addr_deep_chain_L0
_addr_deep_chain_L2
                LDA     #0
                ASL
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
                LDY     #12
                LDA     [_fcc_fpr0],Y
                PHA
                INY
                INY
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                CMP     #3
                BNE     _addr_deep_chain_L4
                LDA     _fcc_img1
                CLC
                ADC     #10
                STA     _fcc_img1
_addr_deep_chain_L4
                LDA     #1
                ASL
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
                LDY     #12
                LDA     [_fcc_fpr0],Y
                PHA
                INY
                INY
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                CMP     #8
                BNE     _addr_deep_chain_L5
                LDA     _fcc_img1
                CLC
                ADC     #10
                STA     _fcc_img1
_addr_deep_chain_L5
                LDA     #1
                STA     _fcc_img0
                ASL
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
                CLC
                ADC     #4
                STA     _fcc_fpr0
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #player+20
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BNE     _addr_deep_chain_L6
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BNE     _addr_deep_chain_L6
                LDA     _fcc_img1
                CLC
                ADC     #10
                STA     _fcc_img1
_addr_deep_chain_L6
                LDA     _fcc_img0
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     #player
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                LDA     _fcc_fpr0
                CLC
                ADC     #4
                CLC
                ADC     #4
                INC
                INC
                STA     _fcc_fpr0
                LDA     _fcc_img0
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     #player
                STA     _fcc_fpr1
                PHB
                PHB
                PLA
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #player+10
                STA     _fcc_fpr0
                PLA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #player
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BNE     _addr_deep_chain_L7
                LDA     _fcc_img1
                CLC
                ADC     #6
                STA     _fcc_img1
_addr_deep_chain_L7
                LDA     #1
                ASL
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
                LDY     #12
                LDA     [_fcc_fpr0],Y
                PHA
                INY
                INY
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     #40
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                LDA     #1
                ASL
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
                CLC
                ADC     #4
                CLC
                ADC     #4
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                TAX
                CMP     #40
                BNE     _addr_deep_chain_L8
                LDA     _fcc_img1
                TAX
                CLC
                ADC     #6
                STA     _fcc_img1
_addr_deep_chain_L8
                LDA     _fcc_img1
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
