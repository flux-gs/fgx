                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from dowhile_cont.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
                PHA
                PHA
                DO      main_STKGUARD
                BCC     main_stkovf
                CMP     _fcc_stkfloor
                BCS     main_stkok
main_stkovf       JMP     _fcc_stkoflow
                FIN
main_stkok
                STZ     _fcc_img0
                LDA     #0
                STA     _fcc_img1
_dowhile_cont_L0
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img0
                INC
                STA     _fcc_img0
                CMP     #3
                BNE     _dowhile_cont_L3
                BRA     _dowhile_cont_L1
_dowhile_cont_L3
                LDA     _fcc_img1
                CLC
                ADC     _fcc_img0
                STA     _fcc_img1
_dowhile_cont_L1
                LDA     _fcc_img0
                TAX
                SEC
                SBC     #5
                BVC     _dowhile_cont_L4
                EOR     #$8000
_dowhile_cont_L4
                BPL     _dowhile_cont_L2
                BRA     _dowhile_cont_L0
_dowhile_cont_L2
                LDA     _fcc_img1
                PLX
                PLX
                RTL
main_FRAMESIZE   EQU     4
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
