                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from ss_scalar.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT f
f            ENT
                PHA
f_stkok
                LDA     #42
                STA     1,S   ; fccstk d=0 b=1
                PLX
                RTL
f_FRAMESIZE   EQU     2
f_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
main_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                FGX2_FARCALL f
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 4
