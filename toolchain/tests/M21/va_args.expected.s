                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from va_args.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT sum3
sum3            ENT
                PEI     _fcc_fb
                TSC
sum3_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     6+sum3_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                CLC
                ADC     8+sum3_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                CLC
                ADC     10+sum3_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
sum3_FRAMESIZE   EQU     0
sum3_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
main_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                PEA     1
                PEA     21
                LDA     #20
                PHA
                FGX2_FARCALL sum3
                PLY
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
