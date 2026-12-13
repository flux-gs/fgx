                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from dbshapes.c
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
                LDA     there
                STA     _fcc_img1
                LDA     #0
                ASL
                ASL
                TAX
                SEP     #$20
                MX      %10
                LDA:    tab+2,X
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA:    tab,X
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                CMP     #1
                BNE     _dbshapes_L0
                LDA     #1
                ASL
                ASL
                TAX
                SEP     #$20
                MX      %10
                LDA:    tab+2,X
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA:    tab,X
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BNE     _dbshapes_L0
                LDA     #2
                ASL
                ASL
                TAX
                SEP     #$20
                MX      %10
                LDA:    tab+2,X
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA:    tab,X
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                CMP     #2
                BNE     _dbshapes_L0
                LDA     #3
                ASL
                ASL
                TAX
                SEP     #$20
                MX      %10
                LDA:    tab+2,X
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA:    tab,X
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BNE     _dbshapes_L0
                LDA     #16
                CMP     #16
                BNE     _dbshapes_L0
                LDA     _fcc_img1
                CLC
                ADC     #10
                STA     _fcc_img1
_dbshapes_L0
                LDA     #0
                ASL
                ASL
                TAX
                SEP     #$20
                MX      %10
                LDA:    part+2,X
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA:    part,X
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                TAX
                CMP     #2
                BNE     _dbshapes_L1
                LDA     #1
                ASL
                ASL
                TAX
                SEP     #$20
                MX      %10
                LDA:    part+2,X
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA:    part,X
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BNE     _dbshapes_L1
                LDA     #2
                ASL
                ASL
                TAX
                SEP     #$20
                MX      %10
                LDA:    part+2,X
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA:    part,X
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BNE     _dbshapes_L1
                LDA     #3
                ASL
                ASL
                TAX
                SEP     #$20
                MX      %10
                LDA:    part+2,X
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA:    part,X
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BNE     _dbshapes_L1
                LDA     after
                TAX
                CMP     #9
                BNE     _dbshapes_L1
                LDA     _fcc_img1
                TAX
                CLC
                ADC     #10
                STA     _fcc_img1
_dbshapes_L1
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #room
                STA     _fcc_fpr0
                PLA
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                STA     g+2
                TAY
                LDA     _fcc_ptr+2
                STA     g+4
                TYA
                LDA     #0
                STA     _fcc_img0
_dbshapes_L2
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img0
                SEC
                SBC     #3
                BVC     _dbshapes_L5
                EOR     #$8000
_dbshapes_L5
                BPL     _dbshapes_L4
                LDA     g+4
                STA     _fcc_fpr0+2
                LDA     g+2
                STA     _fcc_fpr0
                LDA     _fcc_img0
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_img0
                CLC
                ADC     #5
                STA     [_fcc_fpr0]
                LDA     _fcc_img0
                ASL
                ASL
                CLC
                ADC     #g+6
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_img0
                TAX
                CMP     #1
                BNE     _dbshapes_L6
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr1+2
                REP     #$20
                MX      %00
                LDA     #_dbshapes_S0
                STA     _fcc_fpr1
                BRA     _dbshapes_L7
_dbshapes_L6
                LDA     #0
                STA     _fcc_fpr1
                STZ     _fcc_fpr1+2
_dbshapes_L7
                LDA     _fcc_fpr1
                STA     [_fcc_fpr0]
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr1+2
                LDY     #2
                STA     [_fcc_fpr0],Y
                REP     #$20
                MX      %00
                LDA     _fcc_fpr1
                STA     _fcc_fpr0
                LDA     _fcc_fpr1+2
                STA     _fcc_fpr0+2
_dbshapes_L3
                INC     _fcc_img0
                BRA     _dbshapes_L2
_dbshapes_L4
                LDA     #0
                ASL
                CLC
                ADC     #room
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     [_fcc_fpr0]
                CMP     #5
                BNE     _dbshapes_L8
                LDA     #2
                ASL
                CLC
                ADC     #room
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     [_fcc_fpr0]
                CMP     #7
                BNE     _dbshapes_L8
                LDA     _fcc_img1
                CLC
                ADC     #10
                STA     _fcc_img1
_dbshapes_L8
                LDA     g+8
                STA     _fcc_fpr0+2
                LDA     g+6
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BNE     _dbshapes_L9
                LDA     g+12
                STA     _fcc_fpr0+2
                LDA     g+10
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                CMP     #120
                BNE     _dbshapes_L9
                LDA     g+16
                STA     _fcc_fpr0+2
                LDA     g+14
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BNE     _dbshapes_L9
                LDA     _fcc_img1
                CLC
                ADC     #6
                STA     _fcc_img1
_dbshapes_L9
                LDA     #1
                INC
                INC
                INC
                INC
                INC
                INC
                INC
                INC
                TAX
                CMP     #9
                BNE     _dbshapes_L10
                LDA     _fcc_img1
                TAX
                CLC
                ADC     #5
                STA     _fcc_img1
_dbshapes_L10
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
