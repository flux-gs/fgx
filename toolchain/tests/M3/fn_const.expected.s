                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from fn_const.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT f
f            ENT
                PEI     _fcc_fb
                TSC
f_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #42
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
f_FRAMESIZE   EQU     0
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
