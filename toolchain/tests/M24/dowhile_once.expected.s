                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from dowhile_once.c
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
_dowhile_once_L0
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img0
                TAX
                CLC
                ADC     #7
                STA     _fcc_img0
_dowhile_once_L1
                LDA     _fcc_img0
                CMP     #0
                BPL     _dowhile_once_L2
                BRA     _dowhile_once_L0
_dowhile_once_L2
                LDA     _fcc_img0
                PLX
                RTL
main_FRAMESIZE   EQU     2
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
