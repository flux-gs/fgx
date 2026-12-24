                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from mul_const.c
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
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
f_FRAMESIZE   EQU     0
f_STKGUARD    EQU     0
                FGX2_EXPORT h
h            ENT
                PEI     _fcc_fb
                TSC
h_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     6+h_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
h_FRAMESIZE   EQU     0
h_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
main_stkok
                STA     _fcc_fb
                INC     _fcc_fb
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
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 6
