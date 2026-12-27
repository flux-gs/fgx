                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from ternary_basic.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
                PHA
                PHA
main_stkok
                LDA     #42
                STA     _fcc_img0
                LDA     #100
                STA     _fcc_img1
                LDA     _fcc_img0
                SEC
                SBC     _fcc_img1
                BVC     _ternary_basic_L2
                EOR     #$8000
_ternary_basic_L2
                BPL     _ternary_basic_L0
                LDA     _fcc_img0
                BRA     _ternary_basic_L1
_ternary_basic_L0
                LDA     _fcc_img1
_ternary_basic_L1
                PLX
                PLX
                RTL
main_FRAMESIZE   EQU     4
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
