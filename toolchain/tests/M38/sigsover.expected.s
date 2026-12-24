                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from sigsover.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
main_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #0
                PHA
                LDA     #5
                PHA
                FGX2_FARCALL opt
                PLY
                PLY
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_EXPORT opt
opt            ENT
                PEI     _fcc_fb
                TSC
opt_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     6+opt_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                CLC
                ADC     #37
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
opt_FRAMESIZE   EQU     0
opt_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 4
