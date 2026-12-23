                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from expr_div.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
                DO      main_STKGUARD
                BCC     main_stkovf
                CMP     _fcc_stkfloor
                BCS     main_stkok
main_stkovf       JMP     _fcc_stkoflow
                FIN
main_stkok
                LDA     #84
                CMP     #$8000
                BCC     _expr_div_L0
                INC
_expr_div_L0
                CMP     #$8000
                ROR
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
