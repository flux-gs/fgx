                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from typespecorder.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT pick
pick            ENT
pick_stkok
                LDA     4+pick_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                SEC
                SBC     6+pick_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                BVC     _typespecorder_L2
                EOR     #$8000
_typespecorder_L2
                BPL     _typespecorder_L0
                LDA     4+pick_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                BRA     _typespecorder_L1
_typespecorder_L0
                LDA     6+pick_FRAMESIZE,S   ; fccstk d=0 b=6 fs
_typespecorder_L1
                RTL
pick_FRAMESIZE   EQU     0
pick_STKGUARD    EQU     0
                FGX2_EXPORT mask
mask            ENT
mask_stkok
                LDA     4+mask_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                AND     #255
                RTL
mask_FRAMESIZE   EQU     0
mask_STKGUARD    EQU     0
                FGX2_EXPORT big
big            ENT
big_stkok
                LDA     6+big_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_long_hi
                LDA     4+big_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                AND     #15
                STZ     _fcc_long_hi
                RTL
big_FRAMESIZE   EQU     0
big_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PHA
main_stkok
                LDA     #0
                STA     1,S   ; fccstk d=0 b=1
                PHA
                PEA     40
                LDA     #20
                PHA
                FGX2_FARCALL pick
                PLY
                PLY
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     1,S   ; fccstk d=0 b=1
                PHA
                LDA     #274
                PHA
                FGX2_FARCALL mask
                PLY
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     1,S   ; fccstk d=0 b=1
                PHA
                STZ     _fcc_long_hi
                LDA     #$0024
                PEI     _fcc_long_hi
                PHA
                FGX2_FARCALL big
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
                FGX2_RELOC_COUNT 8
