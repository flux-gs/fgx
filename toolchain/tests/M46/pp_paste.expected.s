                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from pp_paste.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT _pp_paste_same
_pp_paste_same            ENT
_pp_paste_same_stkok
                LDA     4+_pp_paste_same_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_img0
                LDA     6+_pp_paste_same_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_img1
                LDA     8+_pp_paste_same_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_img2
                LDA     10+_pp_paste_same_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                STA     _fcc_img3
_pp_paste_L0
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     [_fcc_img0]
                AND     #$00FF
                CMP     #0
                BEQ     _pp_paste_L1
                LDA     [_fcc_img0]
                AND     #$00FF
                PHA
                LDA     [_fcc_img2]
                AND     #$00FF
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BNE     _pp_paste_L1
                LDA     _fcc_img1
                STA     _fcc_ptr+2
                LDA     _fcc_img0
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                INC
                STA     _fcc_img0
                LDA     _fcc_img3
                STA     _fcc_ptr+2
                LDA     _fcc_img2
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                CLC
                ADC     #1
                STA     _fcc_img2
                BRA     _pp_paste_L0
_pp_paste_L1
                LDA     [_fcc_img0]
                AND     #$00FF
                PHA
                LDA     [_fcc_img2]
                AND     #$00FF
                STA     _fcc_tmp_b
                PLA
                JSR     _fcc_eq16
                RTL
_pp_paste_same_FRAMESIZE   EQU     0
_pp_paste_same_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PHA
main_stkok
                LDA     var123
                CLC
                ADC     xONE
                CLC
                ADC     x1
                STA     1,S   ; fccstk d=0 b=1
                LDA     #3
                STA     cat3_obj
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pp_paste_S0
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pp_paste_S0
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL _pp_paste_same
                PLY
                PLY
                PLY
                PLY
                CMP     #0
                BNE     _pp_paste_L2
                LDA     #1
                PLX
                RTL
_pp_paste_L2
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pp_paste_S1
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pp_paste_S1
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL _pp_paste_same
                PLY
                PLY
                PLY
                PLY
                CMP     #0
                BNE     _pp_paste_L3
                LDA     #2
                PLX
                RTL
_pp_paste_L3
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pp_paste_S2
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pp_paste_S2
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL _pp_paste_same
                PLY
                PLY
                PLY
                PLY
                CMP     #0
                BNE     _pp_paste_L4
                LDA     #3
                PLX
                RTL
_pp_paste_L4
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     cat3_obj
                SEC
                SBC     #3
                PLX
                RTL
main_FRAMESIZE   EQU     2
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 6
