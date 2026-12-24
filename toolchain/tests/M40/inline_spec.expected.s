                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from inline_spec.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT _inline_spec_twice
_inline_spec_twice            ENT
                PEI     _fcc_fb
                TSC
_inline_spec_twice_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     6+_inline_spec_twice_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                ASL
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_inline_spec_twice_FRAMESIZE   EQU     0
_inline_spec_twice_STKGUARD    EQU     0
                FGX2_EXPORT thrice
thrice            ENT
                PEI     _fcc_fb
                TSC
thrice_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     6+thrice_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
thrice_FRAMESIZE   EQU     0
thrice_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
main_stkok
                STA     _fcc_fb
                INC     _fcc_fb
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
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 6
