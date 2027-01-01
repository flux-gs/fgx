                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from signal_loop_vars.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT on_alarm
on_alarm            ENT
                TSC
                SEC
                SBC     #on_alarm_FRAMESIZE
on_alarm_stkok        TCS
                LDA     4+on_alarm_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_img1
                STA     _fcc_img2
                STA     _fcc_img3
                STA     _fcc_img4
                STA     _fcc_img5
                STA     _fcc_img6
                STA     _fcc_img7
                STA     _fcc_img8
                LDA     4+on_alarm_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_img15
                STA     _fcc_img9
                STA     _fcc_img10
                STA     _fcc_img11
                STA     _fcc_img12
                STA     _fcc_img13
                STA     _fcc_img14
                LDA     #0
                STA     _fcc_img0
_signal_loop_vars_L0
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img0
                SEC
                SBC     #16
                BVC     _signal_loop_vars_L3
                EOR     #$8000
_signal_loop_vars_L3
                BMI     *+5
                BRL     _signal_loop_vars_L2
                LDA     _fcc_img8
                CLC
                ADC     _fcc_img0
                STA     _fcc_img8
                LDA     _fcc_img7
                EOR     _fcc_img8
                STA     _fcc_img7
                LDA     _fcc_img6
                CLC
                ADC     _fcc_img7
                STA     _fcc_img6
                LDA     _fcc_img5
                EOR     _fcc_img6
                STA     _fcc_img5
                LDA     _fcc_img4
                CLC
                ADC     _fcc_img5
                STA     _fcc_img4
                LDA     _fcc_img3
                EOR     _fcc_img4
                STA     _fcc_img3
                LDA     _fcc_img2
                CLC
                ADC     _fcc_img3
                STA     _fcc_img2
                LDA     _fcc_img1
                EOR     _fcc_img2
                STA     _fcc_img1
                LDA     _fcc_img14
                CLC
                ADC     _fcc_img1
                STA     _fcc_img14
                LDA     _fcc_img13
                EOR     _fcc_img14
                STA     _fcc_img13
                LDA     _fcc_img12
                CLC
                ADC     _fcc_img13
                STA     _fcc_img12
                LDA     _fcc_img11
                EOR     _fcc_img12
                STA     _fcc_img11
                LDA     _fcc_img10
                CLC
                ADC     _fcc_img11
                STA     _fcc_img10
                LDA     _fcc_img9
                EOR     _fcc_img10
                STA     _fcc_img9
                LDA     _fcc_img15
                CLC
                ADC     _fcc_img9
                STA     _fcc_img15
                LDA     #out
                PHA
                LDA     _fcc_img0
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     _fcc_img8
                CLC
                ADC     _fcc_img7
                CLC
                ADC     _fcc_img6
                CLC
                ADC     _fcc_img5
                CLC
                ADC     _fcc_img4
                CLC
                ADC     _fcc_img3
                CLC
                ADC     _fcc_img2
                CLC
                ADC     _fcc_img1
                CLC
                ADC     _fcc_img14
                CLC
                ADC     _fcc_img13
                CLC
                ADC     _fcc_img12
                CLC
                ADC     _fcc_img11
                CLC
                ADC     _fcc_img10
                CLC
                ADC     _fcc_img9
                CLC
                ADC     _fcc_img15
                TAY
                LDA     1,S
                TAX
                TYA
                STA:    $0000,X
                PLA
_signal_loop_vars_L1
                INC     _fcc_img0
                BRL     _signal_loop_vars_L0
_signal_loop_vars_L2
                LDA     taken
                INC
                STA     taken
                TAY
                TSC
                CLC
                ADC     #on_alarm_FRAMESIZE
                TCS
                TYA
                RTL
on_alarm_FRAMESIZE   EQU     32
on_alarm_STKGUARD    EQU     0
                FGX2_EXPORT on_second
on_second            ENT
                PEI     _fcc_img16
                PEI     _fcc_img17
                PHA
                PHA
on_second_stkok
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #out
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0+2
                STA     _fcc_img17
                LDA     _fcc_fpr0
                STA     _fcc_img16
                LDA     4+on_second_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_img0
_signal_loop_vars_L4
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     #out+32
                STA     _fcc_fpr1
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     _fcc_img16
                CMP     _fcc_fpr1
                SEP     #$20
                MX      %10
                LDA     _fcc_img17
                SBC     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BCS     _signal_loop_vars_L6
                LDA     total+2
                STA     _fcc_long_hi
                LDA     total
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     [_fcc_img16]
                JSR     _fcc_long_from_int
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     _fcc_img0
                JSR     _fcc_long_from_int
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_mul
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     total
                TAY
                LDA     _fcc_long_hi
                STA     total+2
                TYA
_signal_loop_vars_L5
                LDA     _fcc_img17
                STA     _fcc_ptr+2
                LDA     _fcc_img16
                INC
                INC
                STA     _fcc_img16
                BRA     _signal_loop_vars_L4
_signal_loop_vars_L6
                LDA     _fcc_img0
                STA     4+on_second_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                LDA     total+2
                STA     _fcc_long_hi
                LDA     total
                JSR     _fcc_ltof
                STA     ratio
                TAY
                LDA     _fcc_long_hi
                STA     ratio+2
                TYA
                LDA     ratio+2
                STA     _fcc_long_hi
                LDA     ratio
                FGX2_FARCALL _fcc_dfromf
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #16392
                STA     _fcc_q3
                STZ     _fcc_q2
                STZ     _fcc_long_hi
                STZ     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                LDX     _fcc_q2
                STX     _fcc_qb2
                LDX     _fcc_q3
                STX     _fcc_qb3
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_ddiv
                FGX2_FARCALL _fcc_dtof
                STA     ratio
                TAY
                LDA     _fcc_long_hi
                STA     ratio+2
                TYA
                LDA     taken
                INC
                STA     taken
                PLX
                PLX
                PLX
                STX     _fcc_img17
                PLX
                STX     _fcc_img16
                RTL
on_second_FRAMESIZE   EQU     8
on_second_STKGUARD    EQU     0
                FGX2_EXPORT spin
spin            ENT
                TSC
                SEC
                SBC     #spin_FRAMESIZE
spin_stkok        TCS
                LDA     start
                STA     _fcc_img2
                STA     _fcc_img3
                STA     _fcc_img4
                STA     _fcc_img5
                STA     _fcc_img6
                STA     _fcc_img7
                STA     _fcc_img8
                STA     _fcc_img0
                LDA     start
                STA     _fcc_img9
                STA     _fcc_img10
                STA     _fcc_img11
                STA     _fcc_img12
                STA     _fcc_img13
                STA     _fcc_img14
                STA     _fcc_img15
                LDA     #0
                STA     _fcc_img1
_signal_loop_vars_L7
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img1
                SEC
                SBC     #200
                BVC     _signal_loop_vars_L9
                EOR     #$8000
_signal_loop_vars_L9
                BPL     _signal_loop_vars_L8
                INC     _fcc_img0
                INC     _fcc_img8
                INC     _fcc_img7
                INC     _fcc_img6
                INC     _fcc_img5
                INC     _fcc_img4
                INC     _fcc_img3
                INC     _fcc_img2
                INC     _fcc_img15
                INC     _fcc_img14
                INC     _fcc_img13
                INC     _fcc_img12
                INC     _fcc_img11
                INC     _fcc_img10
                INC     _fcc_img9
                LDA     taken
                BEQ     _signal_loop_vars_L10
                INC     _fcc_img1
_signal_loop_vars_L10
                BRA     _signal_loop_vars_L7
_signal_loop_vars_L8
                LDA     _fcc_img8
                CMP     _fcc_img0
                BNE     _signal_loop_vars_L12
                LDA     _fcc_img7
                CMP     _fcc_img0
                BNE     _signal_loop_vars_L12
                LDA     _fcc_img6
                CMP     _fcc_img0
                BNE     _signal_loop_vars_L12
                LDA     _fcc_img5
                CMP     _fcc_img0
                BEQ     _signal_loop_vars_L11
_signal_loop_vars_L12
                LDA     #3
                TAY
                TSC
                CLC
                ADC     #spin_FRAMESIZE
                TCS
                TYA
                RTL
_signal_loop_vars_L11
                LDA     _fcc_img4
                CMP     _fcc_img0
                BNE     _signal_loop_vars_L14
                LDA     _fcc_img3
                CMP     _fcc_img0
                BNE     _signal_loop_vars_L14
                LDA     _fcc_img2
                CMP     _fcc_img0
                BNE     _signal_loop_vars_L14
                LDA     _fcc_img15
                CMP     _fcc_img0
                BEQ     _signal_loop_vars_L13
_signal_loop_vars_L14
                LDA     #4
                TAY
                TSC
                CLC
                ADC     #spin_FRAMESIZE
                TCS
                TYA
                RTL
_signal_loop_vars_L13
                LDA     _fcc_img14
                CMP     _fcc_img0
                BNE     _signal_loop_vars_L16
                LDA     _fcc_img13
                CMP     _fcc_img0
                BNE     _signal_loop_vars_L16
                LDA     _fcc_img12
                CMP     _fcc_img0
                BNE     _signal_loop_vars_L16
                LDA     _fcc_img11
                CMP     _fcc_img0
                BEQ     _signal_loop_vars_L15
_signal_loop_vars_L16
                LDA     #5
                TAY
                TSC
                CLC
                ADC     #spin_FRAMESIZE
                TCS
                TYA
                RTL
_signal_loop_vars_L15
                LDA     _fcc_img10
                CMP     _fcc_img0
                BNE     _signal_loop_vars_L18
                LDA     _fcc_img9
                CMP     _fcc_img0
                BEQ     _signal_loop_vars_L17
_signal_loop_vars_L18
                LDA     #6
                TAY
                TSC
                CLC
                ADC     #spin_FRAMESIZE
                TCS
                TYA
                RTL
_signal_loop_vars_L17
                LDA     #42
                TAY
                TSC
                CLC
                ADC     #spin_FRAMESIZE
                TCS
                TYA
                RTL
spin_FRAMESIZE   EQU     32
spin_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PHA
main_stkok
                LDA     _signal_loop_vars_FA20+2
                STA     _fcc_fpr0+2
                LDA     _signal_loop_vars_FA20
                PEI     _fcc_fpr0+2
                PHA
                PEA     14
                FGX2_FARCALL signal
                PLY
                PLY
                PLY
                CMP     #$FFFF
                BNE     _signal_loop_vars_L19
                LDA     #1
                PLX
                RTL
_signal_loop_vars_L19
                PEA     1
                FGX2_FARCALL alarm
                PLY
                FGX2_FARCALL spin
                STA     1,S   ; fccstk d=0 b=1
                CMP     #42
                BEQ     _signal_loop_vars_L21
                LDA     1,S   ; fccstk d=0 b=1
                PLX
                RTL
_signal_loop_vars_L21
                LDA     taken
                CMP     #1
                BEQ     _signal_loop_vars_L22
                LDA     #2
                PLX
                RTL
_signal_loop_vars_L22
                LDA     _signal_loop_vars_FA23+2
                STA     _fcc_fpr0+2
                LDA     _signal_loop_vars_FA23
                PEI     _fcc_fpr0+2
                PHA
                PEA     14
                FGX2_FARCALL signal
                PLY
                PLY
                PLY
                STZ     taken
                PEA     1
                FGX2_FARCALL alarm
                PLY
                FGX2_FARCALL spin
                STA     1,S   ; fccstk d=0 b=1
                LDA     taken
                CMP     #1
                BEQ     _signal_loop_vars_L24
                LDA     #7
                PLX
                RTL
_signal_loop_vars_L24
                LDA     total+2
                STA     _fcc_long_hi
                LDA     total
                LDX     #0
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _signal_loop_vars_L27
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _signal_loop_vars_L26
_signal_loop_vars_L27
                LDA     ratio+2
                STA     _fcc_long_hi
                LDA     ratio
                FGX2_FARCALL _fcc_dfromf
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                STZ     _fcc_q3
                STZ     _fcc_q2
                STZ     _fcc_long_hi
                STZ     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                LDX     _fcc_q2
                STX     _fcc_qb2
                LDX     _fcc_q3
                STX     _fcc_qb3
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_dcmp
                BEQ     _signal_loop_vars_L28
                LDA     #0
                BRA     _signal_loop_vars_L29
_signal_loop_vars_L28
                LDA     #1
_signal_loop_vars_L29
                CMP     #0
                BEQ     _signal_loop_vars_L25
_signal_loop_vars_L26
                LDA     #8
                PLX
                RTL
_signal_loop_vars_L25
                LDA     1,S   ; fccstk d=0 b=1
                PLX
                RTL
main_FRAMESIZE   EQU     2
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 16
