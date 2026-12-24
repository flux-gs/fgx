                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from shift_const.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT f
f            ENT
f_stkok
                LDA     4+f_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                ASL
                ASL
                TAX
                LDA     4+f_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                LSR
                STA     _fcc_tmp_b
                TXA
                CLC
                ADC     _fcc_tmp_b
                RTL
f_FRAMESIZE   EQU     0
f_STKGUARD    EQU     0
                FGX2_EXPORT g
g            ENT
g_stkok
                LDA     4+g_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                ASL
                ASL
                ASL
                RTL
g_FRAMESIZE   EQU     0
g_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
main_stkok
                LDA     #5
                PHA
                FGX2_FARCALL f
                PLY
                PHA
                LDA     #1
                PHA
                FGX2_FARCALL g
                PLY
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 6
