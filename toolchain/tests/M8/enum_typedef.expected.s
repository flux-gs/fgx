                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from enum_typedef.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT _enum_typedef_val
_enum_typedef_val            ENT
_enum_typedef_val_stkok
                LDA     4+_enum_typedef_val_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                RTL
_enum_typedef_val_FRAMESIZE   EQU     0
_enum_typedef_val_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
main_stkok
                LDA     #3
                STA     gcmd
                PEA     39
                LDA     gcmd
                PHA
                FGX2_FARCALL _enum_typedef_val
                PLY
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 4
