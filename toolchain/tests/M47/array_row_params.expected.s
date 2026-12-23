                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from array_row_params.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT kr1
kr1            ENT
                PEI     _fcc_fb
                TSC
                DO      kr1_STKGUARD
                BCC     kr1_stkovf
                CMP     _fcc_stkfloor
                BCS     kr1_stkok
kr1_stkovf       JMP     _fcc_stkoflow
                FIN
kr1_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                DO      8+kr1_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+kr1_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+kr1_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_fpr0+2
                DO      6+kr1_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+kr1_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+kr1_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_fpr0
                LDA     #1
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     #2
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_long_hi
                LDA     [_fcc_fpr0]
                LDX     #13
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _array_row_params_L1
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _array_row_params_L0
_array_row_params_L1
                INC     fails
_array_row_params_L0
                LDA     #16
                CMP     #16
                BEQ     _array_row_params_L2
                INC     fails
_array_row_params_L2
                DO      8+kr1_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+kr1_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+kr1_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_ptr+2
                DO      6+kr1_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+kr1_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+kr1_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                CLC
                ADC     #16
                DO      6+kr1_FRAMESIZE/256
                PHA
                TSC
                CLC
                ADC     #8+kr1_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                PLA
                STA     [_fcc_fp]
                ELSE
                STA     6+kr1_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                DO      8+kr1_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+kr1_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+kr1_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_fpr0+2
                DO      6+kr1_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+kr1_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+kr1_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_fpr0
                LDA     #1
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_long_hi
                LDA     [_fcc_fpr0]
                LDX     #12
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _array_row_params_L4
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _array_row_params_L3
_array_row_params_L4
                INC     fails
_array_row_params_L3
                LDA     #0
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
kr1_FRAMESIZE   EQU     0
kr1_STKGUARD    EQU     0
                FGX2_EXPORT kr2
kr2            ENT
                PEI     _fcc_fb
                TSC
                DO      kr2_STKGUARD
                BCC     kr2_stkovf
                CMP     _fcc_stkfloor
                BCS     kr2_stkok
kr2_stkovf       JMP     _fcc_stkoflow
                FIN
kr2_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+kr2_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+kr2_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+kr2_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_img0
                DO      8+kr2_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+kr2_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+kr2_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_img1
                STA     _fcc_fpr0+2
                LDA     _fcc_img0
                STA     _fcc_fpr0
                LDA     #2
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     #3
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_long_hi
                LDA     [_fcc_fpr0]
                LDX     #24
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _array_row_params_L6
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _array_row_params_L5
_array_row_params_L6
                INC     fails
_array_row_params_L5
                LDA     _fcc_img1
                STA     _fcc_fpr0+2
                LDA     _fcc_img0
                STA     _fcc_fpr0
                LDA     #1
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_img0
                TAX
                CMP     #16
                BEQ     _array_row_params_L7
                INC     fails
_array_row_params_L7
                LDA     #0
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
kr2_FRAMESIZE   EQU     0
kr2_STKGUARD    EQU     0
                FGX2_EXPORT kr3
kr3            ENT
                PEI     _fcc_fb
                TSC
                DO      kr3_STKGUARD
                BCC     kr3_stkovf
                CMP     _fcc_stkfloor
                BCS     kr3_stkok
kr3_stkovf       JMP     _fcc_stkoflow
                FIN
kr3_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                DO      10+kr3_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+kr3_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+kr3_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                STA     _fcc_fpr0+2
                DO      8+kr3_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+kr3_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+kr3_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_fpr0
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_long_hi
                LDA     [_fcc_fpr0]
                LDX     #1
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _array_row_params_L9
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _array_row_params_L8
_array_row_params_L9
                INC     fails
_array_row_params_L8
                LDA     #2
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     #1
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_long_hi
                LDA     [_fcc_fpr0]
                LDX     #22
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _array_row_params_L11
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _array_row_params_L10
_array_row_params_L11
                INC     fails
_array_row_params_L10
                DO      6+kr3_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+kr3_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+kr3_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                TAX
                CMP     #7
                BNE     _array_row_params_L13
                DO      12+kr3_FRAMESIZE/256
                TSC
                CLC
                ADC     #12+kr3_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     12+kr3_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                FIN
                AND     #$00FF
                TAX
                CMP     #9
                BEQ     _array_row_params_L12
_array_row_params_L13
                INC     fails
_array_row_params_L12
                LDA     #0
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
kr3_FRAMESIZE   EQU     0
kr3_STKGUARD    EQU     0
                FGX2_EXPORT kr4
kr4            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #kr4_FRAMESIZE
                DO      kr4_STKGUARD
                BCC     kr4_stkovf
                CMP     _fcc_stkfloor
                BCS     kr4_stkok
kr4_stkovf       JMP     _fcc_stkoflow
                FIN
kr4_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      8+kr4_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+kr4_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+kr4_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_ptr+2
                DO      6+kr4_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+kr4_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+kr4_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                CLC
                ADC     #16
                DO      6+kr4_FRAMESIZE/256
                PHA
                TSC
                CLC
                ADC     #8+kr4_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                PLA
                STA     [_fcc_fp]
                ELSE
                STA     6+kr4_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                LDA     _fcc_fpr0+2
                STA     _fcc_img1
                LDA     _fcc_fpr0
                STA     _fcc_img0
                LDA     _fcc_img1
                STA     _fcc_ptr+2
                LDA     _fcc_img0
                PHA
                LDA     #2
                ASL
                ASL
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                STA     _fcc_long_b_lo
                LDA     _fcc_ptr
                INC
                INC
                STA     _fcc_ptr
                LDA     [_fcc_ptr]
                STA     _fcc_long_hi
                LDA     _fcc_long_b_lo
                LDX     #3
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _array_row_params_L15
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _array_row_params_L14
_array_row_params_L15
                INC     fails
_array_row_params_L14
                DO      8+kr4_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+kr4_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+kr4_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_fpr0+2
                DO      6+kr4_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+kr4_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+kr4_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_fpr0
                LDA     #0
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     #2
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_long_hi
                LDA     [_fcc_fpr0]
                LDX     #13
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _array_row_params_L17
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _array_row_params_L16
_array_row_params_L17
                INC     fails
_array_row_params_L16
                LDA     #0
                TAY
                TSC
                CLC
                ADC     #kr4_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
kr4_FRAMESIZE   EQU     4
kr4_STKGUARD    EQU     0
                FGX2_EXPORT kr5
kr5            ENT
                PEI     _fcc_fb
                TSC
                DO      kr5_STKGUARD
                BCC     kr5_stkovf
                CMP     _fcc_stkfloor
                BCS     kr5_stkok
kr5_stkovf       JMP     _fcc_stkoflow
                FIN
kr5_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+kr5_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+kr5_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+kr5_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_img0
                DO      8+kr5_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+kr5_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+kr5_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_img1
                STA     _fcc_fpr0+2
                LDA     _fcc_img0
                STA     _fcc_fpr0
                LDA     #2
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     #3
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                CMP     #24
                BEQ     _array_row_params_L18
                INC     fails
_array_row_params_L18
                LDA     #15
                CMP     #15
                BEQ     _array_row_params_L19
                INC     fails
_array_row_params_L19
                LDA     _fcc_img1
                STA     _fcc_fpr0+2
                LDA     _fcc_img0
                STA     _fcc_fpr0
                LDA     #2
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img1
                LDA     _fcc_fpr0
                STA     _fcc_img0
                LDA     _fcc_img1
                STA     _fcc_fpr0+2
                LDA     _fcc_img0
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                TAX
                CMP     #21
                BEQ     _array_row_params_L20
                INC     fails
_array_row_params_L20
                LDA     #0
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
kr5_FRAMESIZE   EQU     0
kr5_STKGUARD    EQU     0
                FGX2_EXPORT kr6
kr6            ENT
                PEI     _fcc_fb
                TSC
                DO      kr6_STKGUARD
                BCC     kr6_stkovf
                CMP     _fcc_stkfloor
                BCS     kr6_stkok
kr6_stkovf       JMP     _fcc_stkoflow
                FIN
kr6_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+kr6_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+kr6_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+kr6_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_img0
                DO      8+kr6_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+kr6_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+kr6_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_img1
                LDA     #1
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                CLC
                ADC     _fcc_img0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_img0
                CMP     #15
                BEQ     _array_row_params_L21
                INC     fails
_array_row_params_L21
                LDA     _fcc_img1
                STA     _fcc_fpr0+2
                LDA     _fcc_img0
                STA     _fcc_fpr0
                LDA     #1
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     #2
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                TAX
                CMP     #13
                BEQ     _array_row_params_L22
                INC     fails
_array_row_params_L22
                LDA     #0
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
kr6_FRAMESIZE   EQU     0
kr6_STKGUARD    EQU     0
                FGX2_EXPORT kr7
kr7            ENT
                PEI     _fcc_fb
                TSC
                DO      kr7_STKGUARD
                BCC     kr7_stkovf
                CMP     _fcc_stkfloor
                BCS     kr7_stkok
kr7_stkovf       JMP     _fcc_stkoflow
                FIN
kr7_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                DO      8+kr7_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+kr7_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+kr7_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_fpr0+2
                DO      6+kr7_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+kr7_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+kr7_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_fpr0
                LDA     #1
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     #1
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                LDX     #5
                STA     _fcc_tmp_b
                TXA
                CMP     _fcc_tmp_b
                BCC     _array_row_params_L23
                INC     fails
_array_row_params_L23
                LDA     #0
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
kr7_FRAMESIZE   EQU     0
kr7_STKGUARD    EQU     0
                FGX2_EXPORT kr8
kr8            ENT
                PEI     _fcc_fb
                TSC
                DO      kr8_STKGUARD
                BCC     kr8_stkovf
                CMP     _fcc_stkfloor
                BCS     kr8_stkok
kr8_stkovf       JMP     _fcc_stkoflow
                FIN
kr8_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+kr8_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+kr8_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+kr8_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_img0
                DO      8+kr8_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+kr8_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+kr8_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_img1
                STA     _fcc_fpr0+2
                LDA     _fcc_img0
                STA     _fcc_fpr0
                LDA     #1
                ASL
                INC
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDX     #2
                LDA     #4
                STA     _fcc_tmp_b
                TXA
                JSR     _fcc_mul16
                CLC
                ADC     #3
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                CMP     #123
                BEQ     _array_row_params_L24
                INC     fails
_array_row_params_L24
                LDA     _fcc_img1
                STA     _fcc_fpr0+2
                LDA     _fcc_img0
                STA     _fcc_fpr0
                LDA     #1
                ASL
                INC
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_img0
                CMP     #24
                BEQ     _array_row_params_L25
                INC     fails
_array_row_params_L25
                LDA     #8
                TAX
                CMP     #8
                BEQ     _array_row_params_L26
                INC     fails
_array_row_params_L26
                LDA     #0
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
kr8_FRAMESIZE   EQU     0
kr8_STKGUARD    EQU     0
                FGX2_EXPORT kr9
kr9            ENT
                PEI     _fcc_fb
                TSC
                DO      kr9_STKGUARD
                BCC     kr9_stkovf
                CMP     _fcc_stkfloor
                BCS     kr9_stkok
kr9_stkovf       JMP     _fcc_stkoflow
                FIN
kr9_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                DO      8+kr9_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+kr9_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+kr9_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_ptr+2
                DO      6+kr9_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+kr9_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+kr9_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                PHA
                LDA     #1
                ASL
                INC
                ASL
                ASL
                ASL
                ASL
                PHA
                LDA     #1
                ASL
                INC
                ASL
                ASL
                ASL
                CLC
                ADC     1,S
                STA     1,S
                LDA     #2
                ASL
                ASL
                ASL
                CLC
                ADC     1,S
                STA     1,S
                LDA     #3
                ASL
                CLC
                ADC     1,S
                STA     1,S
                PLA
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                CMP     #1123
                BEQ     _array_row_params_L27
                INC     fails
_array_row_params_L27
                DO      8+kr9_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+kr9_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+kr9_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_ptr+2
                DO      6+kr9_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+kr9_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+kr9_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                PHA
                LDA     #1
                ASL
                INC
                ASL
                ASL
                ASL
                ASL
                PHA
                LDA     #1
                ASL
                INC
                ASL
                ASL
                ASL
                CLC
                ADC     1,S
                STA     1,S
                LDA     #2
                ASL
                ASL
                ASL
                CLC
                ADC     1,S
                STA     1,S
                PLA
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     8+kr9_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA     [_fcc_fpr0]
                TAX
                CMP     #1120
                BNE     _array_row_params_L29
                DO      8+kr9_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+kr9_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+kr9_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_ptr+2
                DO      6+kr9_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+kr9_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+kr9_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                PHA
                LDA     #1
                ASL
                INC
                ASL
                ASL
                ASL
                ASL
                PHA
                LDA     #1
                ASL
                INC
                ASL
                ASL
                ASL
                CLC
                ADC     1,S
                STA     1,S
                PLA
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     8+kr9_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA     [_fcc_fpr0]
                TAX
                CMP     #1100
                BEQ     _array_row_params_L28
_array_row_params_L29
                INC     fails
_array_row_params_L28
                LDA     #0
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
kr9_FRAMESIZE   EQU     0
kr9_STKGUARD    EQU     0
                FGX2_EXPORT an1
an1            ENT
                PEI     _fcc_fb
                TSC
                DO      an1_STKGUARD
                BCC     an1_stkovf
                CMP     _fcc_stkfloor
                BCS     an1_stkok
an1_stkovf       JMP     _fcc_stkoflow
                FIN
an1_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                DO      8+an1_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+an1_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+an1_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_fpr0+2
                DO      6+an1_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+an1_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+an1_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_fpr0
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_long_hi
                LDA     [_fcc_fpr0]
                LDX     #1
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _array_row_params_L31
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _array_row_params_L30
_array_row_params_L31
                INC     fails
_array_row_params_L30
                LDA     #1
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     #1
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_long_hi
                LDA     [_fcc_fpr0]
                LDX     #12
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _array_row_params_L33
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _array_row_params_L32
_array_row_params_L33
                INC     fails
_array_row_params_L32
                LDA     #4
                TAX
                CMP     #4
                BEQ     _array_row_params_L34
                INC     fails
_array_row_params_L34
                LDA     #0
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
an1_FRAMESIZE   EQU     0
an1_STKGUARD    EQU     0
                FGX2_EXPORT an2
an2            ENT
                PEI     _fcc_fb
                TSC
                DO      an2_STKGUARD
                BCC     an2_stkovf
                CMP     _fcc_stkfloor
                BCS     an2_stkok
an2_stkovf       JMP     _fcc_stkoflow
                FIN
an2_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                DO      8+an2_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+an2_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+an2_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_img0
                DO      10+an2_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+an2_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+an2_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                STA     _fcc_img1
                STA     _fcc_fpr0+2
                LDA     _fcc_img0
                STA     _fcc_fpr0
                LDA     #1
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     #0
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_long_hi
                LDA     [_fcc_fpr0]
                LDX     #11
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _array_row_params_L36
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _array_row_params_L36
                DO      6+an2_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+an2_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+an2_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                TAX
                CMP     #7
                BEQ     _array_row_params_L35
_array_row_params_L36
                INC     fails
_array_row_params_L35
                LDA     _fcc_img1
                STA     _fcc_fpr0+2
                LDA     _fcc_img0
                CLC
                ADC     #16
                STA     _fcc_fpr0
                LDA     #5
                JSR     _fcc_long_from_int
                STA     [_fcc_fpr0]
                TAX
                LDA     _fcc_long_hi
                LDY     #2
                STA     [_fcc_fpr0],Y
                TXA
                LDA     #1
                ASL
                ASL
                ASL
                ASL
                PHA
                LDA     #0
                ASL
                ASL
                CLC
                ADC     1,S
                STA     1,S
                PLA
                TAX
                LDA:    g+2,X
                STA     _fcc_long_hi
                LDA:    g,X
                LDX     #5
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _array_row_params_L38
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _array_row_params_L37
_array_row_params_L38
                INC     fails
_array_row_params_L37
                LDA     _fcc_img1
                STA     _fcc_fpr0+2
                LDA     _fcc_img0
                CLC
                ADC     #16
                STA     _fcc_fpr0
                LDA     #11
                JSR     _fcc_long_from_int
                STA     [_fcc_fpr0]
                TAX
                LDA     _fcc_long_hi
                LDY     #2
                STA     [_fcc_fpr0],Y
                TXA
                LDA     #0
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
an2_FRAMESIZE   EQU     0
an2_STKGUARD    EQU     0
                FGX2_EXPORT an3
an3            ENT
                PEI     _fcc_fb
                TSC
                DO      an3_STKGUARD
                BCC     an3_stkovf
                CMP     _fcc_stkfloor
                BCS     an3_stkok
an3_stkovf       JMP     _fcc_stkoflow
                FIN
an3_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+an3_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+an3_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+an3_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_img0
                DO      8+an3_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+an3_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+an3_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_img1
                STA     _fcc_fpr0+2
                LDA     _fcc_img0
                STA     _fcc_fpr0
                LDA     #1
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     #3
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_long_hi
                LDA     [_fcc_fpr0]
                LDX     #14
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _array_row_params_L40
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _array_row_params_L40
                DO      10+an3_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+an3_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+an3_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                TAX
                CMP     #7
                BEQ     _array_row_params_L39
_array_row_params_L40
                LDA     fails
                CLC
                ADC     #1
                STA     fails
_array_row_params_L39
                LDA     #6
                JSR     _fcc_long_from_int
                STA     [_fcc_img0]
                TAX
                LDA     _fcc_long_hi
                LDY     #2
                STA     [_fcc_img0],Y
                TXA
                LDA     #0
                ASL
                ASL
                ASL
                ASL
                PHA
                LDA     #0
                ASL
                ASL
                CLC
                ADC     1,S
                STA     1,S
                PLA
                TAX
                LDA:    g+2,X
                STA     _fcc_long_hi
                LDA:    g,X
                LDX     #6
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _array_row_params_L42
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _array_row_params_L41
_array_row_params_L42
                INC     fails
_array_row_params_L41
                LDA     _fcc_img1
                STA     _fcc_fpr0+2
                LDA     _fcc_img0
                STA     _fcc_fpr0
                LDA     #0
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     #1
                JSR     _fcc_long_from_int
                STA     [_fcc_fpr0]
                TAX
                LDA     _fcc_long_hi
                LDY     #2
                STA     [_fcc_fpr0],Y
                TXA
                LDA     #0
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
an3_FRAMESIZE   EQU     0
an3_STKGUARD    EQU     0
                FGX2_EXPORT an4
an4            ENT
                PEI     _fcc_fb
                TSC
                DO      an4_STKGUARD
                BCC     an4_stkovf
                CMP     _fcc_stkfloor
                BCS     an4_stkok
an4_stkovf       JMP     _fcc_stkoflow
                FIN
an4_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+an4_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+an4_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+an4_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_img0
                DO      8+an4_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+an4_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+an4_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_img1
                LDA     #2
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_img0
                STA     _fcc_fpr0
                LDA     #1
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_img0
                STA     _fcc_fpr1
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                LSR
                LSR
                CMP     #4
                BEQ     _array_row_params_L43
                INC     fails
_array_row_params_L43
                LDA     _fcc_img1
                STA     _fcc_fpr0+2
                LDA     _fcc_img0
                STA     _fcc_fpr0
                LDA     #1
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     #1
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_img0
                TAX
                CMP     #32
                BEQ     _array_row_params_L44
                INC     fails
_array_row_params_L44
                LDA     #0
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
an4_FRAMESIZE   EQU     0
an4_STKGUARD    EQU     0
                FGX2_EXPORT an5
an5            ENT
                PEI     _fcc_fb
                TSC
                DO      an5_STKGUARD
                BCC     an5_stkovf
                CMP     _fcc_stkfloor
                BCS     an5_stkok
an5_stkovf       JMP     _fcc_stkoflow
                FIN
an5_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                DO      8+an5_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+an5_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+an5_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_fpr0+2
                DO      6+an5_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+an5_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+an5_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_fpr0
                LDA     #1
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     #1
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                PHA
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     #0
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                CMP     #100
                BEQ     _array_row_params_L45
                INC     fails
_array_row_params_L45
                DO      8+an5_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+an5_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+an5_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_fpr0+2
                DO      6+an5_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+an5_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+an5_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_fpr0
                LDA     #1
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     #0
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                PHA
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                TAX
                CMP     #99
                BEQ     _array_row_params_L46
                INC     fails
_array_row_params_L46
                LDA     #0
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
an5_FRAMESIZE   EQU     0
an5_STKGUARD    EQU     0
                FGX2_EXPORT an6
an6            ENT
                PEI     _fcc_fb
                TSC
                DO      an6_STKGUARD
                BCC     an6_stkovf
                CMP     _fcc_stkfloor
                BCS     an6_stkok
an6_stkovf       JMP     _fcc_stkoflow
                FIN
an6_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                DO      8+an6_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+an6_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+an6_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_fpr0+2
                DO      6+an6_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+an6_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+an6_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_fpr0
                LDA     #1
                ASL
                ASL
                ASL
                INC
                ASL
                CLC
                ADC     _fcc_fpr0
                CLC
                ADC     #12
                INC
                INC
                STA     _fcc_fpr0
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_long_hi
                LDA     [_fcc_fpr0]
                LDX     #14464
                STX     _fcc_long_b_lo
                LDX     #1
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _array_row_params_L48
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _array_row_params_L47
_array_row_params_L48
                INC     fails
_array_row_params_L47
                DO      8+an6_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+an6_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+an6_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_fpr0+2
                DO      6+an6_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+an6_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+an6_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_fpr0
                LDA     #1
                ASL
                ASL
                ASL
                INC
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                CMP     #6
                BEQ     _array_row_params_L49
                INC     fails
_array_row_params_L49
                LDA     #18
                TAX
                CMP     #18
                BEQ     _array_row_params_L50
                INC     fails
_array_row_params_L50
                LDA     #0
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
an6_FRAMESIZE   EQU     0
an6_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                PEI     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img18
                PEI     _fcc_img19
                PEI     _fcc_img20
                TSC
                SEC
                SBC     #main_FRAMESIZE-10
                DO      main_STKGUARD
                BCC     main_stkovf
                CMP     _fcc_stkfloor
                BCS     main_stkok
main_stkovf       JMP     _fcc_stkoflow
                FIN
main_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #0
                STA     _fcc_img18
_array_row_params_L51
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img18
                TAX
                SEC
                SBC     #3
                BVC     _array_row_params_L54
                EOR     #$8000
_array_row_params_L54
                BMI     *+5
                BRL     _array_row_params_L53
                LDA     #0
                STA     _fcc_img19
_array_row_params_L55
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img19
                TAX
                SEC
                SBC     #4
                BVC     _array_row_params_L58
                EOR     #$8000
_array_row_params_L58
                BMI     *+5
                BRL     _array_row_params_L57
                LDA     #g
                PHA
                LDA     _fcc_img18
                ASL
                ASL
                ASL
                ASL
                PHA
                LDA     _fcc_img19
                ASL
                ASL
                CLC
                ADC     1,S
                STA     1,S
                PLA
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     _fcc_img18
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_img19
                TAX
                CLC
                ADC     #1
                JSR     _fcc_long_from_int
                TAY
                LDA     1,S
                TAX
                TYA
                STA:    $0000,X
                LDA     _fcc_long_hi
                STA:    $0002,X
                PLA
                LDA     #names
                PHA
                LDA     _fcc_img18
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                PHA
                LDA     _fcc_img19
                CLC
                ADC     1,S
                STA     1,S
                PLA
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     _fcc_img18
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_img19
                CLC
                ADC     #1
                TAY
                LDA     1,S
                TAX
                TYA
                SEP     #$20
                MX      %10
                STA:    $0000,X
                REP     #$20
                MX      %00
                PLA
_array_row_params_L56
                INC     _fcc_img19
                BRL     _array_row_params_L55
_array_row_params_L57
_array_row_params_L52
                INC     _fcc_img18
                BRL     _array_row_params_L51
_array_row_params_L53
                LDA     #u
                PHA
                LDA     #1
                ASL
                ASL
                PHA
                LDA     #1
                ASL
                CLC
                ADC     1,S
                STA     1,S
                PLA
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #36864
                TAY
                LDA     1,S
                TAX
                TYA
                STA:    $0000,X
                PLA
                LDA     #0
                STA     _fcc_img18
_array_row_params_L59
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img18
                TAX
                SEC
                SBC     #2
                BVC     _array_row_params_L62
                EOR     #$8000
_array_row_params_L62
                BMI     *+5
                BRL     _array_row_params_L61
                LDA     #0
                STA     _fcc_img20
_array_row_params_L63
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img20
                TAX
                SEC
                SBC     #3
                BVC     _array_row_params_L66
                EOR     #$8000
_array_row_params_L66
                BMI     *+5
                BRL     _array_row_params_L65
                LDA     #0
                STA     _fcc_img19
_array_row_params_L67
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img19
                TAX
                SEC
                SBC     #4
                BVC     _array_row_params_L70
                EOR     #$8000
_array_row_params_L70
                BPL     _array_row_params_L69
                LDA     #cube
                PHA
                LDA     _fcc_img18
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                ASL
                PHA
                LDA     _fcc_img20
                ASL
                ASL
                ASL
                CLC
                ADC     1,S
                STA     1,S
                LDA     _fcc_img19
                ASL
                CLC
                ADC     1,S
                STA     1,S
                PLA
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     _fcc_img18
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                PHA
                LDA     _fcc_img20
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                CLC
                ADC     _fcc_img19
                TAY
                LDA     1,S
                TAX
                TYA
                STA:    $0000,X
                PLA
_array_row_params_L68
                INC     _fcc_img19
                BRL     _array_row_params_L67
_array_row_params_L69
_array_row_params_L64
                INC     _fcc_img20
                BRL     _array_row_params_L63
_array_row_params_L65
_array_row_params_L60
                INC     _fcc_img18
                BRL     _array_row_params_L59
_array_row_params_L61
                LDA     #0
                STA     _fcc_img18
_array_row_params_L71
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img18
                SEC
                SBC     #48
                BVC     _array_row_params_L74
                EOR     #$8000
_array_row_params_L74
                BMI     *+5
                BRL     _array_row_params_L73
                LDA     _fcc_img18
                ASL
                CLC
                ADC     #tess
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_img18
                LDX     #24
                STX     _fcc_tmp_b
                JSR     _fcc_divs16
                LDX     #1000
                STX     _fcc_tmp_b
                JSR     _fcc_mul16
                PHA
                LDX     _fcc_img18
                LDA     #12
                STA     _fcc_tmp_b
                TXA
                JSR     _fcc_divs16
                CMP     #$8000
                BCC     _array_row_params_L75
                EOR     #$FFFF
                INC
                AND     #1
                EOR     #$FFFF
                INC
                BRA     _array_row_params_L76
_array_row_params_L75
                AND     #1
_array_row_params_L76
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                PHA
                LDX     _fcc_img18
                LDA     #4
                STA     _fcc_tmp_b
                TXA
                JSR     _fcc_divs16
                LDX     #3
                STX     _fcc_tmp_b
                JSR     _fcc_mods16
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                PHA
                LDA     _fcc_img18
                CMP     #$8000
                BCC     _array_row_params_L77
                EOR     #$FFFF
                INC
                AND     #3
                EOR     #$FFFF
                INC
                BRA     _array_row_params_L78
_array_row_params_L77
                AND     #3
_array_row_params_L78
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     [_fcc_fpr0]
_array_row_params_L72
                INC     _fcc_img18
                BRL     _array_row_params_L71
_array_row_params_L73
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #sbuf
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0+2
                STA     _fcc_img17
                LDA     _fcc_fpr0
                STA     _fcc_img16
                LDA     _fcc_img17
                STA     _fcc_fpr0+2
                LDA     _fcc_img16
                CLC
                ADC     #18
                STA     _fcc_fpr0
                LDA     #6
                STA     [_fcc_fpr0]
                LDA     _fcc_img17
                STA     _fcc_fpr0+2
                LDA     _fcc_img16
                CLC
                ADC     #30
                INC
                INC
                STA     _fcc_fpr0
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$3880
                STA     [_fcc_fpr0]
                TAX
                LDA     _fcc_long_hi
                LDY     #2
                STA     [_fcc_fpr0],Y
                TXA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #g
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL kr1
                PLY
                PLY
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #g
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL kr2
                PLY
                PLY
                LDA     #9
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #g
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     #7
                PHA
                FGX2_FARCALL kr3
                PLY
                PLY
                PLY
                PLY
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #g
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL kr4
                PLY
                PLY
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #names
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL kr5
                PLY
                PLY
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #names
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL kr6
                PLY
                PLY
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #u
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL kr7
                PLY
                PLY
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #cube
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL kr8
                PLY
                PLY
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #tess
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL kr9
                PLY
                PLY
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #g
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL an1
                PLY
                PLY
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #g
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     #7
                PHA
                FGX2_FARCALL an2
                PLY
                PLY
                PLY
                LDA     #7
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #g
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL an3
                PLY
                PLY
                PLY
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #g
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL an4
                PLY
                PLY
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #w
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL an5
                PLY
                PLY
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #sbuf
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL an6
                PLY
                PLY
                LDA     fails
                BEQ     _array_row_params_L79
                LDA     fails
                BRA     _array_row_params_L80
_array_row_params_L79
                LDA     #42
_array_row_params_L80
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-10
                TCS
                PLA
                STA     _fcc_img20
                PLA
                STA     _fcc_img19
                PLA
                STA     _fcc_img18
                PLA
                STA     _fcc_img17
                PLA
                STA     _fcc_img16
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     20
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 32
