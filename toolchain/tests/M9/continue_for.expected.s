                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from continue_for.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
                PHA
                PHA
main_stkok
                STZ     _fcc_img1
                LDA     #0
                STA     _fcc_img0
_continue_for_L0
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img0
                SEC
                SBC     #10
                BVC     _continue_for_L3
                EOR     #$8000
_continue_for_L3
                BPL     _continue_for_L2
                LDA     _fcc_img0
                STA     _fcc_tmp_b
                LDA     #5
                SEC
                SBC     _fcc_tmp_b
                BVC     _continue_for_L5
                EOR     #$8000
_continue_for_L5
                BPL     _continue_for_L4
                BRA     _continue_for_L1
_continue_for_L4
                LDA     _fcc_img1
                CLC
                ADC     #7
                STA     _fcc_img1
_continue_for_L1
                LDA     _fcc_img0
                TAX
                CLC
                ADC     #1
                STA     _fcc_img0
                BRA     _continue_for_L0
_continue_for_L2
                LDA     _fcc_img1
                PLX
                PLX
                RTL
main_FRAMESIZE   EQU     4
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
