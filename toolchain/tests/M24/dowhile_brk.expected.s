                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from dowhile_brk.c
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
                STA     _fcc_img0
_dowhile_brk_L0
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img0
                INC
                STA     _fcc_img0
                CMP     #3
                BNE     _dowhile_brk_L3
                BRA     _dowhile_brk_L2
_dowhile_brk_L3
_dowhile_brk_L1
                LDA     _fcc_img0
                TAX
                SEC
                SBC     #10
                BVC     _dowhile_brk_L4
                EOR     #$8000
_dowhile_brk_L4
                BPL     _dowhile_brk_L2
                BRA     _dowhile_brk_L0
_dowhile_brk_L2
                LDA     _fcc_img0
                PLX
                RTL
main_FRAMESIZE   EQU     2
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
