                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from return_comma.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT bump
bump            ENT
bump_stkok
                LDA     6+bump_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_fpr0+2
                LDA     4+bump_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                STA     _fcc_tmp_b
                INC
                STA     [_fcc_fpr0]
                LDA     #40
                RTL
bump_FRAMESIZE   EQU     0
bump_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
main_stkok
                LDA     #1
                STA     n
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #n
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL bump
                PLY
                PLY
                CLC
                ADC     n
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 4
