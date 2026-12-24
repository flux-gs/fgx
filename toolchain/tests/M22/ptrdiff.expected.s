                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from ptrdiff.c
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
                LDA     #g4
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0+2
                STA     _fcc_img1
                LDA     _fcc_fpr0
                STA     _fcc_img0
                LDA     #g4+12
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0+2
                STA     _fcc_img3
                LDA     _fcc_fpr0
                STA     _fcc_img2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #g6
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0+2
                STA     _fcc_img5
                LDA     _fcc_fpr0
                STA     _fcc_img4
                LDA     #g6+18
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0+2
                STA     _fcc_img7
                LDA     _fcc_fpr0
                STA     _fcc_img6
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #gi
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0+2
                STA     _fcc_img9
                LDA     _fcc_fpr0
                STA     _fcc_img8
                LDA     #gi+10
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0+2
                STA     _fcc_img11
                LDA     _fcc_fpr0
                STA     _fcc_img10
                LDA     _fcc_img3
                STA     _fcc_fpr0+2
                LDA     _fcc_img2
                STA     _fcc_fpr0
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_img0
                LSR
                LSR
                CMP     #3
                BEQ     _ptrdiff_L0
                LDA     #1
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                TYA
                RTL
_ptrdiff_L0
                LDA     _fcc_img7
                STA     _fcc_fpr0+2
                LDA     _fcc_img6
                STA     _fcc_fpr0
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_img4
                LDX     #6
                STX     _fcc_tmp_b
                JSR     _fcc_divs16
                CMP     #3
                BEQ     _ptrdiff_L1
                LDA     #2
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                TYA
                RTL
_ptrdiff_L1
                LDA     _fcc_img11
                STA     _fcc_fpr0+2
                LDA     _fcc_img10
                STA     _fcc_fpr0
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_img8
                LSR
                CMP     #5
                BEQ     _ptrdiff_L2
                LDA     #3
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                TYA
                RTL
_ptrdiff_L2
                LDA     #42
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                TYA
                RTL
main_FRAMESIZE   EQU     24
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
