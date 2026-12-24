                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from param_array.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT lsum
lsum            ENT
                TSC
                SEC
                SBC     #lsum_FRAMESIZE
lsum_stkok        TCS
                LDA     8+lsum_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_img1
                LDA     4+lsum_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_img2
                LDA     6+lsum_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_img3
                LDA     #0
                STA     _fcc_img4
                TAY
                JSR     _fcc_long_from_int
                LDA     _fcc_long_hi
                STA     _fcc_img5
                TYA
                LDA     #0
                STA     _fcc_img0
_param_array_L0
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDX     _fcc_img0
                LDA     _fcc_img1
                STA     _fcc_tmp_b
                TXA
                SEC
                SBC     _fcc_tmp_b
                BVC     _param_array_L3
                EOR     #$8000
_param_array_L3
                BPL     _param_array_L2
                LDA     _fcc_img5
                STA     _fcc_long_hi
                LDA     _fcc_img4
                PEI     _fcc_long_hi
                PHA
                LDA     _fcc_img3
                STA     _fcc_ptr+2
                LDA     _fcc_img2
                PHA
                LDA     _fcc_img0
                ASL
                ASL
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                STA     _fcc_long_b_lo
                LDA     _fcc_ptr
                CLC
                ADC     #2
                STA     _fcc_ptr
                LDA     [_fcc_ptr]
                STA     _fcc_long_hi
                LDA     _fcc_long_b_lo
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_img4
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img5
                TYA
_param_array_L1
                INC     _fcc_img0
                BRA     _param_array_L0
_param_array_L2
                LDA     _fcc_img3
                STA     _fcc_ptr+2
                LDA     _fcc_img2
                PHA
                LDA     #0
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                TAY
                LDA     _fcc_ptr+2
                PHA
                TYA
                PHA
                LDA     #0
                JSR     _fcc_long_from_int
                STA     _fcc_tmp_b
                LDA     1,S
                STA     _fcc_ptr
                LDA     3,S
                STA     _fcc_ptr+2
                LDA     _fcc_tmp_b
                STA     [_fcc_ptr]
                LDA     _fcc_long_hi
                LDY     #2
                STA     [_fcc_ptr],Y
                PLA
                PLA
                LDA     _fcc_img5
                STA     _fcc_long_hi
                LDA     _fcc_img4
                TAY
                TSC
                CLC
                ADC     #lsum_FRAMESIZE
                TCS
                TYA
                RTL
lsum_FRAMESIZE   EQU     6
lsum_STKGUARD    EQU     0
                FGX2_EXPORT ptsum
ptsum            ENT
                PHA
                PHA
ptsum_stkok
                LDA     8+ptsum_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_img2
                LDA     4+ptsum_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_img3
                LDA     6+ptsum_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_img4
                STZ     _fcc_img1
                LDA     #0
                STA     _fcc_img0
_param_array_L4
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDX     _fcc_img0
                LDA     _fcc_img2
                STA     _fcc_tmp_b
                TXA
                SEC
                SBC     _fcc_tmp_b
                BVC     _param_array_L7
                EOR     #$8000
_param_array_L7
                BPL     _param_array_L6
                LDA     _fcc_img1
                PHA
                LDA     _fcc_img4
                STA     _fcc_fpr0+2
                LDA     _fcc_img3
                STA     _fcc_fpr0
                LDA     _fcc_img0
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                PHA
                LDA     _fcc_img4
                STA     _fcc_fpr0+2
                LDA     _fcc_img3
                STA     _fcc_fpr0
                LDA     _fcc_img0
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     _fcc_img1
_param_array_L5
                INC     _fcc_img0
                BRA     _param_array_L4
_param_array_L6
                LDA     _fcc_img4
                STA     _fcc_fpr0+2
                LDA     _fcc_img3
                CLC
                ADC     #4
                INC
                INC
                STA     _fcc_fpr0
                LDA     #7
                STA     [_fcc_fpr0]
                LDA     _fcc_img1
                PLX
                PLX
                RTL
ptsum_FRAMESIZE   EQU     4
ptsum_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PHA
main_stkok
                LDA     #0
                STA     1,S   ; fccstk d=0 b=1
                LDA     #3
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #gl
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL lsum
                PLY
                PLY
                PLY
                LDX     #34476
                STX     _fcc_long_b_lo
                LDX     #1
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _param_array_L8
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _param_array_L8
                LDX     #0
                LDA:    gl+2,X
                STA     _fcc_long_hi
                LDA:    gl,X
                LDX     #0
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _param_array_L8
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _param_array_L8
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #20
                STA     1,S   ; fccstk d=0 b=1
_param_array_L8
                LDA     #2
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #gp
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL ptsum
                PLY
                PLY
                PLY
                CMP     #10
                BNE     _param_array_L9
                LDA     #gp+4
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDY     #2
                LDA     [_fcc_fpr0],Y
                CMP     #7
                BNE     _param_array_L9
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #22
                STA     1,S   ; fccstk d=0 b=1
_param_array_L9
                LDA     1,S   ; fccstk d=0 b=1
                PLX
                RTL
main_FRAMESIZE   EQU     2
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 6
