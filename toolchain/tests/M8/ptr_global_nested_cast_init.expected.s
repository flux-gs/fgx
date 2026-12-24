                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from ptr_global_nested_cast_init.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
main_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     bloktop+2
                STA     _fcc_fpr0+2
                LDA     bloktop
                STA     _fcc_fpr0
                LDA     #42
                STA     [_fcc_fpr0]
                LDA     #endarr
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     [_fcc_fpr0]
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
