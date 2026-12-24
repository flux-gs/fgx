                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from static_redecl.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT before
before            ENT
                PEI     _fcc_fb
                TSC
                DO      before_STKGUARD
                BCC     before_stkovf
                CMP     _fcc_stkfloor
                BCS     before_stkok
before_stkovf       JMP     _fcc_stkoflow
                FIN
before_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+before_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+before_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+before_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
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
                DO      _static_redecl_twice_STKGUARD
                BCC     _static_redecl_twice_stkovf
                CMP     _fcc_stkfloor
                BCS     _static_redecl_twice_stkok
_static_redecl_twice_stkovf       JMP     _fcc_stkoflow
                FIN
_static_redecl_twice_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+_static_redecl_twice_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+_static_redecl_twice_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+_static_redecl_twice_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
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
                DO      _static_redecl_thrice_STKGUARD
                BCC     _static_redecl_thrice_stkovf
                CMP     _fcc_stkfloor
                BCS     _static_redecl_thrice_stkok
_static_redecl_thrice_stkovf       JMP     _fcc_stkoflow
                FIN
_static_redecl_thrice_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+_static_redecl_thrice_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+_static_redecl_thrice_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+_static_redecl_thrice_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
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
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #main_FRAMESIZE
                DO      main_STKGUARD
                BCC     main_stkovf
                CMP     _fcc_stkfloor
                BCS     main_stkok
main_stkovf       JMP     _fcc_stkoflow
                FIN
main_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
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
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     1
                FGX2_RELOC_COUNT 9
