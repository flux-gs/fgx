                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from while_loop.c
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
_while_loop_L0
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img0
                SEC
                SBC     #42
                BVC     _while_loop_L2
                EOR     #$8000
_while_loop_L2
                BPL     _while_loop_L1
                LDA     _fcc_img0
                TAX
                CLC
                ADC     #1
                STA     _fcc_img0
                BRA     _while_loop_L0
_while_loop_L1
                LDA     _fcc_img0
                PLX
                RTL
main_FRAMESIZE   EQU     2
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
