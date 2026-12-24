                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from varargs_lint.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT sum
sum            ENT
                TSC
                SEC
                SBC     #sum_FRAMESIZE
sum_stkok        TCS
                LDA     4+sum_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_img1
                STZ     _fcc_ptr+2
                TSC
                CLC
                ADC     #6+sum_FRAMESIZE
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0+2
                STA     _fcc_img3
                LDA     _fcc_fpr0
                STA     _fcc_img2
                LDA     #0
                STA     _fcc_img0
_varargs_lint_L0
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img1
                STA     _fcc_tmp_b
                DEC
                STA     _fcc_img1
                LDA     _fcc_tmp_b
                TAX
                STZ     _fcc_tmp_b
                TXA
                LDX     _fcc_tmp_b
                STA     _fcc_tmp_b
                TXA
                SEC
                SBC     _fcc_tmp_b
                BVC     _varargs_lint_L2
                EOR     #$8000
_varargs_lint_L2
                BPL     _varargs_lint_L1
                LDA     _fcc_img0
                PHA
                LDA     [_fcc_img2]
                PHA
                LDA     _fcc_img2
                INC
                INC
                STA     _fcc_img2
                PLA
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     _fcc_img0
                BRA     _varargs_lint_L0
_varargs_lint_L1
                LDA     _fcc_img0
                TAY
                TSC
                CLC
                ADC     #sum_FRAMESIZE
                TCS
                TYA
                RTL
sum_FRAMESIZE   EQU     6
sum_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
main_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                PEA     7
                PEA     15
                PEA     20
                LDA     #3
                PHA
                FGX2_FARCALL sum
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
                FGX2_RELOC_COUNT 4
