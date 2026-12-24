                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from macdecl_paren.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT add7
add7            ENT
add7_stkok
                LDA     #7
                CLC
                ADC     4+add7_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                RTL
add7_FRAMESIZE   EQU     0
add7_STKGUARD    EQU     0
                FGX2_EXPORT noop
noop            ENT
noop_stkok
                RTL
noop_FRAMESIZE   EQU     0
noop_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
main_stkok
                FGX2_FARCALL noop
                LDA     #35
                PHA
                FGX2_FARCALL add7
                PLY
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 6
