                FGX2_MODE 2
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
                PEI     _fcc_fb
                TSC
main_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                PEA     7
                LDA     #6
                PHA
                FGX2_FARCALL mul
                PLY
                PLY
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 4
