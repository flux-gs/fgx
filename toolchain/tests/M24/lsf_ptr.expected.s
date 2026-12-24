                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from lsf_ptr.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT setit
setit            ENT
                PEI     _fcc_fb
                TSC
setit_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     8+setit_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_fpr0+2
                LDA     6+setit_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_fpr0
                STZ     _fcc_long_hi
                LDA     #$0032
                LDY     #2
                STA     [_fcc_fpr0],Y
                TAX
                LDA     _fcc_long_hi
                LDY     #4
                STA     [_fcc_fpr0],Y
                TXA
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
setit_FRAMESIZE   EQU     0
setit_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #main_FRAMESIZE
main_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #0
                STA     1,S   ; fccstk d=0 b=1
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL setit
                PLY
                PLY
                LDA     5,S   ; fccstk d=0 b=5
                STA     _fcc_long_hi
                LDA     3,S   ; fccstk d=0 b=3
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
                FGX2_RELOC_COUNT 4
