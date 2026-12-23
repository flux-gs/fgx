                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from for_basic.c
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
_for_basic_L0
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img0
                SEC
                SBC     #6
                BVC     _for_basic_L3
                EOR     #$8000
_for_basic_L3
                BPL     _for_basic_L2
                LDA     _fcc_img1
                CLC
                ADC     #7
                STA     _fcc_img1
_for_basic_L1
                LDA     _fcc_img0
                TAX
                CLC
                ADC     #1
                STA     _fcc_img0
                BRA     _for_basic_L0
_for_basic_L2
                LDA     _fcc_img1
                PLX
                PLX
                RTL
main_FRAMESIZE   EQU     4
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
