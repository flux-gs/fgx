                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from garr_compound.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
                PHA
                DO      main_STKGUARD
                BCC     main_stkovf
                CMP     _fcc_stkfloor
                BCS     main_stkok
main_stkovf       JMP     _fcc_stkoflow
                FIN
main_stkok
                LDA     #1
                STA     _fcc_img0
                LDA     #40
                STA     gv+0
                LDA     #gv
                PHA
                LDA     #0
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                STA     _fcc_ptr
                PHB
                PHB
                PLA
                STA     _fcc_ptr+2
                LDA     [_fcc_ptr]
                INC
                INC
                TAY
                LDA     1,S
                TAX
                TYA
                STA:    $0000,X
                PLA
                LDA     #gv
                PHA
                LDA     _fcc_img0
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #15
                TAY
                LDA     1,S
                TAX
                TYA
                STA:    $0000,X
                PLA
                LDA     #gv
                PHA
                LDA     _fcc_img0
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                STA     _fcc_ptr
                PHB
                PHB
                PLA
                STA     _fcc_ptr+2
                LDA     [_fcc_ptr]
                AND     #6
                TAY
                LDA     1,S
                TAX
                TYA
                STA:    $0000,X
                PLA
                LDA     #240
                SEP     #$20
                MX      %10
                STA     gbm+0
                REP     #$20
                MX      %00
                LDA     #gbm
                PHA
                LDA     #0
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                STA     _fcc_ptr
                PHB
                PHB
                PLA
                STA     _fcc_ptr+2
                LDA     [_fcc_ptr]
                AND     #$00FF
                ORA     #15
                TAY
                LDA     1,S
                TAX
                TYA
                SEP     #$20
                MX      %10
                STA:    $0000,X
                REP     #$20
                MX      %00
                PLA
                LDA     #200
                SEP     #$20
                MX      %10
                STA     gbm+2
                REP     #$20
                MX      %00
                LDA     #gbm
                PHA
                LDA     #2
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                STA     _fcc_ptr
                PHB
                PHB
                PLA
                STA     _fcc_ptr+2
                LDA     [_fcc_ptr]
                AND     #$00FF
                SEC
                SBC     #100
                TAY
                LDA     1,S
                TAX
                TYA
                SEP     #$20
                MX      %10
                STA:    $0000,X
                REP     #$20
                MX      %00
                PLA
                LDA     _fcc_img0
                ASL
                TAX
                LDA:    gv,X
                CMP     #6
                BEQ     _garr_compound_L0
                LDA     #1
                PLX
                RTL
_garr_compound_L0
                LDX     #0
                LDA:    gbm,X
                AND     #$00FF
                CMP     #255
                BEQ     _garr_compound_L1
                LDA     #2
                PLX
                RTL
_garr_compound_L1
                LDX     #2
                LDA:    gbm,X
                AND     #$00FF
                CMP     #100
                BEQ     _garr_compound_L2
                LDA     #3
                PLX
                RTL
_garr_compound_L2
                LDA     #0
                ASL
                TAX
                LDA:    gv,X
                PLX
                RTL
main_FRAMESIZE   EQU     2
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
