                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from fn_param.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT triple_it
triple_it            ENT
                PEI     _fcc_fb
                TSC
triple_it_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     6+triple_it_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
triple_it_FRAMESIZE   EQU     0
triple_it_STKGUARD    EQU     0
                FGX2_EXPORT apply
apply            ENT
                TSC
                SEC
                SBC     #apply_FRAMESIZE
                BCC     apply_stkovf
                CMP     _fcc_stkfloor
                BCS     apply_stkok
apply_stkovf       JMP     _fcc_stkoflow
apply_stkok        TCS
                LDA     8+apply_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                PHA
                LDA     8+apply_FRAMESIZE,S   ; fccstk d=2 b=6 fs
                STA     _fcc_fpr0+2
                LDA     6+apply_FRAMESIZE,S   ; fccstk d=2 b=4 fs
                STA     _fcc_fpr0
                PHK
                PEA     _fn_param_L0-1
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
_fn_param_L0
                PLY
                TAY
                TYA
                RTL
apply_FRAMESIZE   EQU     0
apply_STKGUARD    EQU     1
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
main_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #14
                PHA
                LDA     _fn_param_FA1+2
                STA     _fcc_fpr0+2
                LDA     _fn_param_FA1
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL apply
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
