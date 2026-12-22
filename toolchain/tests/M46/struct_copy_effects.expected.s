                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from struct_copy_effects.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT one
one            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #one_FRAMESIZE
                DO      one_STKGUARD
                BCC     one_stkovf
                CMP     _fcc_stkfloor
                BCS     one_stkok
one_stkovf       JMP     _fcc_stkoflow
                FIN
one_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      8+one_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+one_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+one_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_fpr0+2
                DO      6+one_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+one_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+one_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_fpr0
                DO      10+one_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+one_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+one_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                STA     _fcc_tmp_b
                DEC
                DO      10+one_FRAMESIZE/256
                PHA
                TSC
                CLC
                ADC     #12+one_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                PLA
                STA     [_fcc_fp]
                ELSE
                STA     10+one_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                LDA     _fcc_tmp_b
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                DO      8+one_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+one_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+one_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_fpr1+2
                DO      6+one_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+one_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+one_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_fpr1
                DO      12+one_FRAMESIZE/256
                TSC
                CLC
                ADC     #12+one_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     12+one_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                FIN
                DEC
                DO      12+one_FRAMESIZE/256
                PHA
                TSC
                CLC
                ADC     #14+one_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                PLA
                STA     [_fcc_fp]
                ELSE
                STA     12+one_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                FIN
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_fpr1
                STA     _fcc_fpr1
                LDY     #6
_struct_copy_effects_L0
                LDA     [_fcc_fpr1],Y
                STA     [_fcc_fpr0],Y
                DEY
                DEY
                BPL     _struct_copy_effects_L0
                DO      10+one_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+one_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+one_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                TAX
                DO      12+one_FRAMESIZE/256
                TSC
                CLC
                ADC     #12+one_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     12+one_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                FIN
                STA     _fcc_tmp_b
                TXA
                CLC
                ADC     _fcc_tmp_b
                TAY
                TSC
                CLC
                ADC     #one_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
one_FRAMESIZE   EQU     0
one_STKGUARD    EQU     0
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
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #v
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0+2
                STA     3,S   ; fccstk d=0 b=3
                LDA     _fcc_fpr0
                STA     1,S   ; fccstk d=0 b=1
                LDA     #2
                STA     13,S   ; fccstk d=0 b=13
                LDA     #4
                STA     15,S   ; fccstk d=0 b=15
                LDA     #0
                STA     17,S   ; fccstk d=0 b=17
                LDA     #4
                PHA
                LDA     #1
                PHA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #v
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL one
                PLY
                PLY
                PLY
                PLY
                TAX
                CMP     #3
                BNE     _struct_copy_effects_L1
                LDA     #1
                ASL
                ASL
                ASL
                CLC
                ADC     #v
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     [_fcc_fpr0]
                TAX
                CMP     #13
                BNE     _struct_copy_effects_L1
                LDA     #1
                ASL
                ASL
                ASL
                CLC
                ADC     #v
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDY     #6
                LDA     [_fcc_fpr0],Y
                TAX
                CMP     #16
                BNE     _struct_copy_effects_L1
                LDA     17,S   ; fccstk d=0 b=17
                TAX
                CLC
                ADC     #10
                STA     17,S   ; fccstk d=0 b=17
_struct_copy_effects_L1
                LDA     13,S   ; fccstk d=0 b=13
                STA     _fcc_tmp_b
                DEC
                STA     13,S   ; fccstk d=0 b=13
                LDA     _fcc_tmp_b
                ASL
                ASL
                ASL
                CLC
                ADC     #v
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     15,S   ; fccstk d=0 b=15
                DEC
                STA     15,S   ; fccstk d=0 b=15
                ASL
                ASL
                ASL
                CLC
                ADC     #v
                STA     _fcc_fpr1
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr1+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr1
                LDY     #6
_struct_copy_effects_L2
                LDA     [_fcc_fpr1],Y
                STA     [_fcc_fpr0],Y
                DEY
                DEY
                BPL     _struct_copy_effects_L2
                LDA     13,S   ; fccstk d=0 b=13
                TAX
                CMP     #1
                BNE     _struct_copy_effects_L3
                LDA     15,S   ; fccstk d=0 b=15
                TAX
                CMP     #3
                BNE     _struct_copy_effects_L3
                LDA     #2
                ASL
                ASL
                ASL
                CLC
                ADC     #v
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDY     #4
                LDA     [_fcc_fpr0],Y
                TAX
                CMP     #15
                BNE     _struct_copy_effects_L3
                LDA     17,S   ; fccstk d=0 b=17
                TAX
                CLC
                ADC     #10
                STA     17,S   ; fccstk d=0 b=17
_struct_copy_effects_L3
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                CLC
                ADC     #4
                STA     _fcc_fpr0
                JSR     _fcc_bank_from_carrier
                STA     _fcc_fpr0+2
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_ptr+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr1
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr1+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr1
                CLC
                ADC     #8
                STA     1,S   ; fccstk d=0 b=1
                LDY     #6
_struct_copy_effects_L4
                LDA     [_fcc_fpr1],Y
                STA     [_fcc_fpr0],Y
                DEY
                DEY
                BPL     _struct_copy_effects_L4
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                LDA     #1
                ASL
                ASL
                ASL
                CLC
                ADC     #v
                STA     _fcc_fpr1
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr1+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BNE     _struct_copy_effects_L5
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BNE     _struct_copy_effects_L5
                LDA     5,S   ; fccstk d=0 b=5
                TAX
                CMP     #1
                BNE     _struct_copy_effects_L5
                LDA     17,S   ; fccstk d=0 b=17
                TAX
                CLC
                ADC     #10
                STA     17,S   ; fccstk d=0 b=17
_struct_copy_effects_L5
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_ptr+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                CLC
                ADC     #8
                STA     1,S   ; fccstk d=0 b=1
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                CLC
                ADC     #4
                STA     _fcc_fpr1
                JSR     _fcc_bank_from_carrier
                STA     _fcc_fpr1+2
                LDA     _fcc_fpr1
                LDY     #6
_struct_copy_effects_L6
                LDA     [_fcc_fpr1],Y
                STA     [_fcc_fpr0],Y
                DEY
                DEY
                BPL     _struct_copy_effects_L6
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                LDA     #2
                ASL
                ASL
                ASL
                CLC
                ADC     #v
                STA     _fcc_fpr1
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr1+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BNE     _struct_copy_effects_L7
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BNE     _struct_copy_effects_L7
                LDA     #1
                ASL
                ASL
                ASL
                CLC
                ADC     #v
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDY     #2
                LDA     [_fcc_fpr0],Y
                TAX
                CMP     #2
                BNE     _struct_copy_effects_L7
                LDA     17,S   ; fccstk d=0 b=17
                TAX
                CLC
                ADC     #10
                STA     17,S   ; fccstk d=0 b=17
_struct_copy_effects_L7
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                CLC
                ADC     #4
                STA     _fcc_fpr0
                JSR     _fcc_bank_from_carrier
                STA     _fcc_fpr0+2
                LDA     15,S   ; fccstk d=0 b=15
                STA     _fcc_tmp_b
                INC
                STA     15,S   ; fccstk d=0 b=15
                LDA     _fcc_tmp_b
                ASL
                ASL
                ASL
                CLC
                ADC     #v
                STA     _fcc_fpr1
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr1+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr1
                LDY     #6
_struct_copy_effects_L8
                LDA     [_fcc_fpr1],Y
                STA     [_fcc_fpr0],Y
                DEY
                DEY
                BPL     _struct_copy_effects_L8
                LDA     15,S   ; fccstk d=0 b=15
                TAX
                CMP     #4
                BNE     _struct_copy_effects_L9
                LDA     5,S   ; fccstk d=0 b=5
                TAX
                CMP     #13
                BNE     _struct_copy_effects_L9
                LDA     17,S   ; fccstk d=0 b=17
                TAX
                CLC
                ADC     #2
                STA     17,S   ; fccstk d=0 b=17
_struct_copy_effects_L9
                LDA     17,S   ; fccstk d=0 b=17
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     18
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 4
