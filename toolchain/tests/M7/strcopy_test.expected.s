                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from strcopy_test.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT copy
copy            ENT
copy_stkok
                LDA     8+copy_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_img0
                LDA     10+copy_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                STA     _fcc_img1
                LDA     4+copy_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_img2
                LDA     6+copy_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_img3
_strcopy_test_L0
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     [_fcc_img0]
                AND     #$00FF
                BEQ     _strcopy_test_L1
                LDA     _fcc_img3
                STA     _fcc_fpr0+2
                LDA     _fcc_img2
                STA     _fcc_fpr0
                LDA     [_fcc_img0]
                AND     #$00FF
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                INC     _fcc_img2
                LDA     _fcc_img1
                STA     _fcc_ptr+2
                LDA     _fcc_img0
                CLC
                ADC     #1
                STA     _fcc_img0
                BRA     _strcopy_test_L0
_strcopy_test_L1
                LDA     _fcc_img3
                STA     _fcc_fpr0+2
                LDA     _fcc_img2
                STA     _fcc_fpr0
                LDA     #0
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                RTL
copy_FRAMESIZE   EQU     0
copy_STKGUARD    EQU     0
                FGX2_EXPORT strlen_
strlen_            ENT
                PHA
                PHA
strlen__stkok
                LDA     6+strlen__FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_fpr0+2
                LDA     4+strlen__FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img1
                LDA     _fcc_fpr0
                STA     _fcc_img0
_strcopy_test_L2
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     [_fcc_img0]
                AND     #$00FF
                BEQ     _strcopy_test_L3
                LDA     _fcc_img1
                STA     _fcc_ptr+2
                LDA     _fcc_img0
                CLC
                ADC     #1
                STA     _fcc_img0
                BRA     _strcopy_test_L2
_strcopy_test_L3
                LDA     _fcc_img1
                STA     _fcc_fpr0+2
                LDA     _fcc_img0
                STA     _fcc_fpr0
                LDA     6+strlen__FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_fpr1+2
                LDA     4+strlen__FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_fpr1
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                PLX
                PLX
                RTL
strlen__FRAMESIZE   EQU     4
strlen__STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
main_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     g_greet+2
                STA     _fcc_fpr0+2
                LDA     g_greet
                PEI     _fcc_fpr0+2
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #g_buf
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL copy
                PLY
                PLY
                PLY
                PLY
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #g_buf
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL strlen_
                PLY
                PLY
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 6
