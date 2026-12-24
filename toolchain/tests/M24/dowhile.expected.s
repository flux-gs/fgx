                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from dowhile.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
                PHA
                PHA
main_stkok
                STZ     _fcc_img0
                LDA     #0
                STA     _fcc_img1
_dowhile_L0
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                INC     _fcc_img0
                LDA     _fcc_img1
                CLC
                ADC     _fcc_img0
                STA     _fcc_img1
_dowhile_L1
                LDA     _fcc_img0
                TAX
                SEC
                SBC     #5
                BVC     _dowhile_L3
                EOR     #$8000
_dowhile_L3
                BPL     _dowhile_L2
                BRA     _dowhile_L0
_dowhile_L2
                LDA     _fcc_img1
                PLX
                PLX
                RTL
main_FRAMESIZE   EQU     4
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
