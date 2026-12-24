                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from bfold_no.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT _bfold_no_viacomplex
_bfold_no_viacomplex            ENT
_bfold_no_viacomplex_stkok
                LDA     4+_bfold_no_viacomplex_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                PHA
                LDA     8+_bfold_no_viacomplex_FRAMESIZE,S   ; fccstk d=2 b=6 fs
                PHA
                LDA     gi
                STA     _fcc_tmp_b
                PLA
                JSR     _fcc_mul16
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                RTL
_bfold_no_viacomplex_FRAMESIZE   EQU     0
_bfold_no_viacomplex_STKGUARD    EQU     0
                FGX2_EXPORT _bfold_no_viaparam
_bfold_no_viaparam            ENT
                PHA
_bfold_no_viaparam_stkok
                LDA     #5
                STA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     4+_bfold_no_viaparam_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                PLX
                RTL
_bfold_no_viaparam_FRAMESIZE   EQU     2
_bfold_no_viaparam_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PHA
                PHA
main_stkok
                LDA     #30
                STA     1,S   ; fccstk d=0 b=1
                PHA
                LDA     cv
                AND     #$00FF
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     3,S   ; fccstk d=0 b=3
                PHA
                PEA     1
                LDA     #1
                PHA
                FGX2_FARCALL _bfold_no_viacomplex
                PLY
                PLY
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     3,S   ; fccstk d=0 b=3
                PHA
                LDA     #0
                PHA
                FGX2_FARCALL _bfold_no_viaparam
                PLY
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     3,S   ; fccstk d=0 b=3
                PLX
                PLX
                RTL
main_FRAMESIZE   EQU     4
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 6
