                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from fnptr_drift.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT add_b
add_b            ENT
add_b_stkok
                LDA     4+add_b_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                CLC
                ADC     #20
                RTL
add_b_FRAMESIZE   EQU     0
add_b_STKGUARD    EQU     0
                FGX2_EXPORT add_c
add_c            ENT
add_c_stkok
                LDA     4+add_c_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                CLC
                ADC     #30
                RTL
add_c_FRAMESIZE   EQU     0
add_c_STKGUARD    EQU     0
                FGX2_EXPORT add_a
add_a            ENT
add_a_stkok
                LDA     4+add_a_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                INC
                INC
                RTL
add_a_FRAMESIZE   EQU     0
add_a_STKGUARD    EQU     0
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
                LDA     tbl
                PHA
                LDA     tbl+2
                STA     _fcc_fpr0+2
                PLA
                PEI     _fcc_fpr0+2
                PHA
                PEA     40
                LDA     3,S
                STA     _fcc_fpr0
                LDA     5,S
                STA     _fcc_fpr0+2
                PHK
                PEA     _fnptr_drift_L0-1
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
_fnptr_drift_L0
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
                FGX2_RELOC_COUNT 5
