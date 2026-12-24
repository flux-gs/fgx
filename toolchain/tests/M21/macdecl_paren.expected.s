                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from macdecl_paren.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT add7
add7            ENT
                PEI     _fcc_fb
                TSC
add7_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #7
                CLC
                ADC     6+add7_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
add7_FRAMESIZE   EQU     0
add7_STKGUARD    EQU     0
                FGX2_EXPORT noop
noop            ENT
                PEI     _fcc_fb
                TSC
noop_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
noop_FRAMESIZE   EQU     0
noop_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
main_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                FGX2_FARCALL noop
                LDA     #35
                PHA
                FGX2_FARCALL add7
                PLY
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 6
