                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from void_cast_call.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT bump
bump            ENT
bump_stkok
                LDA     g
                INC
                STA     g
                RTL
bump_FRAMESIZE   EQU     0
bump_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
main_stkok
                LDA     #40
                STA     g
                FGX2_FARCALL bump
                FGX2_FARCALL bump
                LDA     g
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 5
