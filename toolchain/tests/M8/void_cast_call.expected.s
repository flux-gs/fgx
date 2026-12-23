                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from void_cast_call.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT bump
bump            ENT
                DO      bump_STKGUARD
                BCC     bump_stkovf
                CMP     _fcc_stkfloor
                BCS     bump_stkok
bump_stkovf       JMP     _fcc_stkoflow
                FIN
bump_stkok
                LDA     g
                TAX
                INC
                STA     g
                RTL
bump_FRAMESIZE   EQU     0
bump_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                DO      main_STKGUARD
                BCC     main_stkovf
                CMP     _fcc_stkfloor
                BCS     main_stkok
main_stkovf       JMP     _fcc_stkoflow
                FIN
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
