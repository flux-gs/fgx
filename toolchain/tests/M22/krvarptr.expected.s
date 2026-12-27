                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from krvarptr.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
main_stkok
                LDA     #7
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_krvarptr_S0
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL msgish
                PLY
                PLY
                PLY
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_EXPORT msgish
msgish            ENT
msgish_stkok
                LDA     6+msgish_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_ptr+2
                LDA     4+msgish_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                PHA
                LDA     #0
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                RTL
msgish_FRAMESIZE   EQU     0
msgish_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 4
