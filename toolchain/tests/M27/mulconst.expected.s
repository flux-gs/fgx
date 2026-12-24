                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from mulconst.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT _mulconst_times
_mulconst_times            ENT
                PEI     _fcc_fb
                TSC
_mulconst_times_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     6+_mulconst_times_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                TAX
                LDA     6+_mulconst_times_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                STA     _fcc_tmp_b
                TXA
                CLC
                ADC     _fcc_tmp_b
                TAX
                LDA     6+_mulconst_times_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                STA     _fcc_tmp_b
                TXA
                CLC
                ADC     _fcc_tmp_b
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_mulconst_times_FRAMESIZE   EQU     0
_mulconst_times_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_img16
                PEI     _fcc_img17
                PHA
                PHA
main_stkok
                STZ     _fcc_img17
                LDA     #0
                STA     _fcc_img16
_mulconst_L0
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                TAX
                SEC
                SBC     #5
                BVC     _mulconst_L3
                EOR     #$8000
_mulconst_L3
                BPL     _mulconst_L2
                LDA     _fcc_img16
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     #_mulconst_tbl
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_img16
                TAX
                CLC
                ADC     #1
                LDY     #10
                STA     [_fcc_fpr0],Y
_mulconst_L1
                INC     _fcc_img16
                BRA     _mulconst_L0
_mulconst_L2
                LDA     #0
                STA     _fcc_img16
_mulconst_L4
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                TAX
                SEC
                SBC     #5
                BVC     _mulconst_L7
                EOR     #$8000
_mulconst_L7
                BPL     _mulconst_L6
                LDA     _fcc_img17
                PHA
                LDA     _fcc_img16
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     #_mulconst_tbl
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDY     #10
                LDA     [_fcc_fpr0],Y
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     _fcc_img17
_mulconst_L5
                INC     _fcc_img16
                BRA     _mulconst_L4
_mulconst_L6
                LDA     _fcc_img17
                PHA
                LDA     #3
                PHA
                FGX2_FARCALL _mulconst_times
                PLY
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                CLC
                ADC     #72
                STA     _fcc_img17
                AND     #255
                PLX
                PLX
                PLX
                STX     _fcc_img17
                PLX
                STX     _fcc_img16
                RTL
main_FRAMESIZE   EQU     8
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 4
