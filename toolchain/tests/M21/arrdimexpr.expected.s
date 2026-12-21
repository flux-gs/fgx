                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from arrdimexpr.c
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
                LDA     #7
                SEP     #$20
                MX      %10
                STA     gbuf+10
                REP     #$20
                MX      %00
                LDA     #9
                SEP     #$20
                MX      %10
                STA     main_sl_sb+10
                REP     #$20
                MX      %00
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                STA     _fcc_fpr0
                LDA     #10
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     #5
                STA     [_fcc_fpr0]
                LDX     #10
                LDA:    gbuf,X
                AND     #$00FF
                TAX
                CMP     #7
                BEQ     _arrdimexpr_L0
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
_arrdimexpr_L0
                LDX     #10
                LDA:    main_sl_sb,X
                AND     #$00FF
                TAX
                CMP     #9
                BEQ     _arrdimexpr_L1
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
_arrdimexpr_L1
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                CLC
                ADC     #20
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                TAX
                CMP     #5
                BEQ     _arrdimexpr_L2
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
_arrdimexpr_L2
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
main_FRAMESIZE   EQU     22
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
