                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from m2d_partial.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT sum_row
sum_row            ENT
                PHA
                PHA
sum_row_stkok
                LDA     8+sum_row_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_img2
                LDA     4+sum_row_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_img3
                LDA     6+sum_row_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_img4
                STZ     _fcc_img1
                LDA     #0
                STA     _fcc_img0
_m2d_partial_L0
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img0
                SEC
                SBC     _fcc_img2
                BVC     _m2d_partial_L3
                EOR     #$8000
_m2d_partial_L3
                BPL     _m2d_partial_L2
                LDA     _fcc_img1
                PHA
                LDA     _fcc_img4
                STA     _fcc_ptr+2
                LDA     _fcc_img3
                PHA
                LDA     _fcc_img0
                ASL
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     _fcc_img1
_m2d_partial_L1
                LDA     _fcc_img0
                TAX
                CLC
                ADC     #1
                STA     _fcc_img0
                BRA     _m2d_partial_L0
_m2d_partial_L2
                LDA     _fcc_img1
                PLX
                PLX
                RTL
sum_row_FRAMESIZE   EQU     4
sum_row_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PHA
main_stkok
                PEA     3
                LDA     #0
                STA     _fcc_tmp_b
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA     #g
                CLC
                ADC     _fcc_tmp_b
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL sum_row
                PLY
                PLY
                PLY
                PHA
                PEA     3
                LDA     #6
                STA     _fcc_tmp_b
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA     #g
                CLC
                ADC     _fcc_tmp_b
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL sum_row
                PLY
                PLY
                PLY
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     1,S   ; fccstk d=0 b=1
                PLX
                RTL
main_FRAMESIZE   EQU     2
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 5
