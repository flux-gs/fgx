                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from signal_in_loop.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT on_alarm
on_alarm            ENT
                PEI     _fcc_fb
                TSC
                DO      on_alarm_STKGUARD
                BCC     on_alarm_stkovf
                CMP     _fcc_stkfloor
                BCS     on_alarm_stkok
on_alarm_stkovf       JMP     _fcc_stkoflow
                FIN
on_alarm_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     op+2
                STA     _fcc_fpr0+2
                LDA     op
                STA     _fcc_fpr0
                LDA     oq+2
                STA     _fcc_fpr1+2
                LDA     oq
                STA     _fcc_fpr1
                LDA     [_fcc_fpr1]
                PHA
                DO      8+on_alarm_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+on_alarm_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+on_alarm_FRAMESIZE,S   ; fccstk d=2 b=6 fs
                FIN
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                LDY     #2
                STA     [_fcc_fpr0],Y
                LDA     oq+2
                STA     _fcc_fpr0+2
                LDA     oq
                CLC
                ADC     #6
                STA     _fcc_fpr0
                LDA     #1
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     op+2
                STA     _fcc_fpr1+2
                LDA     op
                CLC
                ADC     #6
                STA     _fcc_fpr1
                LDA     #2
                ASL
                CLC
                ADC     _fcc_fpr1
                STA     _fcc_fpr1
                LDA     [_fcc_fpr1]
                PHA
                LDA     op+2
                STA     _fcc_fpr1+2
                LDA     op
                STA     _fcc_fpr1
                LDY     #2
                LDA     [_fcc_fpr1],Y
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     [_fcc_fpr0]
                LDA     taken
                INC
                STA     taken
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
on_alarm_FRAMESIZE   EQU     0
on_alarm_STKGUARD    EQU     0
                FGX2_EXPORT spin
spin            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #spin_FRAMESIZE
                DO      spin_STKGUARD
                BCC     spin_stkovf
                CMP     _fcc_stkfloor
                BCS     spin_stkok
spin_stkovf       JMP     _fcc_stkoflow
                FIN
spin_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     g
                STA     _fcc_img1
                LDA     #0
                STA     _fcc_img0
                STA     _fcc_img2
                LDA     _fcc_img1
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     #sa
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #4
                STA     [_fcc_fpr0]
_signal_in_loop_L0
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img0
                TAX
                CMP     #200
                BCS     _signal_in_loop_L1
                LDA     _fcc_img1
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     #sa
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDY     #2
                LDA     [_fcc_fpr0],Y
                INC
                LDY     #2
                STA     [_fcc_fpr0],Y
                INC     _fcc_img2
                LDA     taken
                CMP     #0
                BEQ     _signal_in_loop_L2
                INC     _fcc_img0
_signal_in_loop_L2
                BRA     _signal_in_loop_L0
_signal_in_loop_L1
                LDA     _fcc_img1
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     #sa
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     [_fcc_fpr0]
                TAX
                CMP     #4
                BEQ     _signal_in_loop_L3
                LDA     #3
                TAY
                TSC
                CLC
                ADC     #spin_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_signal_in_loop_L3
                LDY     #2
                LDA     [_fcc_fpr0],Y
                TAX
                LDA     _fcc_img2
                STA     _fcc_tmp_b
                TXA
                CMP     _fcc_tmp_b
                BEQ     _signal_in_loop_L4
                LDA     #4
                TAY
                TSC
                CLC
                ADC     #spin_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_signal_in_loop_L4
                LDA     #42
                TAY
                TSC
                CLC
                ADC     #spin_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
spin_FRAMESIZE   EQU     6
spin_STKGUARD    EQU     0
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
                LDA     _signal_in_loop_FA6+2
                STA     _fcc_fpr0+2
                LDA     _signal_in_loop_FA6
                PEI     _fcc_fpr0+2
                PHA
                LDA     #14
                PHA
                FGX2_FARCALL signal
                PLY
                PLY
                PLY
                CMP     #$FFFF
                BNE     _signal_in_loop_L5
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
_signal_in_loop_L5
                LDA     #1
                PHA
                FGX2_FARCALL alarm
                PLY
                FGX2_FARCALL spin
                STA     1,S   ; fccstk d=0 b=1
                LDA     taken
                TAX
                CMP     #1
                BEQ     _signal_in_loop_L7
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
_signal_in_loop_L7
                LDA     1,S   ; fccstk d=0 b=1
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     2
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 7
