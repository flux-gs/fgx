                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from f_decl.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
main_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                PEA     4
                PLA
                CLC
                ADC     #8
                CLC
                ADC     #12
                CLC
                ADC     #18
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
