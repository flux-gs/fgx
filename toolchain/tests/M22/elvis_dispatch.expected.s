                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from elvis_dispatch.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT add5
add5            ENT
add5_stkok
                LDA     4+add5_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                CLC
                ADC     #5
                RTL
add5_FRAMESIZE   EQU     0
add5_STKGUARD    EQU     0
                FGX2_EXPORT add37
add37            ENT
add37_stkok
                LDA     4+add37_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                CLC
                ADC     #37
                RTL
add37_FRAMESIZE   EQU     0
add37_STKGUARD    EQU     0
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
                LDA     tbl+12
                PHA
                LDA     tbl+14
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
                PEA     _elvis_dispatch_L0-1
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
_elvis_dispatch_L0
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
                FGX2_RELOC_COUNT 4
