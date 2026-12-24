                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from fn_multi_call.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT add
add            ENT
add_stkok
                LDA     4+add_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                CLC
                ADC     6+add_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                RTL
add_FRAMESIZE   EQU     0
add_STKGUARD    EQU     0
                FGX2_EXPORT sub
sub            ENT
sub_stkok
                LDA     4+sub_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                SEC
                SBC     6+sub_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                RTL
sub_FRAMESIZE   EQU     0
sub_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
main_stkok
                PEA     8
                LDA     #20
                PHA
                FGX2_FARCALL sub
                PLY
                PLY
                PHA
                LDA     #30
                PHA
                FGX2_FARCALL add
                PLY
                PLY
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 6
