                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from fn_param_knr.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT sum2
sum2            ENT
                PEI     _fcc_fb
                TSC
sum2_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     6+sum2_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                CLC
                ADC     8+sum2_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
sum2_FRAMESIZE   EQU     0
sum2_STKGUARD    EQU     0
                FGX2_EXPORT call2
call2            ENT
                TSC
                SEC
                SBC     #call2_FRAMESIZE
                BCC     call2_stkovf
                CMP     _fcc_stkfloor
                BCS     call2_stkok
call2_stkovf       JMP     _fcc_stkoflow
call2_stkok        TCS
                LDA     6+call2_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_fpr0+2
                LDA     4+call2_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                PEI     _fcc_fpr0+2
                PHA
                LDA     14+call2_FRAMESIZE,S   ; fccstk d=4 b=10 fs
                PHA
                LDA     14+call2_FRAMESIZE,S   ; fccstk d=6 b=8 fs
                PHA
                LDA     5,S
                STA     _fcc_fpr0
                LDA     7,S
                STA     _fcc_fpr0+2
                PHK
                PEA     _fn_param_knr_L0-1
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
_fn_param_knr_L0
                TAY
                TSC
                CLC
                ADC     #8
                TCS
                TYA
                TAY
                TYA
                RTL
call2_FRAMESIZE   EQU     0
call2_STKGUARD    EQU     1
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
main_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                PEA     2
                LDA     #40
                PHA
                LDA     _fn_param_knr_FA1+2
                STA     _fcc_fpr0+2
                LDA     _fn_param_knr_FA1
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL call2
                PLY
                PLY
                PLY
                PLY
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 5
