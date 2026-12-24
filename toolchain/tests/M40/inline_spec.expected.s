                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from inline_spec.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT _inline_spec_twice
_inline_spec_twice            ENT
_inline_spec_twice_stkok
                LDA     4+_inline_spec_twice_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                ASL
                RTL
_inline_spec_twice_FRAMESIZE   EQU     0
_inline_spec_twice_STKGUARD    EQU     0
                FGX2_EXPORT thrice
thrice            ENT
thrice_stkok
                LDA     4+thrice_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                RTL
thrice_FRAMESIZE   EQU     0
thrice_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
main_stkok
                LDA     #9
                PHA
                FGX2_FARCALL _inline_spec_twice
                PLY
                PHA
                LDA     #8
                PHA
                FGX2_FARCALL thrice
                PLY
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 6
