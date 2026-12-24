                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from functypedef.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT ft_up
ft_up            ENT
                PEI     _fcc_fb
                TSC
ft_up_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     ft_n
                CLC
                ADC     #14
                STA     ft_n
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
ft_up_FRAMESIZE   EQU     0
ft_up_STKGUARD    EQU     0
                FGX2_EXPORT ft_two
ft_two            ENT
                PEI     _fcc_fb
                TSC
ft_two_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     ft_n
                INC
                INC
                STA     ft_n
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
ft_two_FRAMESIZE   EQU     0
ft_two_STKGUARD    EQU     0
                FGX2_EXPORT ft_less
ft_less            ENT
ft_less_stkok
                LDA     4+ft_less_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                TAX
                LDA     6+ft_less_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_tmp_b
                TXA
                JSR     _fcc_lts16
                RTL
ft_less_FRAMESIZE   EQU     0
ft_less_STKGUARD    EQU     0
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
                LDA     #ft_tab
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDY     #4
                LDA     [_fcc_fpr0],Y
                PHA
                INY
                INY
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                PEI     _fcc_fpr0+2
                PHA
                LDA     1,S
                STA     _fcc_fpr0
                LDA     3,S
                STA     _fcc_fpr0+2
                PHK
                PEA     _functypedef_L0-1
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
_functypedef_L0
                TAY
                TSC
                CLC
                ADC     #4
                TCS
                TYA
                LDA     #ft_tab+10
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDY     #4
                LDA     [_fcc_fpr0],Y
                PHA
                INY
                INY
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     ft_p
                LDA     _fcc_fpr0+2
                STA     ft_p+2
                STA     _fcc_fpr0+2
                LDA     ft_p
                PEI     _fcc_fpr0+2
                PHA
                LDA     1,S
                STA     _fcc_fpr0
                LDA     3,S
                STA     _fcc_fpr0+2
                PHK
                PEA     _functypedef_L1-1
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
_functypedef_L1
                TAY
                TSC
                CLC
                ADC     #4
                TCS
                TYA
                LDA     _functypedef_FA2
                STA     ft_g
                LDA     _functypedef_FA2+2
                STA     ft_g+2
                STA     _fcc_fpr0+2
                LDA     ft_g
                STA     _fcc_fpr0
                PHK
                PEA     _functypedef_L3-1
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
_functypedef_L3
                LDA     _functypedef_FA4
                STA     ft_c
                LDA     _functypedef_FA4+2
                STA     ft_c+2
                PEA     2
                LDA     #1
                PHA
                LDA     ft_c+2
                STA     _fcc_fpr0+2
                LDA     ft_c
                STA     _fcc_fpr0
                PHK
                PEA     _functypedef_L6-1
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
_functypedef_L6
                PLY
                PLY
                CMP     #0
                BEQ     _functypedef_L5
                PEA     1
                LDA     #2
                PHA
                LDA     ft_c+2
                STA     _fcc_fpr0+2
                LDA     ft_c
                STA     _fcc_fpr0
                PHK
                PEA     _functypedef_L7-1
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
_functypedef_L7
                PLY
                PLY
                CMP     #0
                BNE     _functypedef_L5
                LDA     ft_n
                CLC
                ADC     #12
                STA     ft_n
_functypedef_L5
                LDA     ft_n
                TAY
                TYA
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     1
                FGX2_RELOC_COUNT 5
