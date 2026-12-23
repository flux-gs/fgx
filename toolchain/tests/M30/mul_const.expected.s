                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from mul_const.c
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
                ASL
                RTL
f_FRAMESIZE   EQU     0
f_STKGUARD    EQU     0
                FGX2_EXPORT h
h            ENT
                DO      h_STKGUARD
                BCC     h_stkovf
                CMP     _fcc_stkfloor
                BCS     h_stkok
h_stkovf       JMP     _fcc_stkoflow
                FIN
h_stkok
                DO      4+h_FRAMESIZE/256
                TSC
                CLC
                ADC     #4+h_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     4+h_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                FIN
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                RTL
h_FRAMESIZE   EQU     0
h_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                DO      main_STKGUARD
                BCC     main_stkovf
                CMP     _fcc_stkfloor
                BCS     main_stkok
main_stkovf       JMP     _fcc_stkoflow
                FIN
main_stkok
                LDA     #7
                PHA
                FGX2_FARCALL f
                PLY
                PHA
                LDA     #2
                PHA
                FGX2_FARCALL h
                PLY
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 6
