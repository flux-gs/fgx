                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from m18_fnptr.c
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
                FGX2_EXPORT identity
identity            ENT
                PEI     _fcc_fb
                TSC
identity_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     6+identity_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
identity_FRAMESIZE   EQU     0
identity_STKGUARD    EQU     0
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
                PEA     _m18_fnptr_L0-1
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
_m18_fnptr_L0
                PLY
                TAY
                TYA
                RTL
apply_FRAMESIZE   EQU     0
apply_STKGUARD    EQU     1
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
                LDA     _m18_fnptr_FA1+2
                STA     _fcc_fpr0+2
                LDA     _m18_fnptr_FA1
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     3,S   ; fccstk d=0 b=3
                LDA     _fcc_fpr0
                STA     1,S   ; fccstk d=0 b=1
                PEA     3
                LDA     _fcc_fpr0
                PHK
                PEA     _m18_fnptr_L2-1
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
_m18_fnptr_L2
                PLY
                STA     13,S   ; fccstk d=0 b=13
                PHA
                LDA     #4
                PHA
                LDA     _m18_fnptr_FA3+2
                STA     _fcc_fpr0+2
                LDA     _m18_fnptr_FA3
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL apply
                PLY
                PLY
                PLY
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     13,S   ; fccstk d=0 b=13
                LDA     _m18_fnptr_FA4+2
                STA     _fcc_ptr+2
                LDA     _m18_fnptr_FA4
                STA     _fcc_tmp_b
                STA     5,S   ; fccstk d=0 b=5
                LDA     _fcc_ptr+2
                STA     7,S   ; fccstk d=0 b=7
                LDA     _m18_fnptr_FA5+2
                STA     _fcc_ptr+2
                LDA     _m18_fnptr_FA5
                STA     _fcc_tmp_b
                STA     9,S   ; fccstk d=0 b=9
                LDA     _fcc_ptr+2
                STA     11,S   ; fccstk d=0 b=11
                LDA     13,S   ; fccstk d=0 b=13
                PHA
                PEA     7
                LDA     11,S   ; fccstk d=4 b=7
                STA     _fcc_fpr0+2
                LDA     9,S   ; fccstk d=4 b=5
                STA     _fcc_fpr0
                PHK
                PEA     _m18_fnptr_L6-1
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
_m18_fnptr_L6
                PLY
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     13,S   ; fccstk d=0 b=13
                PHA
                PEA     10
                LDA     15,S   ; fccstk d=4 b=11
                STA     _fcc_fpr0+2
                LDA     13,S   ; fccstk d=4 b=9
                STA     _fcc_fpr0
                PHK
                PEA     _m18_fnptr_L7-1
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
_m18_fnptr_L7
                PLY
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     13,S   ; fccstk d=0 b=13
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                TYA
                RTL
main_FRAMESIZE   EQU     14
main_STKGUARD    EQU     1
                FGX2_RELOC_COUNT 7
