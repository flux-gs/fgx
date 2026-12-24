                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from pp_funcmacro.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
                PHA
                PHA
main_stkok
                LDA     #20
                CLC
                ADC     #21
                STA     _fcc_img0
                SEC
                SBC     #40
                BVC     _pp_funcmacro_L2
                EOR     #$8000
_pp_funcmacro_L2
                BPL     _pp_funcmacro_L0
                LDA     #40
                BRA     _pp_funcmacro_L1
_pp_funcmacro_L0
                LDA     _fcc_img0
_pp_funcmacro_L1
                STA     3,S   ; fccstk d=0 b=3
                INC
                PLX
                PLX
                RTL
main_FRAMESIZE   EQU     4
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
