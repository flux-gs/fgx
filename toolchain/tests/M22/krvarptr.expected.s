                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from krvarptr.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
main_stkok
                STA     _fcc_fb
                INC     _fcc_fb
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
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_EXPORT msgish
msgish            ENT
                PEI     _fcc_fb
                TSC
msgish_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     8+msgish_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_ptr+2
                LDA     6+msgish_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                PHA
                LDA     #0
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
msgish_FRAMESIZE   EQU     0
msgish_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 4
