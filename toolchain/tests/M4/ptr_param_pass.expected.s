                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from ptr_param_pass.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT dbl
dbl            ENT
                PEI     _fcc_fb
                TSC
dbl_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     6+dbl_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_ptr
                LDA     8+dbl_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_ptr+2
                LDA     [_fcc_ptr]
                PHA
                LDA     8+dbl_FRAMESIZE,S   ; fccstk d=2 b=6 fs
                STA     _fcc_ptr
                LDA     10+dbl_FRAMESIZE,S   ; fccstk d=2 b=8 fs
                STA     _fcc_ptr+2
                LDA     [_fcc_ptr]
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
dbl_FRAMESIZE   EQU     0
dbl_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #main_FRAMESIZE
main_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #21
                STA     1,S   ; fccstk d=0 b=1
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL dbl
                PLY
                PLY
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     2
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 4
