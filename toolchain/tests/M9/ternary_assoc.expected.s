                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from ternary_assoc.c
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
                LDA     #2
                STA     _fcc_img0
                CMP     #1
                BNE     _ternary_assoc_L0
                LDA     #10
                BRA     _ternary_assoc_L1
_ternary_assoc_L0
                LDA     _fcc_img0
                CMP     #2
                BNE     _ternary_assoc_L2
                LDA     #42
                BRA     _ternary_assoc_L3
_ternary_assoc_L2
                LDA     #99
_ternary_assoc_L3
_ternary_assoc_L1
                PLX
                RTL
main_FRAMESIZE   EQU     2
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
