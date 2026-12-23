                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from typespecorder.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT pick
pick            ENT
                DO      pick_STKGUARD
                BCC     pick_stkovf
                CMP     _fcc_stkfloor
                BCS     pick_stkok
pick_stkovf       JMP     _fcc_stkoflow
                FIN
pick_stkok
                DO      4+pick_FRAMESIZE/256
                TSC
                CLC
                ADC     #4+pick_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     4+pick_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                FIN
                TAX
                DO      6+pick_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+pick_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+pick_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_tmp_b
                TXA
                SEC
                SBC     _fcc_tmp_b
                BVC     _typespecorder_L2
                EOR     #$8000
_typespecorder_L2
                BPL     _typespecorder_L0
                DO      4+pick_FRAMESIZE/256
                TSC
                CLC
                ADC     #4+pick_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     4+pick_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                FIN
                BRA     _typespecorder_L1
_typespecorder_L0
                DO      6+pick_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+pick_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+pick_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
_typespecorder_L1
                RTL
pick_FRAMESIZE   EQU     0
pick_STKGUARD    EQU     0
                FGX2_EXPORT mask
mask            ENT
                DO      mask_STKGUARD
                BCC     mask_stkovf
                CMP     _fcc_stkfloor
                BCS     mask_stkok
mask_stkovf       JMP     _fcc_stkoflow
                FIN
mask_stkok
                DO      4+mask_FRAMESIZE/256
                TSC
                CLC
                ADC     #4+mask_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     4+mask_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                FIN
                TAX
                AND     #255
                RTL
mask_FRAMESIZE   EQU     0
mask_STKGUARD    EQU     0
                FGX2_EXPORT big
big            ENT
                DO      big_STKGUARD
                BCC     big_stkovf
                CMP     _fcc_stkfloor
                BCS     big_stkok
big_stkovf       JMP     _fcc_stkoflow
                FIN
big_stkok
                DO      6+big_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+big_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+big_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_long_hi
                DO      4+big_FRAMESIZE/256
                TSC
                CLC
                ADC     #4+big_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     4+big_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                FIN
                AND     #15
                STZ     _fcc_long_hi
                RTL
big_FRAMESIZE   EQU     0
big_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PHA
                DO      main_STKGUARD
                BCC     main_stkovf
                CMP     _fcc_stkfloor
                BCS     main_stkok
main_stkovf       JMP     _fcc_stkoflow
                FIN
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
