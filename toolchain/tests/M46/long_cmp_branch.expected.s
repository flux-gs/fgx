                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from long_cmp_branch.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT lsel
lsel            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #lsel_FRAMESIZE
                DO      lsel_STKGUARD
                BCC     lsel_stkovf
                CMP     _fcc_stkfloor
                BCS     lsel_stkok
lsel_stkovf       JMP     _fcc_stkoflow
                FIN
lsel_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #0
                STA     _fcc_img0
                DO      8+lsel_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+lsel_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+lsel_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_long_hi
                DO      6+lsel_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+lsel_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+lsel_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                DO      16+lsel_FRAMESIZE/256
                TSC
                CLC
                ADC     #16+lsel_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     16+lsel_FRAMESIZE,S   ; fccstk d=4 b=12 fs
                FIN
                STA     _fcc_long_hi
                DO      14+lsel_FRAMESIZE/256
                TSC
                CLC
                ADC     #14+lsel_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     14+lsel_FRAMESIZE,S   ; fccstk d=4 b=10 fs
                FIN
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                CMP     _fcc_long_b_lo
                LDA     _fcc_long_hi
                SBC     _fcc_long_b_hi
                BVC     _long_cmp_branch_L1
                EOR     #$8000
_long_cmp_branch_L1
                BPL     _long_cmp_branch_L0
                LDA     _fcc_img0
                ORA     #1
                STA     _fcc_img0
_long_cmp_branch_L0
                DO      8+lsel_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+lsel_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+lsel_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_long_hi
                DO      6+lsel_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+lsel_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+lsel_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                DO      16+lsel_FRAMESIZE/256
                TSC
                CLC
                ADC     #16+lsel_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     16+lsel_FRAMESIZE,S   ; fccstk d=4 b=12 fs
                FIN
                STA     _fcc_long_hi
                DO      14+lsel_FRAMESIZE/256
                TSC
                CLC
                ADC     #14+lsel_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     14+lsel_FRAMESIZE,S   ; fccstk d=4 b=10 fs
                FIN
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                STA     _fcc_long_gts_tmp_lo
                LDA     _fcc_long_b_lo
                CMP     _fcc_long_gts_tmp_lo
                LDA     _fcc_long_b_hi
                SBC     _fcc_long_hi
                BVC     _long_cmp_branch_L3
                EOR     #$8000
_long_cmp_branch_L3
                BMI     _long_cmp_branch_L2
                LDA     _fcc_img0
                ORA     #2
                STA     _fcc_img0
_long_cmp_branch_L2
                DO      8+lsel_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+lsel_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+lsel_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_long_hi
                DO      6+lsel_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+lsel_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+lsel_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                DO      16+lsel_FRAMESIZE/256
                TSC
                CLC
                ADC     #16+lsel_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     16+lsel_FRAMESIZE,S   ; fccstk d=4 b=12 fs
                FIN
                STA     _fcc_long_hi
                DO      14+lsel_FRAMESIZE/256
                TSC
                CLC
                ADC     #14+lsel_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     14+lsel_FRAMESIZE,S   ; fccstk d=4 b=10 fs
                FIN
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                STA     _fcc_long_gts_tmp_lo
                LDA     _fcc_long_b_lo
                CMP     _fcc_long_gts_tmp_lo
                LDA     _fcc_long_b_hi
                SBC     _fcc_long_hi
                BVC     _long_cmp_branch_L5
                EOR     #$8000
_long_cmp_branch_L5
                BPL     _long_cmp_branch_L4
                LDA     _fcc_img0
                ORA     #4
                STA     _fcc_img0
_long_cmp_branch_L4
                DO      8+lsel_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+lsel_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+lsel_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_long_hi
                DO      6+lsel_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+lsel_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+lsel_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                DO      16+lsel_FRAMESIZE/256
                TSC
                CLC
                ADC     #16+lsel_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     16+lsel_FRAMESIZE,S   ; fccstk d=4 b=12 fs
                FIN
                STA     _fcc_long_hi
                DO      14+lsel_FRAMESIZE/256
                TSC
                CLC
                ADC     #14+lsel_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     14+lsel_FRAMESIZE,S   ; fccstk d=4 b=10 fs
                FIN
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                CMP     _fcc_long_b_lo
                LDA     _fcc_long_hi
                SBC     _fcc_long_b_hi
                BVC     _long_cmp_branch_L7
                EOR     #$8000
_long_cmp_branch_L7
                BMI     _long_cmp_branch_L6
                LDA     _fcc_img0
                ORA     #8
                STA     _fcc_img0
_long_cmp_branch_L6
                DO      8+lsel_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+lsel_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+lsel_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_long_hi
                DO      6+lsel_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+lsel_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+lsel_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                DO      16+lsel_FRAMESIZE/256
                TSC
                CLC
                ADC     #16+lsel_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     16+lsel_FRAMESIZE,S   ; fccstk d=4 b=12 fs
                FIN
                STA     _fcc_long_hi
                DO      14+lsel_FRAMESIZE/256
                TSC
                CLC
                ADC     #14+lsel_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     14+lsel_FRAMESIZE,S   ; fccstk d=4 b=10 fs
                FIN
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                CMP     _fcc_long_b_lo
                BNE     _long_cmp_branch_L8
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _long_cmp_branch_L8
                LDA     _fcc_img0
                ORA     #16
                STA     _fcc_img0
_long_cmp_branch_L8
                DO      8+lsel_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+lsel_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+lsel_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_long_hi
                DO      6+lsel_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+lsel_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+lsel_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                DO      16+lsel_FRAMESIZE/256
                TSC
                CLC
                ADC     #16+lsel_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     16+lsel_FRAMESIZE,S   ; fccstk d=4 b=12 fs
                FIN
                STA     _fcc_long_hi
                DO      14+lsel_FRAMESIZE/256
                TSC
                CLC
                ADC     #14+lsel_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     14+lsel_FRAMESIZE,S   ; fccstk d=4 b=10 fs
                FIN
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                CMP     _fcc_long_b_lo
                BNE     _long_cmp_branch_L10
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_cmp_branch_L9
_long_cmp_branch_L10
                LDA     _fcc_img0
                TAX
                ORA     #32
                STA     _fcc_img0
_long_cmp_branch_L9
                LDA     _fcc_img0
                TAY
                TSC
                CLC
                ADC     #lsel_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
lsel_FRAMESIZE   EQU     2
lsel_STKGUARD    EQU     0
                FGX2_EXPORT usel
usel            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #usel_FRAMESIZE
                DO      usel_STKGUARD
                BCC     usel_stkovf
                CMP     _fcc_stkfloor
                BCS     usel_stkok
usel_stkovf       JMP     _fcc_stkoflow
                FIN
usel_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #0
                STA     _fcc_img0
                DO      8+usel_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+usel_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+usel_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_long_hi
                DO      6+usel_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+usel_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+usel_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                DO      16+usel_FRAMESIZE/256
                TSC
                CLC
                ADC     #16+usel_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     16+usel_FRAMESIZE,S   ; fccstk d=4 b=12 fs
                FIN
                STA     _fcc_long_hi
                DO      14+usel_FRAMESIZE/256
                TSC
                CLC
                ADC     #14+usel_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     14+usel_FRAMESIZE,S   ; fccstk d=4 b=10 fs
                FIN
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                CMP     _fcc_long_b_lo
                LDA     _fcc_long_hi
                SBC     _fcc_long_b_hi
                BCS     _long_cmp_branch_L11
                LDA     _fcc_img0
                ORA     #1
                STA     _fcc_img0
_long_cmp_branch_L11
                DO      8+usel_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+usel_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+usel_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_long_hi
                DO      6+usel_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+usel_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+usel_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                DO      16+usel_FRAMESIZE/256
                TSC
                CLC
                ADC     #16+usel_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     16+usel_FRAMESIZE,S   ; fccstk d=4 b=12 fs
                FIN
                STA     _fcc_long_hi
                DO      14+usel_FRAMESIZE/256
                TSC
                CLC
                ADC     #14+usel_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     14+usel_FRAMESIZE,S   ; fccstk d=4 b=10 fs
                FIN
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                STA     _fcc_long_gts_tmp_lo
                LDA     _fcc_long_b_lo
                CMP     _fcc_long_gts_tmp_lo
                LDA     _fcc_long_b_hi
                SBC     _fcc_long_hi
                BCC     _long_cmp_branch_L12
                LDA     _fcc_img0
                ORA     #2
                STA     _fcc_img0
_long_cmp_branch_L12
                DO      8+usel_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+usel_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+usel_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_long_hi
                DO      6+usel_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+usel_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+usel_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                DO      16+usel_FRAMESIZE/256
                TSC
                CLC
                ADC     #16+usel_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     16+usel_FRAMESIZE,S   ; fccstk d=4 b=12 fs
                FIN
                STA     _fcc_long_hi
                DO      14+usel_FRAMESIZE/256
                TSC
                CLC
                ADC     #14+usel_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     14+usel_FRAMESIZE,S   ; fccstk d=4 b=10 fs
                FIN
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                STA     _fcc_long_gts_tmp_lo
                LDA     _fcc_long_b_lo
                CMP     _fcc_long_gts_tmp_lo
                LDA     _fcc_long_b_hi
                SBC     _fcc_long_hi
                BCS     _long_cmp_branch_L13
                LDA     _fcc_img0
                ORA     #4
                STA     _fcc_img0
_long_cmp_branch_L13
                DO      8+usel_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+usel_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+usel_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_long_hi
                DO      6+usel_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+usel_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+usel_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                DO      16+usel_FRAMESIZE/256
                TSC
                CLC
                ADC     #16+usel_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     16+usel_FRAMESIZE,S   ; fccstk d=4 b=12 fs
                FIN
                STA     _fcc_long_hi
                DO      14+usel_FRAMESIZE/256
                TSC
                CLC
                ADC     #14+usel_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     14+usel_FRAMESIZE,S   ; fccstk d=4 b=10 fs
                FIN
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                CMP     _fcc_long_b_lo
                LDA     _fcc_long_hi
                SBC     _fcc_long_b_hi
                BCC     _long_cmp_branch_L14
                LDA     _fcc_img0
                ORA     #8
                STA     _fcc_img0
_long_cmp_branch_L14
                DO      8+usel_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+usel_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+usel_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_long_hi
                DO      6+usel_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+usel_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+usel_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                DO      16+usel_FRAMESIZE/256
                TSC
                CLC
                ADC     #16+usel_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     16+usel_FRAMESIZE,S   ; fccstk d=4 b=12 fs
                FIN
                STA     _fcc_long_hi
                DO      14+usel_FRAMESIZE/256
                TSC
                CLC
                ADC     #14+usel_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     14+usel_FRAMESIZE,S   ; fccstk d=4 b=10 fs
                FIN
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                CMP     _fcc_long_b_lo
                BNE     _long_cmp_branch_L15
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _long_cmp_branch_L15
                LDA     _fcc_img0
                ORA     #16
                STA     _fcc_img0
_long_cmp_branch_L15
                DO      8+usel_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+usel_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+usel_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_long_hi
                DO      6+usel_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+usel_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+usel_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                DO      16+usel_FRAMESIZE/256
                TSC
                CLC
                ADC     #16+usel_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     16+usel_FRAMESIZE,S   ; fccstk d=4 b=12 fs
                FIN
                STA     _fcc_long_hi
                DO      14+usel_FRAMESIZE/256
                TSC
                CLC
                ADC     #14+usel_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     14+usel_FRAMESIZE,S   ; fccstk d=4 b=10 fs
                FIN
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                CMP     _fcc_long_b_lo
                BNE     _long_cmp_branch_L17
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_cmp_branch_L16
_long_cmp_branch_L17
                LDA     _fcc_img0
                TAX
                ORA     #32
                STA     _fcc_img0
_long_cmp_branch_L16
                LDA     _fcc_img0
                TAY
                TSC
                CLC
                ADC     #usel_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
usel_FRAMESIZE   EQU     2
usel_STKGUARD    EQU     0
                FGX2_EXPORT psel
psel            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #psel_FRAMESIZE
                DO      psel_STKGUARD
                BCC     psel_stkovf
                CMP     _fcc_stkfloor
                BCS     psel_stkok
psel_stkovf       JMP     _fcc_stkoflow
                FIN
psel_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #0
                STA     _fcc_img0
                DO      8+psel_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+psel_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+psel_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_fpr0+2
                DO      6+psel_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+psel_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+psel_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_fpr0
                DO      12+psel_FRAMESIZE/256
                TSC
                CLC
                ADC     #12+psel_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     12+psel_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                FIN
                STA     _fcc_fpr1+2
                DO      10+psel_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+psel_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+psel_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                STA     _fcc_fpr1
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                SBC     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BCS     _long_cmp_branch_L18
                LDA     _fcc_img0
                TAX
                ORA     #1
                STA     _fcc_img0
_long_cmp_branch_L18
                LDA     _fcc_fpr1
                CMP     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr1+2
                SBC     _fcc_fpr0+2
                REP     #$20
                MX      %00
                BCC     _long_cmp_branch_L19
                LDA     _fcc_img0
                TAX
                ORA     #2
                STA     _fcc_img0
_long_cmp_branch_L19
                LDA     _fcc_fpr1
                CMP     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr1+2
                SBC     _fcc_fpr0+2
                REP     #$20
                MX      %00
                BCS     _long_cmp_branch_L20
                LDA     _fcc_img0
                TAX
                ORA     #4
                STA     _fcc_img0
_long_cmp_branch_L20
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                SBC     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BCC     _long_cmp_branch_L21
                LDA     _fcc_img0
                TAX
                ORA     #8
                STA     _fcc_img0
_long_cmp_branch_L21
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BNE     _long_cmp_branch_L22
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BNE     _long_cmp_branch_L22
                LDA     _fcc_img0
                TAX
                ORA     #16
                STA     _fcc_img0
_long_cmp_branch_L22
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BNE     _long_cmp_branch_L24
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BEQ     _long_cmp_branch_L23
_long_cmp_branch_L24
                LDA     _fcc_img0
                TAX
                ORA     #32
                STA     _fcc_img0
_long_cmp_branch_L23
                LDA     _fcc_img0
                TAY
                TSC
                CLC
                ADC     #psel_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
psel_FRAMESIZE   EQU     2
psel_STKGUARD    EQU     0
                FGX2_EXPORT nest
nest            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #nest_FRAMESIZE
                DO      nest_STKGUARD
                BCC     nest_stkovf
                CMP     _fcc_stkfloor
                BCS     nest_stkok
nest_stkovf       JMP     _fcc_stkoflow
                FIN
nest_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      8+nest_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+nest_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+nest_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_long_hi
                DO      6+nest_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+nest_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+nest_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                DO      16+nest_FRAMESIZE/256
                TSC
                CLC
                ADC     #16+nest_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     16+nest_FRAMESIZE,S   ; fccstk d=4 b=12 fs
                FIN
                STA     _fcc_long_hi
                DO      14+nest_FRAMESIZE/256
                TSC
                CLC
                ADC     #14+nest_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     14+nest_FRAMESIZE,S   ; fccstk d=4 b=10 fs
                FIN
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                DO      24+nest_FRAMESIZE/256
                TSC
                CLC
                ADC     #24+nest_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     24+nest_FRAMESIZE,S   ; fccstk d=8 b=16 fs
                FIN
                STA     _fcc_long_hi
                DO      22+nest_FRAMESIZE/256
                TSC
                CLC
                ADC     #22+nest_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     22+nest_FRAMESIZE,S   ; fccstk d=8 b=14 fs
                FIN
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                STA     _fcc_long_gts_tmp_lo
                LDA     _fcc_long_b_lo
                CMP     _fcc_long_gts_tmp_lo
                LDA     _fcc_long_b_hi
                SBC     _fcc_long_hi
                BVC     _long_cmp_branch_L28
                EOR     #$8000
_long_cmp_branch_L28
                BPL     _long_cmp_branch_L26
                DO      16+nest_FRAMESIZE/256
                TSC
                CLC
                ADC     #16+nest_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     16+nest_FRAMESIZE,S   ; fccstk d=4 b=12 fs
                FIN
                STA     _fcc_long_hi
                DO      14+nest_FRAMESIZE/256
                TSC
                CLC
                ADC     #14+nest_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     14+nest_FRAMESIZE,S   ; fccstk d=4 b=10 fs
                FIN
                BRA     _long_cmp_branch_L27
_long_cmp_branch_L26
                DO      20+nest_FRAMESIZE/256
                TSC
                CLC
                ADC     #20+nest_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     20+nest_FRAMESIZE,S   ; fccstk d=4 b=16 fs
                FIN
                STA     _fcc_long_hi
                DO      18+nest_FRAMESIZE/256
                TSC
                CLC
                ADC     #18+nest_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     18+nest_FRAMESIZE,S   ; fccstk d=4 b=14 fs
                FIN
_long_cmp_branch_L27
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                STA     _fcc_long_gts_tmp_lo
                LDA     _fcc_long_b_lo
                CMP     _fcc_long_gts_tmp_lo
                LDA     _fcc_long_b_hi
                SBC     _fcc_long_hi
                BVC     _long_cmp_branch_L29
                EOR     #$8000
_long_cmp_branch_L29
                BPL     _long_cmp_branch_L25
                LDA     #1
                TAY
                TSC
                CLC
                ADC     #nest_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_long_cmp_branch_L25
                LDA     #0
                TAY
                TSC
                CLC
                ADC     #nest_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
nest_FRAMESIZE   EQU     0
nest_STKGUARD    EQU     0
                FGX2_EXPORT walk
walk            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #walk_FRAMESIZE
                DO      walk_STKGUARD
                BCC     walk_stkovf
                CMP     _fcc_stkfloor
                BCS     walk_stkok
walk_stkovf       JMP     _fcc_stkoflow
                FIN
walk_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+walk_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+walk_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+walk_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_img1
                DO      8+walk_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+walk_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+walk_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_img2
                LDA     #0
                STA     _fcc_img0
_long_cmp_branch_L30
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img2
                STA     _fcc_fpr0+2
                LDA     _fcc_img1
                STA     _fcc_fpr0
                DO      12+walk_FRAMESIZE/256
                TSC
                CLC
                ADC     #12+walk_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     12+walk_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                FIN
                STA     _fcc_fpr1+2
                DO      10+walk_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+walk_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+walk_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                STA     _fcc_fpr1
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                SBC     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BCS     _long_cmp_branch_L31
                LDA     _fcc_img2
                STA     _fcc_ptr+2
                LDA     _fcc_img1
                CLC
                ADC     #1
                STA     _fcc_img1
                INC     _fcc_img0
                BRA     _long_cmp_branch_L30
_long_cmp_branch_L31
                LDA     _fcc_img0
                TAY
                TSC
                CLC
                ADC     #walk_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
walk_FRAMESIZE   EQU     2
walk_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #main_FRAMESIZE
                DO      main_STKGUARD
                BCC     main_stkovf
                CMP     _fcc_stkfloor
                BCS     main_stkok
main_stkovf       JMP     _fcc_stkoflow
                FIN
main_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$0002
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$0001
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL lsel
                PLY
                PLY
                PLY
                PLY
                TAX
                CMP     #35
                BEQ     _long_cmp_branch_L32
                LDA     #1
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_long_cmp_branch_L32
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$0001
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$0002
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL lsel
                PLY
                PLY
                PLY
                PLY
                TAX
                CMP     #44
                BEQ     _long_cmp_branch_L33
                LDA     #2
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_long_cmp_branch_L33
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$0005
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$0005
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL lsel
                PLY
                PLY
                PLY
                PLY
                TAX
                CMP     #26
                BEQ     _long_cmp_branch_L34
                LDA     #3
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_long_cmp_branch_L34
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$0001
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$0001
                JSR     _fcc_long_neg
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL lsel
                PLY
                PLY
                PLY
                PLY
                TAX
                CMP     #35
                BEQ     _long_cmp_branch_L35
                LDA     #4
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_long_cmp_branch_L35
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$0001
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$0001
                JSR     _fcc_long_neg
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL usel
                PLY
                PLY
                PLY
                PLY
                TAX
                CMP     #44
                BEQ     _long_cmp_branch_L36
                LDA     #5
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_long_cmp_branch_L36
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$FFFF
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$0000
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL lsel
                PLY
                PLY
                PLY
                PLY
                TAX
                CMP     #44
                BEQ     _long_cmp_branch_L37
                LDA     #6
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_long_cmp_branch_L37
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$0000
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$FFFF
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL lsel
                PLY
                PLY
                PLY
                PLY
                TAX
                CMP     #35
                BEQ     _long_cmp_branch_L38
                LDA     #7
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_long_cmp_branch_L38
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$0002
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$0001
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL lsel
                PLY
                PLY
                PLY
                PLY
                TAX
                CMP     #35
                BEQ     _long_cmp_branch_L39
                LDA     #8
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_long_cmp_branch_L39
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$0000
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #$0002
                STA     _fcc_long_hi
                LDA     #$0000
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL lsel
                PLY
                PLY
                PLY
                PLY
                TAX
                CMP     #44
                BEQ     _long_cmp_branch_L40
                LDA     #9
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_long_cmp_branch_L40
                LDA     #$7FFF
                STA     _fcc_long_hi
                LDA     #$FFFF
                STA     1,S   ; fccstk d=0 b=1
                TAY
                LDA     _fcc_long_hi
                STA     3,S   ; fccstk d=0 b=3
                TYA
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_long_hi
                LDA     1,S   ; fccstk d=0 b=1
                JSR     _fcc_long_neg
                LDX     #1
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_sub
                STA     5,S   ; fccstk d=0 b=5
                TAY
                LDA     _fcc_long_hi
                STA     7,S   ; fccstk d=0 b=7
                TYA
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_long_hi
                LDA     5,S   ; fccstk d=0 b=5
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     7,S   ; fccstk d=4 b=3
                STA     _fcc_long_hi
                LDA     5,S   ; fccstk d=4 b=1
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL lsel
                PLY
                PLY
                PLY
                PLY
                TAX
                CMP     #44
                BEQ     _long_cmp_branch_L41
                LDA     #10
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_long_cmp_branch_L41
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_long_hi
                LDA     1,S   ; fccstk d=0 b=1
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     11,S   ; fccstk d=4 b=7
                STA     _fcc_long_hi
                LDA     9,S   ; fccstk d=4 b=5
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL lsel
                PLY
                PLY
                PLY
                PLY
                TAX
                CMP     #35
                BEQ     _long_cmp_branch_L42
                LDA     #11
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_long_cmp_branch_L42
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_long_hi
                LDA     1,S   ; fccstk d=0 b=1
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     11,S   ; fccstk d=4 b=7
                STA     _fcc_long_hi
                LDA     9,S   ; fccstk d=4 b=5
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL usel
                PLY
                PLY
                PLY
                PLY
                TAX
                CMP     #44
                BEQ     _long_cmp_branch_L43
                LDA     #12
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_long_cmp_branch_L43
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_long_hi
                LDA     5,S   ; fccstk d=0 b=5
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     11,S   ; fccstk d=4 b=7
                STA     _fcc_long_hi
                LDA     9,S   ; fccstk d=4 b=5
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL lsel
                PLY
                PLY
                PLY
                PLY
                TAX
                CMP     #26
                BEQ     _long_cmp_branch_L44
                LDA     #13
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_long_cmp_branch_L44
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #buf+2
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #buf+1
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL psel
                PLY
                PLY
                PLY
                PLY
                TAX
                CMP     #35
                BEQ     _long_cmp_branch_L45
                LDA     #14
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_long_cmp_branch_L45
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #buf+2
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #buf+2
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL psel
                PLY
                PLY
                PLY
                PLY
                TAX
                CMP     #26
                BEQ     _long_cmp_branch_L46
                LDA     #15
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_long_cmp_branch_L46
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #buf+2
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #buf+3
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL psel
                PLY
                PLY
                PLY
                PLY
                TAX
                CMP     #44
                BEQ     _long_cmp_branch_L47
                LDA     #16
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_long_cmp_branch_L47
                LDA     #$0008
                STA     _fcc_long_hi
                LDA     #$FF00
                STA     _fcc_fpr0
                STZ     _fcc_fpr0+2
                LDA     _fcc_long_hi
                SEP     #$20
                MX      %10
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     #$0009
                STA     _fcc_long_hi
                LDA     #$0003
                STA     _fcc_fpr0
                STZ     _fcc_fpr0+2
                LDA     _fcc_long_hi
                SEP     #$20
                MX      %10
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL psel
                PLY
                PLY
                PLY
                PLY
                TAX
                CMP     #44
                BEQ     _long_cmp_branch_L48
                LDA     #17
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_long_cmp_branch_L48
                LDA     #$0009
                STA     _fcc_long_hi
                LDA     #$0003
                STA     _fcc_fpr0
                STZ     _fcc_fpr0+2
                LDA     _fcc_long_hi
                SEP     #$20
                MX      %10
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     #$0008
                STA     _fcc_long_hi
                LDA     #$FF00
                STA     _fcc_fpr0
                STZ     _fcc_fpr0+2
                LDA     _fcc_long_hi
                SEP     #$20
                MX      %10
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL psel
                PLY
                PLY
                PLY
                PLY
                TAX
                CMP     #35
                BEQ     _long_cmp_branch_L49
                LDA     #18
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_long_cmp_branch_L49
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$0004
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$0003
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$0005
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL nest
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                TAX
                CMP     #1
                BEQ     _long_cmp_branch_L50
                LDA     #19
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_long_cmp_branch_L50
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$0004
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$0003
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$0004
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL nest
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                BEQ     _long_cmp_branch_L51
                LDA     #20
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_long_cmp_branch_L51
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$0002
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$0006
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$0004
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL nest
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                BEQ     _long_cmp_branch_L52
                LDA     #21
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_long_cmp_branch_L52
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #buf+5
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #buf
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL walk
                PLY
                PLY
                PLY
                PLY
                TAX
                CMP     #5
                BEQ     _long_cmp_branch_L53
                LDA     #22
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_long_cmp_branch_L53
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #buf+5
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #buf+5
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL walk
                PLY
                PLY
                PLY
                PLY
                CMP     #0
                BEQ     _long_cmp_branch_L54
                LDA     #23
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_long_cmp_branch_L54
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$86A0
                STA     1,S   ; fccstk d=0 b=1
                TAY
                LDA     _fcc_long_hi
                STA     3,S   ; fccstk d=0 b=3
                TYA
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_long_hi
                LDA     1,S   ; fccstk d=0 b=1
                LDX     #34464
                STX     _fcc_long_b_lo
                LDX     #1
                STX     _fcc_long_b_hi
                STA     _fcc_long_gts_tmp_lo
                LDA     _fcc_long_b_lo
                CMP     _fcc_long_gts_tmp_lo
                LDA     _fcc_long_b_hi
                SBC     _fcc_long_hi
                BVC     _long_cmp_branch_L56
                EOR     #$8000
_long_cmp_branch_L56
                BPL     _long_cmp_branch_L55
                LDA     #24
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_long_cmp_branch_L55
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_long_hi
                LDA     1,S   ; fccstk d=0 b=1
                LDX     #34464
                STX     _fcc_long_b_lo
                LDX     #1
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                LDA     _fcc_long_hi
                SBC     _fcc_long_b_hi
                BVC     _long_cmp_branch_L58
                EOR     #$8000
_long_cmp_branch_L58
                BPL     _long_cmp_branch_L57
                LDA     #25
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_long_cmp_branch_L57
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_long_hi
                LDA     1,S   ; fccstk d=0 b=1
                LDX     #34463
                STX     _fcc_long_b_lo
                LDX     #1
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                LDA     _fcc_long_hi
                SBC     _fcc_long_b_hi
                BVC     _long_cmp_branch_L60
                EOR     #$8000
_long_cmp_branch_L60
                BPL     _long_cmp_branch_L59
                LDA     #26
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_long_cmp_branch_L59
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_long_hi
                LDA     1,S   ; fccstk d=0 b=1
                LDX     #34464
                STX     _fcc_long_b_lo
                LDX     #1
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _long_cmp_branch_L62
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _long_cmp_branch_L61
_long_cmp_branch_L62
                LDA     #27
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_long_cmp_branch_L61
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_long_hi
                LDA     1,S   ; fccstk d=0 b=1
                LDX     #34464
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _long_cmp_branch_L63
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _long_cmp_branch_L63
                LDA     #28
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_long_cmp_branch_L63
                LDA     #$FFFF
                STA     9,S   ; fccstk d=0 b=9
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$0001
                STA     5,S   ; fccstk d=0 b=5
                TAY
                LDA     _fcc_long_hi
                STA     7,S   ; fccstk d=0 b=7
                TYA
                LDA     9,S   ; fccstk d=0 b=9
                PHA
                LDA     9,S   ; fccstk d=2 b=7
                STA     _fcc_long_hi
                LDA     7,S   ; fccstk d=2 b=5
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_long_b_lo
                LDX     _fcc_long_b_hi
                STX     _fcc_long_hi
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                CMP     _fcc_long_b_lo
                LDA     _fcc_long_hi
                SBC     _fcc_long_b_hi
                BVC     _long_cmp_branch_L65
                EOR     #$8000
_long_cmp_branch_L65
                BMI     _long_cmp_branch_L64
                LDA     #29
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_long_cmp_branch_L64
                LDA     #$FFFF
                STA     11,S   ; fccstk d=0 b=11
                PHA
                LDA     9,S   ; fccstk d=2 b=7
                STA     _fcc_long_hi
                LDA     7,S   ; fccstk d=2 b=5
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                LDX     #0
                STX     _fcc_long_hi
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_long_b_lo
                LDX     _fcc_long_b_hi
                STX     _fcc_long_hi
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                STA     _fcc_long_gts_tmp_lo
                LDA     _fcc_long_b_lo
                CMP     _fcc_long_gts_tmp_lo
                LDA     _fcc_long_b_hi
                SBC     _fcc_long_hi
                BVC     _long_cmp_branch_L67
                EOR     #$8000
_long_cmp_branch_L67
                BMI     _long_cmp_branch_L66
                LDA     #30
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_long_cmp_branch_L66
                LDA     #42
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     12
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 30
