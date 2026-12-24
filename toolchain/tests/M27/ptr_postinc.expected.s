                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from ptr_postinc.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT _ptr_postinc_sum_fwd
_ptr_postinc_sum_fwd            ENT
                PHA
                PHA
_ptr_postinc_sum_fwd_stkok
                LDA     4+_ptr_postinc_sum_fwd_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_img2
                LDA     6+_ptr_postinc_sum_fwd_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_img3
                LDA     #0
                STA     _fcc_img0
_ptr_postinc_L0
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     [_fcc_img2]
                INC     _fcc_img2
                AND     #$00FF
                STA     _fcc_img1
                BEQ     _ptr_postinc_L1
                LDA     _fcc_img0
                CLC
                ADC     _fcc_img1
                STA     _fcc_img0
                BRA     _ptr_postinc_L0
_ptr_postinc_L1
                LDA     _fcc_img0
                PLX
                PLX
                RTL
_ptr_postinc_sum_fwd_FRAMESIZE   EQU     4
_ptr_postinc_sum_fwd_STKGUARD    EQU     0
                FGX2_EXPORT _ptr_postinc_sum_bwd
_ptr_postinc_sum_bwd            ENT
                PHA
_ptr_postinc_sum_bwd_stkok
                LDA     8+_ptr_postinc_sum_bwd_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_img0
                LDA     4+_ptr_postinc_sum_bwd_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_img2
                LDA     6+_ptr_postinc_sum_bwd_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_img3
                LDA     #0
                STA     _fcc_img1
_ptr_postinc_L2
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img0
                BMI     _ptr_postinc_L3
                BEQ     _ptr_postinc_L3
_ptr_postinc_L4
                LDA     _fcc_img1
                PHA
                LDA     [_fcc_img2]
                DEC     _fcc_img2
                AND     #$00FF
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     _fcc_img1
                LDA     _fcc_img0
                TAX
                SEC
                SBC     #1
                STA     _fcc_img0
                BRA     _ptr_postinc_L2
_ptr_postinc_L3
                LDA     _fcc_img1
                PLX
                RTL
_ptr_postinc_sum_bwd_FRAMESIZE   EQU     2
_ptr_postinc_sum_bwd_STKGUARD    EQU     0
                FGX2_EXPORT _ptr_postinc_isum_bwd
_ptr_postinc_isum_bwd            ENT
                PHA
_ptr_postinc_isum_bwd_stkok
                LDA     8+_ptr_postinc_isum_bwd_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_img0
                LDA     4+_ptr_postinc_isum_bwd_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_img2
                LDA     6+_ptr_postinc_isum_bwd_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_img3
                LDA     #0
                STA     _fcc_img1
_ptr_postinc_L5
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img0
                BMI     _ptr_postinc_L6
                BEQ     _ptr_postinc_L6
_ptr_postinc_L7
                LDA     _fcc_img1
                PHA
                LDA     [_fcc_img2]
                PHA
                LDA     _fcc_img2
                DEC
                DEC
                STA     _fcc_img2
                PLA
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     _fcc_img1
                LDA     _fcc_img0
                TAX
                SEC
                SBC     #1
                STA     _fcc_img0
                BRA     _ptr_postinc_L5
_ptr_postinc_L6
                LDA     _fcc_img1
                PLX
                RTL
_ptr_postinc_isum_bwd_FRAMESIZE   EQU     2
_ptr_postinc_isum_bwd_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
main_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #1
                SEP     #$20
                MX      %10
                STA     _ptr_postinc_fwd+0
                REP     #$20
                MX      %00
                LDA     #2
                SEP     #$20
                MX      %10
                STA     _ptr_postinc_fwd+1
                REP     #$20
                MX      %00
                LDA     #3
                SEP     #$20
                MX      %10
                STA     _ptr_postinc_fwd+2
                REP     #$20
                MX      %00
                LDA     #4
                SEP     #$20
                MX      %10
                STA     _ptr_postinc_fwd+3
                STZ     _ptr_postinc_fwd+4
                REP     #$20
                MX      %00
                LDA     #5
                SEP     #$20
                MX      %10
                STA     _ptr_postinc_bwd+0
                REP     #$20
                MX      %00
                LDA     #6
                SEP     #$20
                MX      %10
                STA     _ptr_postinc_bwd+1
                REP     #$20
                MX      %00
                LDA     #7
                SEP     #$20
                MX      %10
                STA     _ptr_postinc_bwd+2
                REP     #$20
                MX      %00
                LDA     #10
                STA     _ptr_postinc_v+0
                LDA     #20
                STA     _ptr_postinc_v+2
                LDA     #30
                STA     _ptr_postinc_v+4
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_ptr_postinc_fwd
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _ptr_postinc_sum_fwd
                PLY
                PLY
                PHA
                LDA     #3
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_ptr_postinc_bwd+2
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _ptr_postinc_sum_bwd
                PLY
                PLY
                PLY
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                PHA
                LDA     #3
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_ptr_postinc_v+4
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _ptr_postinc_isum_bwd
                PLY
                PLY
                PLY
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 8
