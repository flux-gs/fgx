                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from signal_in_loop.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT on_alarm
on_alarm            ENT
on_alarm_stkok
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
                LDA     6+on_alarm_FRAMESIZE,S   ; fccstk d=2 b=4 fs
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
                INC
                INC
                STA     _fcc_fpr0
                LDA     op+2
                STA     _fcc_fpr1+2
                LDA     op
                CLC
                ADC     #6
                CLC
                ADC     #4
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
                RTL
on_alarm_FRAMESIZE   EQU     0
on_alarm_STKGUARD    EQU     0
                FGX2_EXPORT spin
spin            ENT
                TSC
                SEC
                SBC     #spin_FRAMESIZE
spin_stkok        TCS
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
                CMP     #4
                BEQ     _signal_in_loop_L3
                LDA     #3
                TAY
                TSC
                CLC
                ADC     #spin_FRAMESIZE
                TCS
                TYA
                RTL
_signal_in_loop_L3
                LDY     #2
                LDA     [_fcc_fpr0],Y
                CMP     _fcc_img2
                BEQ     _signal_in_loop_L4
                LDA     #4
                TAY
                TSC
                CLC
                ADC     #spin_FRAMESIZE
                TCS
                TYA
                RTL
_signal_in_loop_L4
                LDA     #42
                TAY
                TSC
                CLC
                ADC     #spin_FRAMESIZE
                TCS
                TYA
                RTL
spin_FRAMESIZE   EQU     6
spin_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PHA
main_stkok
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
                PLX
                RTL
_signal_in_loop_L5
                LDA     #1
                PHA
                FGX2_FARCALL alarm
                PLY
                FGX2_FARCALL spin
                STA     1,S   ; fccstk d=0 b=1
                LDA     taken
                CMP     #1
                BEQ     _signal_in_loop_L7
                LDA     #2
                PLX
                RTL
_signal_in_loop_L7
                LDA     1,S   ; fccstk d=0 b=1
                PLX
                RTL
main_FRAMESIZE   EQU     2
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 7
