                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from argvtest.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
                PHA
                PHA
main_stkok
                LDA     args_argc
                STA     4+main_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                LDA     #0
                SEP     #$20
                MX      %10
                PHB
                PLA
                REP     #$20
                MX      %00
                STA     8+main_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                LDA     #args_argv
                STA     6+main_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                LDA     8+main_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_ptr+2
                LDA     6+main_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                PHA
                LDA     #0
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDY     #2
                LDA     [_fcc_ptr],Y
                AND     #$00FF
                STA     _fcc_fpr0+2
                LDA     [_fcc_ptr]
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img1
                LDA     _fcc_fpr0
                STA     _fcc_img0
                LDA     _fcc_img1
                AND     #$00FF
                ORA     _fcc_img0
                BNE     _argvtest_L0
                LDA     #1
                PLX
                PLX
                RTL
_argvtest_L0
                LDA     [_fcc_img0]
                AND     #$00FF
                CMP     #47
                BNE     _argvtest_L1
                LDA     #42
                PLX
                PLX
                RTL
_argvtest_L1
                LDA     #2
                PLX
                PLX
                RTL
main_FRAMESIZE   EQU     4
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
