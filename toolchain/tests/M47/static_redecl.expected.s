                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from static_redecl.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT before
before            ENT
                PEI     _fcc_fb
                TSC
before_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     6+before_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                PHA
                FGX2_FARCALL _static_redecl_twice
                PLY
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
before_FRAMESIZE   EQU     0
before_STKGUARD    EQU     0
                FGX2_EXPORT _static_redecl_twice
_static_redecl_twice            ENT
                PEI     _fcc_fb
                TSC
_static_redecl_twice_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     6+_static_redecl_twice_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                ASL
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_static_redecl_twice_FRAMESIZE   EQU     0
_static_redecl_twice_STKGUARD    EQU     0
                FGX2_EXPORT _static_redecl_thrice
_static_redecl_thrice            ENT
                PEI     _fcc_fb
                TSC
_static_redecl_thrice_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     6+_static_redecl_thrice_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_static_redecl_thrice_FRAMESIZE   EQU     0
_static_redecl_thrice_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                TSC
                SEC
                SBC     #main_FRAMESIZE
                BCC     main_stkovf
                CMP     _fcc_stkfloor
                BCS     main_stkok
main_stkovf       JMP     _fcc_stkoflow
main_stkok        TCS
                LDA     #5
                PHA
                FGX2_FARCALL before
                PLY
                PHA
                LDA     #4
                PHA
                FGX2_FARCALL _static_redecl_twice
                PLY
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                PHA
                LDA     #6
                PHA
                FGX2_FARCALL _static_redecl_thrice
                PLY
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                PHA
                LDA     #3
                PHA
                LDA     _static_redecl_fp+2
                STA     _fcc_fpr0+2
                LDA     _static_redecl_fp
                STA     _fcc_fpr0
                PHK
                PEA     _static_redecl_L0-1
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                PHA
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                DEC
                PHA
                RTL
_static_redecl_L0
                PLY
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                TAY
                TYA
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     1
                FGX2_RELOC_COUNT 9
