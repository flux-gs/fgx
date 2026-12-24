                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from typespecorder.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT pick
pick            ENT
                PEI     _fcc_fb
                TSC
pick_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     6+pick_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                SEC
                SBC     8+pick_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                BVC     _typespecorder_L2
                EOR     #$8000
_typespecorder_L2
                BPL     _typespecorder_L0
                LDA     6+pick_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                BRA     _typespecorder_L1
_typespecorder_L0
                LDA     8+pick_FRAMESIZE,S   ; fccstk d=0 b=8 fs
_typespecorder_L1
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
pick_FRAMESIZE   EQU     0
pick_STKGUARD    EQU     0
                FGX2_EXPORT mask
mask            ENT
                PEI     _fcc_fb
                TSC
mask_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     6+mask_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                AND     #255
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
mask_FRAMESIZE   EQU     0
mask_STKGUARD    EQU     0
                FGX2_EXPORT big
big            ENT
                PEI     _fcc_fb
                TSC
big_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     8+big_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_long_hi
                LDA     6+big_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                AND     #15
                STZ     _fcc_long_hi
                TAY
                PLA
                STA     _fcc_fb
                TYA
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
