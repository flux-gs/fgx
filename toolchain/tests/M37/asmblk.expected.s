                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from asmblk.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
main_stkok
;__ASM
                LDX #3
@lp
                INC gv
                DEX
                BNE @lp
;__ASM_END
                LDA     gv
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
