                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from dblstar.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
main_stkok
                LDA     args_argc
                STA     4+main_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                LDA     args_argv+2
                STA     8+main_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                LDA     args_argv
                STA     6+main_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                LDA     4+main_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
