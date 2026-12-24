                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from fnptr_null.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT add40
add40            ENT
add40_stkok
                LDA     4+add40_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                CLC
                ADC     #40
                RTL
add40_FRAMESIZE   EQU     0
add40_STKGUARD    EQU     0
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
                LDA     tbl+4
                PHA
                LDA     tbl+6
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BNE     _fnptr_null_L1
                LDA     tbl+8
                PHA
                LDA     tbl+10
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BNE     _fnptr_null_L1
                LDA     tbl+20
                PHA
                LDA     tbl+22
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BEQ     _fnptr_null_L0
_fnptr_null_L1
                LDA     #1
                TAY
                TYA
                RTL
_fnptr_null_L0
                LDA     tbl+16
                PHA
                LDA     tbl+18
                STA     _fcc_fpr0+2
                PLA
                PEI     _fcc_fpr0+2
                PHA
                PEA     2
                LDA     3,S
                STA     _fcc_fpr0
                LDA     5,S
                STA     _fcc_fpr0+2
                PHK
                PEA     _fnptr_null_L2-1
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
_fnptr_null_L2
                TAY
                TSC
                CLC
                ADC     #6
                TCS
                TYA
                TAY
                TYA
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     1
                FGX2_RELOC_COUNT 3
