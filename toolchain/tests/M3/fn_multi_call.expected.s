                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from fn_multi_call.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT add
add            ENT
                PEI     _fcc_fb
                TSC
add_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     6+add_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                CLC
                ADC     8+add_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
add_FRAMESIZE   EQU     0
add_STKGUARD    EQU     0
                FGX2_EXPORT sub
sub            ENT
                PEI     _fcc_fb
                TSC
sub_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     6+sub_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                SEC
                SBC     8+sub_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
sub_FRAMESIZE   EQU     0
sub_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
main_stkok
                STA     _fcc_fb
                INC     _fcc_fb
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
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 6
