                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from static_fnptr.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT seven
seven            ENT
seven_stkok
                LDA     #7
                RTL
seven_FRAMESIZE   EQU     0
seven_STKGUARD    EQU     0
                FGX2_EXPORT thirty
thirty            ENT
thirty_stkok
                LDA     #30
                RTL
thirty_FRAMESIZE   EQU     0
thirty_STKGUARD    EQU     0
                FGX2_EXPORT five
five            ENT
five_stkok
                LDA     #5
                RTL
five_FRAMESIZE   EQU     0
five_STKGUARD    EQU     0
                FGX2_EXPORT keep
keep            ENT
                TSC
                SEC
                SBC     #keep_FRAMESIZE
                BCC     keep_stkovf
                CMP     _fcc_stkfloor
                BCS     keep_stkok
keep_stkovf       JMP     _fcc_stkoflow
keep_stkok        TCS
                LDA     4+keep_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                BEQ     _static_fnptr_L0
                LDA     _static_fnptr_FA1
                STA     keep_sl_a
                LDA     _static_fnptr_FA1+2
                STA     keep_sl_a+2
                LDA     _static_fnptr_FA2
                STA     keep_sl_b
                LDA     _static_fnptr_FA2+2
                STA     keep_sl_b+2
                LDA     #0
                TAY
                TYA
                RTL
_static_fnptr_L0
                LDA     keep_sl_a+2
                STA     _fcc_fpr0+2
                LDA     keep_sl_a
                PEI     _fcc_fpr0+2
                PHA
                LDA     1,S
                STA     _fcc_fpr0
                LDA     3,S
                STA     _fcc_fpr0+2
                PHK
                PEA     _static_fnptr_L3-1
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
_static_fnptr_L3
                TAY
                TSC
                CLC
                ADC     #4
                TCS
                TYA
                PHA
                LDA     keep_sl_b+2
                STA     _fcc_fpr0+2
                LDA     keep_sl_b
                PEI     _fcc_fpr0+2
                PHA
                LDA     1,S
                STA     _fcc_fpr0
                LDA     3,S
                STA     _fcc_fpr0+2
                PHK
                PEA     _static_fnptr_L4-1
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
_static_fnptr_L4
                TAY
                TSC
                CLC
                ADC     #4
                TCS
                TYA
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                PHA
                LDA     keep_sl_c+2
                STA     _fcc_fpr0+2
                LDA     keep_sl_c
                PEI     _fcc_fpr0+2
                PHA
                LDA     1,S
                STA     _fcc_fpr0
                LDA     3,S
                STA     _fcc_fpr0+2
                PHK
                PEA     _static_fnptr_L5-1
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
_static_fnptr_L5
                TAY
                TSC
                CLC
                ADC     #4
                TCS
                TYA
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                TAY
                TYA
                RTL
keep_FRAMESIZE   EQU     0
keep_STKGUARD    EQU     1
                FGX2_EXPORT main
main            ENT
main_stkok
                LDA     #1
                PHA
                FGX2_FARCALL keep
                PLY
                LDA     #0
                PHA
                FGX2_FARCALL keep
                PLY
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 8
