                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from fn_const.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT f
f            ENT
f_stkok
                LDA     #42
                RTL
f_FRAMESIZE   EQU     0
f_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
main_stkok
                FGX2_FARCALL f
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 4
