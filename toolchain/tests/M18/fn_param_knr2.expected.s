                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from fn_param_knr2.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
main_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #0
                STA     _fcc_fpr0
                STZ     _fcc_fpr0+2
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_fn_param_knr2_S1
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_fn_param_knr2_S0
                PEI     _fcc_fpr0+2
                PHA
                LDA     _fn_param_knr2_FA0+2
                STA     _fcc_fpr0+2
                LDA     _fn_param_knr2_FA0
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL call
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_EXPORT use
use            ENT
                PEI     _fcc_fb
                TSC
use_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     6+use_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                PHA
                LDA     12+use_FRAMESIZE,S   ; fccstk d=2 b=10 fs
                STA     _fcc_ptr+2
                LDA     10+use_FRAMESIZE,S   ; fccstk d=2 b=8 fs
                PHA
                LDA     #0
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
                SBC     #97
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                PHA
                LDA     12+use_FRAMESIZE,S   ; fccstk d=2 b=10 fs
                STA     _fcc_ptr+2
                LDA     10+use_FRAMESIZE,S   ; fccstk d=2 b=8 fs
                PHA
                LDA     #4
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
                SBC     #97
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
use_FRAMESIZE   EQU     0
use_STKGUARD    EQU     0
                FGX2_EXPORT call
call            ENT
                PEI     _fcc_img16
                TSC
                SEC
                SBC     #call_FRAMESIZE-2
                BCC     call_stkovf
                CMP     _fcc_stkfloor
                BCS     call_stkok
call_stkovf       JMP     _fcc_stkoflow
call_stkok        TCS
                LDA     #0
                STA     _fcc_img16
                STZ     _fcc_ptr+2
                TSC
                CLC
                ADC     #8+call_FRAMESIZE
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0+2
                STA     3,S   ; fccstk d=0 b=3
                LDA     _fcc_fpr0
                STA     1,S   ; fccstk d=0 b=1
_fn_param_knr2_L1
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_ptr+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_tmp_b
                CLC
                ADC     #4
                STA     1,S   ; fccstk d=0 b=1
                LDA     _fcc_tmp_b
                STA     _fcc_ptr
                LDA     [_fcc_ptr]
                PHA
                SEP     #$20
                MX      %10
                LDY     #2
                LDA     [_fcc_ptr],Y
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
                PLA
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BEQ     _fn_param_knr2_L3
_fn_param_knr2_L2
                INC     _fcc_img16
                BRA     _fn_param_knr2_L1
_fn_param_knr2_L3
                LDA     6+call_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_fpr0+2
                LDA     4+call_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                PEI     _fcc_fpr0+2
                PHA
                STZ     _fcc_ptr+2
                TSC
                CLC
                ADC     #12+call_FRAMESIZE
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     _fcc_img16
                PHA
                LDA     7,S
                STA     _fcc_fpr0
                LDA     9,S
                STA     _fcc_fpr0+2
                PHK
                PEA     _fn_param_knr2_L4-1
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                PHA
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                DEC
                PHA
                RTL
_fn_param_knr2_L4
                TAY
                TSC
                CLC
                ADC     #10
                TCS
                TYA
                TAY
                TSC
                CLC
                ADC     #call_FRAMESIZE-2
                TCS
                PLA
                STA     _fcc_img16
                TYA
                RTL
call_FRAMESIZE   EQU     8
call_STKGUARD    EQU     1
                FGX2_RELOC_COUNT 5
