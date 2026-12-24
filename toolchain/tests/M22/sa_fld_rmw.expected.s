                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from sa_fld_rmw.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
                PHA
main_stkok
                LDA     #0
                STA     _fcc_img0
_sa_fld_rmw_L0
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img0
                TAX
                SEC
                SBC     #4
                BVC     _sa_fld_rmw_L3
                EOR     #$8000
_sa_fld_rmw_L3
                BPL     _sa_fld_rmw_L2
                LDA     _fcc_img0
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     #blk
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #10
                LDY     #8
                STA     [_fcc_fpr0],Y
                LDA     _fcc_img0
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     #blk
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #0
                LDY     #10
                STA     [_fcc_fpr0],Y
_sa_fld_rmw_L1
                INC     _fcc_img0
                BRA     _sa_fld_rmw_L0
_sa_fld_rmw_L2
                DEC     blk+32
                INC     blk+8
                LDA     blk+20
                CLC
                ADC     #5
                STA     blk+20
                LDA     blk+44
                SEC
                SBC     #3
                STA     blk+44
                LDA     blk+8
                PHA
                LDA     blk+20
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                PHA
                LDA     blk+32
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                PHA
                LDA     blk+44
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                PLX
                RTL
main_FRAMESIZE   EQU     2
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
