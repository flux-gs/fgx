                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from shift_const.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT f
f            ENT
                PEI     _fcc_fb
                TSC
f_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     6+f_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                ASL
                ASL
                TAX
                LDA     6+f_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                LSR
                STA     _fcc_tmp_b
                TXA
                CLC
                ADC     _fcc_tmp_b
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
f_FRAMESIZE   EQU     0
f_STKGUARD    EQU     0
                FGX2_EXPORT g
g            ENT
                PEI     _fcc_fb
                TSC
g_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     6+g_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                ASL
                ASL
                ASL
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
g_FRAMESIZE   EQU     0
g_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
main_stkok
                STA     _fcc_fb
                INC     _fcc_fb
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
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 6
