                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from fn_param_assign.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT f
f            ENT
f_stkok
                LDA     4+f_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                ASL
                STA     4+f_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                RTL
f_FRAMESIZE   EQU     0
f_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
main_stkok
                LDA     #21
                PHA
                FGX2_FARCALL f
                PLY
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 4
