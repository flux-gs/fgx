                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from sizeofparen.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #main_FRAMESIZE
                DO      main_STKGUARD
                BCC     main_stkovf
                CMP     _fcc_stkfloor
                BCS     main_stkok
main_stkovf       JMP     _fcc_stkoflow
                FIN
main_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #0
                STA     _fcc_img0
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #recs
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0+2
                STA     5,S   ; fccstk d=0 b=5
                LDA     _fcc_fpr0
                STA     3,S   ; fccstk d=0 b=3
                LDA     #13
                CMP     #13
                BNE     _sizeofparen_L0
                LDA     _fcc_img0
                CLC
                ADC     #6
                STA     _fcc_img0
_sizeofparen_L0
                LDA     #7
                CMP     #7
                BNE     _sizeofparen_L1
                LDA     #5
                CMP     #5
                BNE     _sizeofparen_L1
                LDA     _fcc_img0
                CLC
                ADC     #6
                STA     _fcc_img0
_sizeofparen_L1
                LDA     #2
                CMP     #2
                BNE     _sizeofparen_L2
                LDA     #4
                CMP     #4
                BNE     _sizeofparen_L2
                LDA     _fcc_img0
                CLC
                ADC     #6
                STA     _fcc_img0
_sizeofparen_L2
                LDA     #10
                CMP     #10
                BNE     _sizeofparen_L3
                LDA     _fcc_img0
                CLC
                ADC     #6
                STA     _fcc_img0
_sizeofparen_L3
                LDA     #4
                CMP     #4
                BNE     _sizeofparen_L4
                LDA     #26
                CMP     #26
                BNE     _sizeofparen_L4
                LDA     _fcc_img0
                CLC
                ADC     #6
                STA     _fcc_img0
_sizeofparen_L4
                LDA     #4
                CMP     #4
                BNE     _sizeofparen_L5
                LDA     #3
                CMP     #3
                BNE     _sizeofparen_L5
                LDA     _fcc_img0
                CLC
                ADC     #6
                STA     _fcc_img0
_sizeofparen_L5
                LDA     #3
                TAX
                CMP     #3
                BNE     _sizeofparen_L6
                LDA     _fcc_img0
                TAX
                CLC
                ADC     #6
                STA     _fcc_img0
_sizeofparen_L6
                LDA     _fcc_img0
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     6
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
