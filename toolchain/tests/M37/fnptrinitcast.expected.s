                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from fnptrinitcast.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT fi_seven
fi_seven            ENT
                PEI     _fcc_fb
                TSC
fi_seven_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #7
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
fi_seven_FRAMESIZE   EQU     0
fi_seven_STKGUARD    EQU     0
                FGX2_EXPORT fi_nine
fi_nine            ENT
                PEI     _fcc_fb
                TSC
fi_nine_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     6+fi_nine_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                CLC
                ADC     #9
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
fi_nine_FRAMESIZE   EQU     0
fi_nine_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                TSC
                SEC
                SBC     #main_FRAMESIZE
                BCC     main_stkovf
                CMP     _fcc_stkfloor
                BCS     main_stkok
main_stkovf       JMP     _fcc_stkoflow
main_stkok        TCS
                LDA     #0
                STA     1,S   ; fccstk d=0 b=1
                LDA     #fi_tab
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDY     #4
                LDA     [_fcc_fpr0],Y
                PHA
                INY
                INY
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                PEI     _fcc_fpr0+2
                PHA
                LDA     1,S
                STA     _fcc_fpr0
                LDA     3,S
                STA     _fcc_fpr0+2
                PHK
                PEA     _fnptrinitcast_L1-1
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                PHA
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                DEC
                PHA
                RTL
_fnptrinitcast_L1
                TAY
                TSC
                CLC
                ADC     #4
                TCS
                TYA
                CMP     #7
                BNE     _fnptrinitcast_L0
                LDA     #fi_tab
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDY     #8
                LDA     [_fcc_fpr0],Y
                PHA
                INY
                INY
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                PEI     _fcc_fpr0+2
                PHA
                PEA     5
                LDA     3,S
                STA     _fcc_fpr0
                LDA     5,S
                STA     _fcc_fpr0+2
                PHK
                PEA     _fnptrinitcast_L2-1
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                PHA
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                DEC
                PHA
                RTL
_fnptrinitcast_L2
                TAY
                TSC
                CLC
                ADC     #6
                TCS
                TYA
                CMP     #14
                BNE     _fnptrinitcast_L0
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #14
                STA     1,S   ; fccstk d=0 b=1
_fnptrinitcast_L0
                LDA     #fi_tab+14
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDY     #4
                LDA     [_fcc_fpr0],Y
                PHA
                INY
                INY
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BNE     _fnptrinitcast_L3
                LDA     #fi_tab+14
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDY     #8
                LDA     [_fcc_fpr0],Y
                PHA
                INY
                INY
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                PEI     _fcc_fpr0+2
                PHA
                LDA     1,S
                STA     _fcc_fpr0
                LDA     3,S
                STA     _fcc_fpr0+2
                PHK
                PEA     _fnptrinitcast_L4-1
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                PHA
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                DEC
                PHA
                RTL
_fnptrinitcast_L4
                TAY
                TSC
                CLC
                ADC     #4
                TCS
                TYA
                CMP     #7
                BNE     _fnptrinitcast_L3
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #14
                STA     1,S   ; fccstk d=0 b=1
_fnptrinitcast_L3
                LDA     #fi_tab
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDY     #12
                LDA     [_fcc_fpr0],Y
                CMP     #10
                BNE     _fnptrinitcast_L5
                LDA     #fi_tab+14
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDY     #12
                LDA     [_fcc_fpr0],Y
                CMP     #11
                BNE     _fnptrinitcast_L5
                LDA     #fi_tab+28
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
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BNE     _fnptrinitcast_L5
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #14
                STA     1,S   ; fccstk d=0 b=1
_fnptrinitcast_L5
                LDA     1,S   ; fccstk d=0 b=1
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                TYA
                RTL
main_FRAMESIZE   EQU     2
main_STKGUARD    EQU     1
                FGX2_RELOC_COUNT 4
