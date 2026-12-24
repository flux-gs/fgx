                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from cast_typedef_stride.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
                TSC
                SEC
                SBC     #main_FRAMESIZE
main_stkok        TCS
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #arena+8
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0+2
                STA     _fcc_img1
                LDA     _fcc_fpr0
                STA     _fcc_img0
                LDA     _fcc_img1
                STA     _fcc_fpr0+2
                LDA     _fcc_img0
                SEC
                SBC     #4
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img3
                LDA     _fcc_fpr0
                STA     _fcc_img2
                LDA     #42
                STA     [_fcc_img2]
                LDA     #arena+4
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     [_fcc_fpr0]
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                TYA
                RTL
main_FRAMESIZE   EQU     8
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
