                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from array_param.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT _array_param_sum
_array_param_sum            ENT
_array_param_sum_stkok
                LDA     6+_array_param_sum_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_ptr+2
                LDA     4+_array_param_sum_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                PHA
                LDA     #0
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                PHA
                LDA     8+_array_param_sum_FRAMESIZE,S   ; fccstk d=2 b=6 fs
                STA     _fcc_ptr+2
                LDA     6+_array_param_sum_FRAMESIZE,S   ; fccstk d=2 b=4 fs
                PHA
                LDA     #2
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                RTL
_array_param_sum_FRAMESIZE   EQU     0
_array_param_sum_STKGUARD    EQU     0
                FGX2_EXPORT _array_param_pick
_array_param_pick            ENT
_array_param_pick_stkok
                LDA     6+_array_param_pick_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_ptr+2
                LDA     4+_array_param_pick_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                PHA
                LDA     10+_array_param_pick_FRAMESIZE,S   ; fccstk d=2 b=8 fs
                ASL
                ASL
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDY     #2
                LDA     [_fcc_ptr],Y
                AND     #$00FF
                STA     _fcc_fpr0+2
                LDA     [_fcc_ptr]
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                SEC
                SBC     #48
                RTL
_array_param_pick_FRAMESIZE   EQU     0
_array_param_pick_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
main_stkok
                LDA     #20
                STA     arr+0
                LDA     #15
                STA     arr+2
                LDA     #strs
                PHA
                LDA     #0
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_array_param_S0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_ptr+2
                LDA     _fcc_fpr0
                TAY
                LDA     1,S
                TAX
                TYA
                STA:    $0000,X
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA:    $0002,X
                REP     #$20
                MX      %00
                PLA
                LDA     #strs
                PHA
                LDA     #4
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_array_param_S1
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_ptr+2
                LDA     _fcc_fpr0
                TAY
                LDA     1,S
                TAX
                TYA
                STA:    $0000,X
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA:    $0002,X
                REP     #$20
                MX      %00
                PLA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #arr
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _array_param_sum
                PLY
                PLY
                PHA
                LDA     #0
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #strs
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _array_param_pick
                PLY
                PLY
                PLY
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 6
