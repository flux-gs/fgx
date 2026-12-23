                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from break_while.c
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
                STZ     _fcc_img1
                LDA     #0
                STA     _fcc_img0
_break_while_L0
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img0
                SEC
                SBC     #100
                BVC     _break_while_L2
                EOR     #$8000
_break_while_L2
                BPL     _break_while_L1
                LDA     _fcc_img0
                CMP     #6
                BNE     _break_while_L3
                BRA     _break_while_L1
_break_while_L3
                LDA     _fcc_img1
                CLC
                ADC     #7
                STA     _fcc_img1
                LDA     _fcc_img0
                TAX
                CLC
                ADC     #1
                STA     _fcc_img0
                BRA     _break_while_L0
_break_while_L1
                LDA     _fcc_img1
                PLX
                PLX
                RTL
main_FRAMESIZE   EQU     4
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
