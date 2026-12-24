                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from ptr_global_cast_init.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
main_stkok
                LDA     #42
                STA     table+0
                LDA     bp+2
                STA     _fcc_fpr0+2
                LDA     bp
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
