                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from sigsover.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
                DO      main_STKGUARD
                BCC     main_stkovf
                CMP     _fcc_stkfloor
                BCS     main_stkok
main_stkovf       JMP     _fcc_stkoflow
                FIN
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
                DO      opt_STKGUARD
                BCC     opt_stkovf
                CMP     _fcc_stkfloor
                BCS     opt_stkok
opt_stkovf       JMP     _fcc_stkoflow
                FIN
opt_stkok
                DO      4+opt_FRAMESIZE/256
                TSC
                CLC
                ADC     #4+opt_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     4+opt_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                FIN
                TAX
                CLC
                ADC     #37
                RTL
opt_FRAMESIZE   EQU     0
opt_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 4
