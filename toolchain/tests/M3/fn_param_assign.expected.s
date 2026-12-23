                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from fn_param_assign.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT f
f            ENT
                DO      f_STKGUARD
                BCC     f_stkovf
                CMP     _fcc_stkfloor
                BCS     f_stkok
f_stkovf       JMP     _fcc_stkoflow
                FIN
f_stkok
                DO      4+f_FRAMESIZE/256
                TSC
                CLC
                ADC     #4+f_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     4+f_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                FIN
                ASL
                DO      4+f_FRAMESIZE/256
                PHA
                TSC
                CLC
                ADC     #6+f_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                PLA
                STA     [_fcc_fp]
                ELSE
                STA     4+f_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                FIN
                DO      4+f_FRAMESIZE/256
                TSC
                CLC
                ADC     #4+f_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     4+f_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                FIN
                RTL
f_FRAMESIZE   EQU     0
f_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                DO      main_STKGUARD
                BCC     main_stkovf
                CMP     _fcc_stkfloor
                BCS     main_stkok
main_stkovf       JMP     _fcc_stkoflow
                FIN
main_stkok
                LDA     #21
                PHA
                FGX2_FARCALL f
                PLY
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 4
