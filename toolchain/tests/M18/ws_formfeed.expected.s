                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from ws_formfeed.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT a
a            ENT
                PEI     _fcc_fb
                TSC
a_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #40
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
a_FRAMESIZE   EQU     0
a_STKGUARD    EQU     0
                FGX2_EXPORT b
b            ENT
                PEI     _fcc_fb
                TSC
b_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #2
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
b_FRAMESIZE   EQU     0
b_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
main_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                FGX2_FARCALL a
                PHA
                FGX2_FARCALL b
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 6
