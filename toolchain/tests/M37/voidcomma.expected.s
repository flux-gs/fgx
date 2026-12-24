                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from voidcomma.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT clear
clear            ENT
                PEI     _fcc_fb
                TSC
clear_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     8+clear_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_fpr0+2
                LDA     6+clear_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_fpr0
                LDA     #0
                STA     [_fcc_fpr0]
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
clear_FRAMESIZE   EQU     0
clear_STKGUARD    EQU     0
                FGX2_EXPORT step
step            ENT
                PHA
step_stkok
                LDA     6+step_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_fpr0+2
                LDA     4+step_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL clear
                PLY
                PLY
                LDA     6+step_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_fpr0+2
                LDA     4+step_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_fpr0
                LDA     #5
                STA     [_fcc_fpr0]
                LDA     4+step_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_ptr
                LDA     6+step_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_ptr+2
                LDA     [_fcc_ptr]
                STA     1,S   ; fccstk d=0 b=1
                PLX
                RTL
step_FRAMESIZE   EQU     2
step_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #main_FRAMESIZE
main_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #99
                STA     1,S   ; fccstk d=0 b=1
                LDA     #0
                STA     3,S   ; fccstk d=0 b=3
                PHA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL step
                PLY
                PLY
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     3,S   ; fccstk d=0 b=3
                LDA     1,S   ; fccstk d=0 b=1
                CMP     #5
                BNE     _voidcomma_L0
                LDA     3,S   ; fccstk d=0 b=3
                CLC
                ADC     #10
                STA     3,S   ; fccstk d=0 b=3
_voidcomma_L0
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #sink
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL clear
                PLY
                PLY
                LDA     3,S   ; fccstk d=0 b=3
                CLC
                ADC     #7
                STA     3,S   ; fccstk d=0 b=3
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL clear
                PLY
                PLY
                LDA     3,S   ; fccstk d=0 b=3
                CLC
                ADC     #20
                STA     3,S   ; fccstk d=0 b=3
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
                FGX2_RELOC_COUNT 8
