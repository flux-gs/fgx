                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from va_args.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT sum3
sum3            ENT
sum3_stkok
                LDA     4+sum3_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                CLC
                ADC     6+sum3_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                CLC
                ADC     8+sum3_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                RTL
sum3_FRAMESIZE   EQU     0
sum3_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
main_stkok
                PEA     1
                PEA     21
                LDA     #20
                PHA
                FGX2_FARCALL sum3
                PLY
                PLY
                PLY
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 4
