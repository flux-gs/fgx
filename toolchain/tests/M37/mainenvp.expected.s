                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from mainenvp.c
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
                LDA     environ+2
                STA     12+main_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                LDA     environ
                STA     10+main_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                STZ     _fcc_img1
                LDA     12+main_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                STA     _fcc_fpr0+2
                LDA     10+main_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                STA     _fcc_fpr0
                LDA     _fcc_fpr0
                CMP     environ
                BNE     _mainenvp_L0
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     environ+2
                REP     #$20
                MX      %00
                BNE     _mainenvp_L0
                LDA     12+main_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                STA     _fcc_fpr0+2
                LDA     10+main_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BEQ     _mainenvp_L0
                LDA     _fcc_img1
                TAX
                CLC
                ADC     #21
                STA     _fcc_img1
_mainenvp_L0
                LDA     #0
                STA     _fcc_img0
_mainenvp_L1
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     12+main_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                STA     _fcc_ptr+2
                LDA     10+main_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                PHA
                LDA     _fcc_img0
                ASL
                ASL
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
                AND     #$00FF
                ORA     _fcc_fpr0
                BEQ     _mainenvp_L3
                LDA     _fcc_img0
                TAX
                SEC
                SBC     #100
                BVC     _mainenvp_L4
                EOR     #$8000
_mainenvp_L4
                BPL     _mainenvp_L3
_mainenvp_L2
                INC     _fcc_img0
                BRA     _mainenvp_L1
_mainenvp_L3
                LDA     _fcc_img0
                SEC
                SBC     #100
                BVC     _mainenvp_L6
                EOR     #$8000
_mainenvp_L6
                BPL     _mainenvp_L5
                LDA     4+main_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                SEC
                SBC     #1
                BVC     _mainenvp_L7
                EOR     #$8000
_mainenvp_L7
                BMI     _mainenvp_L5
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
                AND     #$00FF
                ORA     _fcc_fpr0
                BEQ     _mainenvp_L5
                LDA     _fcc_img1
                CLC
                ADC     #21
                STA     _fcc_img1
_mainenvp_L5
                LDA     _fcc_img1
                PLX
                PLX
                RTL
main_FRAMESIZE   EQU     4
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
