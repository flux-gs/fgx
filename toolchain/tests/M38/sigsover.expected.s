                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from sigsover.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
main_stkok
                LDA     #0
                PHA
                LDA     #5
                PHA
                FGX2_FARCALL opt
                PLY
                PLY
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_EXPORT opt
opt            ENT
opt_stkok
                LDA     4+opt_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                CLC
                ADC     #37
                RTL
opt_FRAMESIZE   EQU     0
opt_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 4
