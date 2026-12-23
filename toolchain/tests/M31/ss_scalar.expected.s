                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from ss_scalar.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT f
f            ENT
                PHA
                DO      f_STKGUARD
                BCC     f_stkovf
                CMP     _fcc_stkfloor
                BCS     f_stkok
f_stkovf       JMP     _fcc_stkoflow
                FIN
f_stkok
                LDA     #42
                STA     1,S   ; fccstk d=0 b=1
                PLX
                RTL
f_FRAMESIZE   EQU     2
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
                FGX2_FARCALL f
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 4
