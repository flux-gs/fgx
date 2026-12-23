                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from const_stmt.c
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
                LDA     #42
                STA     _fcc_img0
                LDA     _fcc_img0
                EOR     #$FFFF
                LDA     _fcc_img0
                BEQ     _const_stmt_L0
                LDA     #0
                BRA     _const_stmt_L1
_const_stmt_L0
                LDA     #1
_const_stmt_L1
                LDA     _fcc_img0
                PLX
                RTL
main_FRAMESIZE   EQU     2
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
