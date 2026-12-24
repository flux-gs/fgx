                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from enum_as_type.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT _enum_as_type_take_enum
_enum_as_type_take_enum            ENT
                PEI     _fcc_fb
                TSC
_enum_as_type_take_enum_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     6+_enum_as_type_take_enum_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_enum_as_type_take_enum_FRAMESIZE   EQU     0
_enum_as_type_take_enum_STKGUARD    EQU     0
                FGX2_EXPORT _enum_as_type_take_enum_ptr
_enum_as_type_take_enum_ptr            ENT
                PEI     _fcc_fb
                TSC
_enum_as_type_take_enum_ptr_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     6+_enum_as_type_take_enum_ptr_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_ptr
                LDA     8+_enum_as_type_take_enum_ptr_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_ptr+2
                LDA     [_fcc_ptr]
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_enum_as_type_take_enum_ptr_FRAMESIZE   EQU     0
_enum_as_type_take_enum_ptr_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #main_FRAMESIZE
main_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #2
                STA     g_type
                LDA     #4
                STA     g_vnode+2
                LDA     #1
                STA     1,S   ; fccstk d=0 b=1
                LDA     g_type
                PHA
                FGX2_FARCALL _enum_as_type_take_enum
                PLY
                STA     3,S   ; fccstk d=0 b=3
                PHA
                LDA     g_vnode+2
                PHA
                FGX2_FARCALL _enum_as_type_take_enum
                PLY
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     3,S   ; fccstk d=0 b=3
                PHA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL _enum_as_type_take_enum_ptr
                PLY
                PLY
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     3,S   ; fccstk d=0 b=3
                CLC
                ADC     #3
                STA     3,S   ; fccstk d=0 b=3
                PHA
                LDA     #8
                CLC
                ADC     #10
                CLC
                ADC     #4
                CLC
                ADC     #4
                CLC
                ADC     #65533
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     3,S   ; fccstk d=0 b=3
                CLC
                ADC     #9
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     4
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 7
