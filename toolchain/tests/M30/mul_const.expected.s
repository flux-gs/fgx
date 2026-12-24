                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from mul_const.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT f
f            ENT
f_stkok
                LDA     4+f_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                ASL
                ASL
                RTL
f_FRAMESIZE   EQU     0
f_STKGUARD    EQU     0
                FGX2_EXPORT h
h            ENT
h_stkok
                LDA     4+h_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                RTL
h_FRAMESIZE   EQU     0
h_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
main_stkok
                LDA     #7
                PHA
                FGX2_FARCALL f
                PLY
                PHA
                LDA     #2
                PHA
                FGX2_FARCALL h
                PLY
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 6
