                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from g_fp_init.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT double_it
double_it            ENT
                PEI     _fcc_fb
                TSC
double_it_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     6+double_it_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                ASL
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
double_it_FRAMESIZE   EQU     0
double_it_STKGUARD    EQU     0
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
                LDA     #6
                PHA
                LDA     gh+2
                STA     _fcc_fpr0+2
                LDA     gh
                STA     _fcc_fpr0
                PHK
                PEA     _g_fp_init_L0-1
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
_g_fp_init_L0
                PLY
                PHA
                LDA     #10
                PHA
                LDA     gh2+2
                STA     _fcc_fpr0+2
                LDA     gh2
                STA     _fcc_fpr0
                PHK
                PEA     _g_fp_init_L1-1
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
_g_fp_init_L1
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
                FGX2_RELOC_COUNT 4
