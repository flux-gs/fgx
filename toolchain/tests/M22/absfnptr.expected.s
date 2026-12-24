                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from absfnptr.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT dbl
dbl            ENT
dbl_stkok
                LDA     4+dbl_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                CLC
                ADC     4+dbl_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                RTL
dbl_FRAMESIZE   EQU     0
dbl_STKGUARD    EQU     0
                FGX2_EXPORT apply
apply            ENT
                TSC
                SEC
                SBC     #apply_FRAMESIZE
                BCC     apply_stkovf
                CMP     _fcc_stkfloor
                BCS     apply_stkok
apply_stkovf       JMP     _fcc_stkoflow
apply_stkok        TCS
                LDA     8+apply_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                PHA
                LDA     8+apply_FRAMESIZE,S   ; fccstk d=2 b=6 fs
                STA     _fcc_fpr0+2
                LDA     6+apply_FRAMESIZE,S   ; fccstk d=2 b=4 fs
                STA     _fcc_fpr0
                PHK
                PEA     _absfnptr_L0-1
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
_absfnptr_L0
                PLY
                TAY
                TYA
                RTL
apply_FRAMESIZE   EQU     0
apply_STKGUARD    EQU     1
                FGX2_EXPORT main
main            ENT
main_stkok
                LDA     #21
                PHA
                LDA     _absfnptr_FA1+2
                STA     _fcc_fpr0+2
                LDA     _absfnptr_FA1
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL apply
                PLY
                PLY
                PLY
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 5
