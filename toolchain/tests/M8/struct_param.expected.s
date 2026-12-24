                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from struct_param.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT setp
setp            ENT
                PEI     _fcc_fb
                TSC
setp_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     8+setp_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_fpr0+2
                LDA     6+setp_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_fpr0
                LDA     10+setp_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                STA     [_fcc_fpr0]
                LDA     12+setp_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                LDY     #2
                STA     [_fcc_fpr0],Y
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
setp_FRAMESIZE   EQU     0
setp_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #main_FRAMESIZE
main_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                PEA     12
                LDA     #30
                PHA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL setp
                PLY
                PLY
                PLY
                PLY
                LDA     1,S   ; fccstk d=0 b=1
                PHA
                LDA     5,S   ; fccstk d=2 b=3
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     4
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 4
