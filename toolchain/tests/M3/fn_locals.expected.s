                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from fn_locals.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT f
f            ENT
                PHA
f_stkok
                LDA     #10
                STA     1,S   ; fccstk d=0 b=1
                LDA     4+f_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                CLC
                ADC     1,S   ; fccstk d=0 b=1
                PLX
                RTL
f_FRAMESIZE   EQU     2
f_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
main_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #32
                PHA
                FGX2_FARCALL f
                PLY
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 4
