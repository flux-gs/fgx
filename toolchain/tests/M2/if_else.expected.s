                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from if_else.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
                PHA
                DO      main_STKGUARD
                BCC     main_stkovf
                CMP     _fcc_stkfloor
                BCS     main_stkok
main_stkovf       JMP     _fcc_stkoflow
                FIN
main_stkok
                LDA     #0
                BEQ     _if_else_L0
                LDA     #0
                STA     _fcc_img0
                BRA     _if_else_L1
_if_else_L0
                LDA     #42
                STA     _fcc_img0
_if_else_L1
                LDA     _fcc_img0
                PLX
                RTL
main_FRAMESIZE   EQU     2
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
