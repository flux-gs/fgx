                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from fn_arg2.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT mul
mul            ENT
mul_stkok
                LDA     4+mul_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                TAX
                LDA     6+mul_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_tmp_b
                TXA
                JSR     _fcc_mul16
                RTL
mul_FRAMESIZE   EQU     0
mul_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
main_stkok
                PEA     7
                LDA     #6
                PHA
                FGX2_FARCALL mul
                PLY
                PLY
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 4
