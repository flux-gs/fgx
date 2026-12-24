                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from ternary_struct_deref.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT sum
sum            ENT
                PEI     _fcc_fb
                TSC
                DO      sum_STKGUARD
                BCC     sum_stkovf
                CMP     _fcc_stkfloor
                BCS     sum_stkok
sum_stkovf       JMP     _fcc_stkoflow
                FIN
sum_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+sum_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+sum_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+sum_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                AND     #$00FF
                PHA
                DO      9+sum_FRAMESIZE/256
                TSC
                CLC
                ADC     #9+sum_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     9+sum_FRAMESIZE,S   ; fccstk d=2 b=7 fs
                FIN
                AND     #$00FF
                ASL
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                PHA
                DO      10+sum_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+sum_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+sum_FRAMESIZE,S   ; fccstk d=2 b=8 fs
                FIN
                AND     #$00FF
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                PHA
                DO      11+sum_FRAMESIZE/256
                TSC
                CLC
                ADC     #11+sum_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     11+sum_FRAMESIZE,S   ; fccstk d=2 b=9 fs
                FIN
                AND     #$00FF
                ASL
                ASL
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
sum_FRAMESIZE   EQU     0
sum_STKGUARD    EQU     0
                FGX2_EXPORT pick
pick            ENT
                PEI     _fcc_fb
                TSC
                DO      pick_STKGUARD
                BCC     pick_stkovf
                CMP     _fcc_stkfloor
                BCS     pick_stkok
pick_stkovf       JMP     _fcc_stkoflow
                FIN
pick_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                DO      10+pick_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+pick_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+pick_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                CMP     #0
                BEQ     _ternary_struct_deref_L0
                DO      14+pick_FRAMESIZE/256
                TSC
                CLC
                ADC     #14+pick_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     14+pick_FRAMESIZE,S   ; fccstk d=0 b=14 fs
                FIN
                STA     _fcc_fpr0+2
                DO      12+pick_FRAMESIZE/256
                TSC
                CLC
                ADC     #12+pick_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     12+pick_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                FIN
                STA     _fcc_fpr0
                BRA     _ternary_struct_deref_L1
_ternary_struct_deref_L0
                DO      18+pick_FRAMESIZE/256
                TSC
                CLC
                ADC     #18+pick_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     18+pick_FRAMESIZE,S   ; fccstk d=0 b=18 fs
                FIN
                STA     _fcc_fpr0+2
                DO      16+pick_FRAMESIZE/256
                TSC
                CLC
                ADC     #16+pick_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     16+pick_FRAMESIZE,S   ; fccstk d=0 b=16 fs
                FIN
                STA     _fcc_fpr0
_ternary_struct_deref_L1
                DO      8+pick_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+pick_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+pick_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_fpr1+2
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
                STA     _fcc_fpr1
                LDY     #2
_ternary_struct_deref_L2
                LDA     [_fcc_fpr0],Y
                STA     [_fcc_fpr1],Y
                DEY
                DEY
                BPL     _ternary_struct_deref_L2
                LDA     _fcc_fpr1
                STA     _fcc_fpr0
                LDA     _fcc_fpr1+2
                STA     _fcc_fpr0+2
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
pick_FRAMESIZE   EQU     0
pick_STKGUARD    EQU     0
                FGX2_EXPORT pal
pal            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #pal_FRAMESIZE
                DO      pal_STKGUARD
                BCC     pal_stkovf
                CMP     _fcc_stkfloor
                BCS     pal_stkok
pal_stkovf       JMP     _fcc_stkoflow
                FIN
pal_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                STA     _fcc_fpr0
                JSR     _fcc_bank_from_carrier
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0
                DO      8+pal_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+pal_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+pal_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_fpr1+2
                DO      6+pal_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+pal_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+pal_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_fpr1
                LDA     _fcc_fpr1+2
                AND     #$00FF
                ORA     _fcc_fpr1
                BEQ     _ternary_struct_deref_L3
                LDA     _fcc_fpr1
                BRA     _ternary_struct_deref_L4
_ternary_struct_deref_L3
                DO      12+pal_FRAMESIZE/256
                TSC
                CLC
                ADC     #12+pal_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     12+pal_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                FIN
                STA     _fcc_fpr1+2
                DO      10+pal_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+pal_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+pal_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                STA     _fcc_fpr1
                DO      14+pal_FRAMESIZE/256
                TSC
                CLC
                ADC     #14+pal_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     14+pal_FRAMESIZE,S   ; fccstk d=0 b=14 fs
                FIN
                ASL
                ASL
                CLC
                ADC     _fcc_fpr1
                STA     _fcc_fpr1
_ternary_struct_deref_L4
                LDY     #2
_ternary_struct_deref_L5
                LDA     [_fcc_fpr1],Y
                STA     [_fcc_fpr0],Y
                DEY
                DEY
                BPL     _ternary_struct_deref_L5
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                TSC
                SEC
                SBC     #4
                TCS
                TSC
                INC
                STA     _fcc_fpr1
                STZ     _fcc_fpr1+2
                LDY     #2
_ternary_struct_deref_L6
                LDA     [_fcc_fpr0],Y
                STA     [_fcc_fpr1],Y
                DEY
                DEY
                BPL     _ternary_struct_deref_L6
                FGX2_FARCALL sum
                PLY
                PLY
                TAY
                TSC
                CLC
                ADC     #pal_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
pal_FRAMESIZE   EQU     4
pal_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                PEI     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img18
                PEI     _fcc_img19
                PEI     _fcc_img20
                PEI     _fcc_img21
                PEI     _fcc_img22
                PEI     _fcc_img23
                PEI     _fcc_img24
                PEI     _fcc_img25
                PEI     _fcc_img26
                PEI     _fcc_img27
                PEI     _fcc_img28
                TSC
                SEC
                SBC     #main_FRAMESIZE-26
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
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #A
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0+2
                STA     _fcc_img17
                LDA     _fcc_fpr0
                STA     _fcc_img16
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #B
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0+2
                STA     _fcc_img19
                LDA     _fcc_fpr0
                STA     _fcc_img18
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #P
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0+2
                STA     _fcc_img21
                LDA     _fcc_fpr0
                STA     _fcc_img20
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #Q
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0+2
                STA     _fcc_img23
                LDA     _fcc_fpr0
                STA     _fcc_img22
                LDA     #1
                STA     _fcc_img28
                LDA     #0
                STA     _fcc_img24
_ternary_struct_deref_L7
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img24
                TAX
                SEC
                SBC     #2
                BVC     _ternary_struct_deref_L10
                EOR     #$8000
_ternary_struct_deref_L10
                BMI     *+5
                BRL     _ternary_struct_deref_L9
                PHB
                PHB
                PLA
                STA     _fcc_ptr+2
                LDA     #A
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                TSC
                SEC
                SBC     #4
                TCS
                TSC
                INC
                STA     _fcc_fpr1
                STZ     _fcc_fpr1+2
                LDY     #2
_ternary_struct_deref_L11
                LDA     [_fcc_fpr0],Y
                STA     [_fcc_fpr1],Y
                DEY
                DEY
                BPL     _ternary_struct_deref_L11
                FGX2_FARCALL sum
                PLY
                PLY
                STA     _fcc_img25
                PHB
                PHB
                PLA
                STA     _fcc_ptr+2
                LDA     #B
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                TSC
                SEC
                SBC     #4
                TCS
                TSC
                INC
                STA     _fcc_fpr1
                STZ     _fcc_fpr1+2
                LDY     #2
_ternary_struct_deref_L12
                LDA     [_fcc_fpr0],Y
                STA     [_fcc_fpr1],Y
                DEY
                DEY
                BPL     _ternary_struct_deref_L12
                FGX2_FARCALL sum
                PLY
                PLY
                STA     _fcc_img26
                LDA     #1
                ASL
                ASL
                CLC
                ADC     #T
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                TSC
                SEC
                SBC     #4
                TCS
                TSC
                INC
                STA     _fcc_fpr1
                STZ     _fcc_fpr1+2
                LDY     #2
_ternary_struct_deref_L13
                LDA     [_fcc_fpr0],Y
                STA     [_fcc_fpr1],Y
                DEY
                DEY
                BPL     _ternary_struct_deref_L13
                FGX2_FARCALL sum
                PLY
                PLY
                STA     _fcc_img27
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                STA     _fcc_fpr0
                JSR     _fcc_bank_from_carrier
                STA     _fcc_fpr0+2
                LDA     _fcc_img24
                CMP     #0
                BEQ     _ternary_struct_deref_L14
                LDA     _fcc_img17
                STA     _fcc_fpr1+2
                LDA     _fcc_img16
                STA     _fcc_fpr1
                BRA     _ternary_struct_deref_L15
_ternary_struct_deref_L14
                LDA     _fcc_img19
                STA     _fcc_fpr1+2
                LDA     _fcc_img18
                STA     _fcc_fpr1
_ternary_struct_deref_L15
                LDY     #2
_ternary_struct_deref_L16
                LDA     [_fcc_fpr1],Y
                STA     [_fcc_fpr0],Y
                DEY
                DEY
                BPL     _ternary_struct_deref_L16
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                TSC
                SEC
                SBC     #4
                TCS
                TSC
                INC
                STA     _fcc_fpr1
                STZ     _fcc_fpr1+2
                LDY     #2
_ternary_struct_deref_L18
                LDA     [_fcc_fpr0],Y
                STA     [_fcc_fpr1],Y
                DEY
                DEY
                BPL     _ternary_struct_deref_L18
                FGX2_FARCALL sum
                PLY
                PLY
                PHA
                LDA     _fcc_img24
                BEQ     _ternary_struct_deref_L19
                LDA     _fcc_img25
                BRA     _ternary_struct_deref_L20
_ternary_struct_deref_L19
                LDA     _fcc_img26
_ternary_struct_deref_L20
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BEQ     _ternary_struct_deref_L17
                LDA     #1
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-26
                TCS
                BRL     main_bandx
_ternary_struct_deref_L17
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                STA     _fcc_fpr0
                JSR     _fcc_bank_from_carrier
                STA     _fcc_fpr0+2
                LDA     _fcc_img24
                CMP     #0
                BEQ     _ternary_struct_deref_L21
                LDA     _fcc_img17
                STA     _fcc_fpr1+2
                LDA     _fcc_img16
                STA     _fcc_fpr1
                BRA     _ternary_struct_deref_L22
_ternary_struct_deref_L21
                LDA     _fcc_img28
                ASL
                ASL
                CLC
                ADC     #T
                STA     _fcc_fpr1
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     _fcc_fpr1
_ternary_struct_deref_L22
                LDY     #2
_ternary_struct_deref_L23
                LDA     [_fcc_fpr1],Y
                STA     [_fcc_fpr0],Y
                DEY
                DEY
                BPL     _ternary_struct_deref_L23
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                TSC
                SEC
                SBC     #4
                TCS
                TSC
                INC
                STA     _fcc_fpr1
                STZ     _fcc_fpr1+2
                LDY     #2
_ternary_struct_deref_L25
                LDA     [_fcc_fpr0],Y
                STA     [_fcc_fpr1],Y
                DEY
                DEY
                BPL     _ternary_struct_deref_L25
                FGX2_FARCALL sum
                PLY
                PLY
                PHA
                LDA     _fcc_img24
                BEQ     _ternary_struct_deref_L26
                LDA     _fcc_img25
                BRA     _ternary_struct_deref_L27
_ternary_struct_deref_L26
                LDA     _fcc_img27
_ternary_struct_deref_L27
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BEQ     _ternary_struct_deref_L24
                LDA     #2
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-26
                TCS
                BRL     main_bandx
_ternary_struct_deref_L24
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                STA     _fcc_fpr0
                JSR     _fcc_bank_from_carrier
                STA     _fcc_fpr0+2
                LDA     _fcc_img24
                CMP     #0
                BEQ     _ternary_struct_deref_L28
                LDA     _fcc_img28
                ASL
                ASL
                CLC
                ADC     #T
                STA     _fcc_fpr1
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     _fcc_fpr1
                BRA     _ternary_struct_deref_L29
_ternary_struct_deref_L28
                LDA     _fcc_img19
                STA     _fcc_fpr1+2
                LDA     _fcc_img18
                STA     _fcc_fpr1
_ternary_struct_deref_L29
                LDY     #2
_ternary_struct_deref_L30
                LDA     [_fcc_fpr1],Y
                STA     [_fcc_fpr0],Y
                DEY
                DEY
                BPL     _ternary_struct_deref_L30
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                TSC
                SEC
                SBC     #4
                TCS
                TSC
                INC
                STA     _fcc_fpr1
                STZ     _fcc_fpr1+2
                LDY     #2
_ternary_struct_deref_L32
                LDA     [_fcc_fpr0],Y
                STA     [_fcc_fpr1],Y
                DEY
                DEY
                BPL     _ternary_struct_deref_L32
                FGX2_FARCALL sum
                PLY
                PLY
                PHA
                LDA     _fcc_img24
                BEQ     _ternary_struct_deref_L33
                LDA     _fcc_img27
                BRA     _ternary_struct_deref_L34
_ternary_struct_deref_L33
                LDA     _fcc_img26
_ternary_struct_deref_L34
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BEQ     _ternary_struct_deref_L31
                LDA     #3
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-26
                TCS
                BRL     main_bandx
_ternary_struct_deref_L31
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                STA     _fcc_fpr0
                JSR     _fcc_bank_from_carrier
                STA     _fcc_fpr0+2
                LDA     _fcc_img24
                CMP     #0
                BEQ     _ternary_struct_deref_L35
                PHB
                PHB
                PLA
                STA     _fcc_ptr+2
                LDA     #A
                STA     _fcc_fpr1
                JSR     _fcc_bank_from_carrier
                STA     _fcc_fpr1+2
                LDA     _fcc_fpr1
                BRA     _ternary_struct_deref_L36
_ternary_struct_deref_L35
                LDA     _fcc_img19
                STA     _fcc_fpr1+2
                LDA     _fcc_img18
                STA     _fcc_fpr1
_ternary_struct_deref_L36
                LDY     #2
_ternary_struct_deref_L37
                LDA     [_fcc_fpr1],Y
                STA     [_fcc_fpr0],Y
                DEY
                DEY
                BPL     _ternary_struct_deref_L37
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                TSC
                SEC
                SBC     #4
                TCS
                TSC
                INC
                STA     _fcc_fpr1
                STZ     _fcc_fpr1+2
                LDY     #2
_ternary_struct_deref_L39
                LDA     [_fcc_fpr0],Y
                STA     [_fcc_fpr1],Y
                DEY
                DEY
                BPL     _ternary_struct_deref_L39
                FGX2_FARCALL sum
                PLY
                PLY
                PHA
                LDA     _fcc_img24
                BEQ     _ternary_struct_deref_L40
                LDA     _fcc_img25
                BRA     _ternary_struct_deref_L41
_ternary_struct_deref_L40
                LDA     _fcc_img26
_ternary_struct_deref_L41
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BEQ     _ternary_struct_deref_L38
                LDA     #4
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-26
                TCS
                BRL     main_bandx
_ternary_struct_deref_L38
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                STA     _fcc_fpr0
                JSR     _fcc_bank_from_carrier
                STA     _fcc_fpr0+2
                LDA     _fcc_img24
                CMP     #0
                BEQ     _ternary_struct_deref_L42
                LDA     _fcc_img17
                STA     _fcc_fpr1+2
                LDA     _fcc_img16
                STA     _fcc_fpr1
                BRA     _ternary_struct_deref_L43
_ternary_struct_deref_L42
                PHB
                PHB
                PLA
                STA     _fcc_ptr+2
                LDA     #B
                STA     _fcc_fpr1
                JSR     _fcc_bank_from_carrier
                STA     _fcc_fpr1+2
                LDA     _fcc_fpr1
_ternary_struct_deref_L43
                LDY     #2
_ternary_struct_deref_L44
                LDA     [_fcc_fpr1],Y
                STA     [_fcc_fpr0],Y
                DEY
                DEY
                BPL     _ternary_struct_deref_L44
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                TSC
                SEC
                SBC     #4
                TCS
                TSC
                INC
                STA     _fcc_fpr1
                STZ     _fcc_fpr1+2
                LDY     #2
_ternary_struct_deref_L46
                LDA     [_fcc_fpr0],Y
                STA     [_fcc_fpr1],Y
                DEY
                DEY
                BPL     _ternary_struct_deref_L46
                FGX2_FARCALL sum
                PLY
                PLY
                PHA
                LDA     _fcc_img24
                BEQ     _ternary_struct_deref_L47
                LDA     _fcc_img25
                BRA     _ternary_struct_deref_L48
_ternary_struct_deref_L47
                LDA     _fcc_img26
_ternary_struct_deref_L48
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BEQ     _ternary_struct_deref_L45
                LDA     #5
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-26
                TCS
                BRL     main_bandx
_ternary_struct_deref_L45
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #38
                STA     _fcc_fpr0
                JSR     _fcc_bank_from_carrier
                STA     _fcc_fpr0+2
                LDA     _fcc_img24
                CMP     #0
                BEQ     _ternary_struct_deref_L49
                LDA     _fcc_img21
                STA     _fcc_fpr1+2
                LDA     _fcc_img20
                STA     _fcc_fpr1
                BRA     _ternary_struct_deref_L50
_ternary_struct_deref_L49
                LDA     _fcc_img23
                STA     _fcc_fpr1+2
                LDA     _fcc_img22
                STA     _fcc_fpr1
_ternary_struct_deref_L50
                LDY     #8
_ternary_struct_deref_L51
                LDA     [_fcc_fpr1],Y
                STA     [_fcc_fpr0],Y
                DEY
                DEY
                BPL     _ternary_struct_deref_L51
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #38
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                PHA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #38
                CLC
                ADC     #8
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                PHA
                LDA     _fcc_img24
                BEQ     _ternary_struct_deref_L53
                LDA     #6
                BRA     _ternary_struct_deref_L54
_ternary_struct_deref_L53
                LDA     #16
_ternary_struct_deref_L54
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BEQ     _ternary_struct_deref_L52
                LDA     #6
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-26
                TCS
                BRL     main_bandx
_ternary_struct_deref_L52
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                STA     _fcc_fpr0
                JSR     _fcc_bank_from_carrier
                STA     _fcc_fpr0+2
                LDA     _fcc_img24
                CMP     #0
                BEQ     _ternary_struct_deref_L55
                LDA     wp+2
                STA     _fcc_fpr1+2
                LDA     wp
                STA     _fcc_fpr1
                BRA     _ternary_struct_deref_L56
_ternary_struct_deref_L55
                LDA     wp+2
                STA     _fcc_fpr1+2
                LDA     wp
                STA     _fcc_fpr1
                LDY     #4
                LDA     [_fcc_fpr1],Y
                PHA
                INY
                INY
                LDA     [_fcc_fpr1],Y
                STA     _fcc_fpr1+2
                PLA
                STA     _fcc_fpr1
_ternary_struct_deref_L56
                LDY     #2
_ternary_struct_deref_L57
                LDA     [_fcc_fpr1],Y
                STA     [_fcc_fpr0],Y
                DEY
                DEY
                BPL     _ternary_struct_deref_L57
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                TSC
                SEC
                SBC     #4
                TCS
                TSC
                INC
                STA     _fcc_fpr1
                STZ     _fcc_fpr1+2
                LDY     #2
_ternary_struct_deref_L59
                LDA     [_fcc_fpr0],Y
                STA     [_fcc_fpr1],Y
                DEY
                DEY
                BPL     _ternary_struct_deref_L59
                FGX2_FARCALL sum
                PLY
                PLY
                PHA
                LDA     _fcc_img24
                BEQ     _ternary_struct_deref_L60
                LDA     #70
                BRA     _ternary_struct_deref_L61
_ternary_struct_deref_L60
                LDA     _fcc_img26
_ternary_struct_deref_L61
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BEQ     _ternary_struct_deref_L58
                LDA     #7
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-26
                TCS
                BRL     main_bandx
_ternary_struct_deref_L58
                LDA     _fcc_img24
                BEQ     _ternary_struct_deref_L63
                LDA     _fcc_img17
                STA     _fcc_fpr0+2
                LDA     _fcc_img16
                STA     _fcc_fpr0
                BRA     _ternary_struct_deref_L64
_ternary_struct_deref_L63
                LDA     _fcc_img19
                STA     _fcc_fpr0+2
                LDA     _fcc_img18
                STA     _fcc_fpr0
_ternary_struct_deref_L64
                TSC
                SEC
                SBC     #4
                TCS
                TSC
                INC
                STA     _fcc_fpr1
                STZ     _fcc_fpr1+2
                LDY     #2
_ternary_struct_deref_L65
                LDA     [_fcc_fpr0],Y
                STA     [_fcc_fpr1],Y
                DEY
                DEY
                BPL     _ternary_struct_deref_L65
                FGX2_FARCALL sum
                PLY
                PLY
                PHA
                LDA     _fcc_img24
                BEQ     _ternary_struct_deref_L66
                LDA     _fcc_img25
                BRA     _ternary_struct_deref_L67
_ternary_struct_deref_L66
                LDA     _fcc_img26
_ternary_struct_deref_L67
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BEQ     _ternary_struct_deref_L62
                LDA     #8
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-26
                TCS
                BRL     main_bandx
_ternary_struct_deref_L62
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                STA     _fcc_fpr0
                JSR     _fcc_bank_from_carrier
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     _fcc_img18
                PEI     _fcc_img19
                PEI     _fcc_img18
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                LDA     _fcc_img24
                PHA
                STZ     _fcc_fpr1+2
                LDA     _fcc_fb
                CLC
                ADC     #30
                PEI     _fcc_fpr1+2
                PHA
                FGX2_FARCALL pick
                TAY
                TSC
                CLC
                ADC     #14
                TCS
                TYA
                LDA     _fcc_fpr0
                STA     _fcc_fpr1
                LDA     _fcc_fpr0+2
                STA     _fcc_fpr1+2
                TAY
                PLA
                STA     _fcc_fpr0
                PLA
                STA     _fcc_fpr0+2
                TYA
                LDY     #2
_ternary_struct_deref_L68
                LDA     [_fcc_fpr1],Y
                STA     [_fcc_fpr0],Y
                DEY
                DEY
                BPL     _ternary_struct_deref_L68
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                TSC
                SEC
                SBC     #4
                TCS
                TSC
                INC
                STA     _fcc_fpr1
                STZ     _fcc_fpr1+2
                LDY     #2
_ternary_struct_deref_L70
                LDA     [_fcc_fpr0],Y
                STA     [_fcc_fpr1],Y
                DEY
                DEY
                BPL     _ternary_struct_deref_L70
                FGX2_FARCALL sum
                PLY
                PLY
                PHA
                LDA     _fcc_img24
                BEQ     _ternary_struct_deref_L71
                LDA     _fcc_img25
                BRA     _ternary_struct_deref_L72
_ternary_struct_deref_L71
                LDA     _fcc_img26
_ternary_struct_deref_L72
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BEQ     _ternary_struct_deref_L69
                LDA     #9
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-26
                TCS
                BRL     main_bandx
_ternary_struct_deref_L69
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #34
                STA     _fcc_fpr0
                LDA     _fcc_img24
                CMP     #0
                BEQ     _ternary_struct_deref_L73
                LDA     _fcc_img17
                STA     _fcc_fpr1+2
                LDA     _fcc_img16
                STA     _fcc_fpr1
                BRA     _ternary_struct_deref_L74
_ternary_struct_deref_L73
                LDA     _fcc_img19
                STA     _fcc_fpr1+2
                LDA     _fcc_img18
                STA     _fcc_fpr1
_ternary_struct_deref_L74
                LDY     #2
_ternary_struct_deref_L75
                LDA     [_fcc_fpr1],Y
                STA     [_fcc_fpr0],Y
                DEY
                DEY
                BPL     _ternary_struct_deref_L75
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #34
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                TSC
                SEC
                SBC     #4
                TCS
                TSC
                INC
                STA     _fcc_fpr1
                STZ     _fcc_fpr1+2
                LDY     #2
_ternary_struct_deref_L77
                LDA     [_fcc_fpr0],Y
                STA     [_fcc_fpr1],Y
                DEY
                DEY
                BPL     _ternary_struct_deref_L77
                FGX2_FARCALL sum
                PLY
                PLY
                PHA
                LDA     _fcc_img24
                BEQ     _ternary_struct_deref_L78
                LDA     _fcc_img25
                BRA     _ternary_struct_deref_L79
_ternary_struct_deref_L78
                LDA     _fcc_img26
_ternary_struct_deref_L79
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BEQ     _ternary_struct_deref_L76
                LDA     #10
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-26
                TCS
                BRA     main_bandx
_ternary_struct_deref_L76
                LDA     #1
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #T
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     _fcc_img24
                BEQ     _ternary_struct_deref_L81
                LDA     _fcc_img17
                STA     _fcc_fpr0+2
                LDA     _fcc_img16
                STA     _fcc_fpr0
                BRA     _ternary_struct_deref_L82
_ternary_struct_deref_L81
                LDA     #0
                STA     _fcc_fpr0
                STZ     _fcc_fpr0+2
_ternary_struct_deref_L82
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL pal
                TAY
                TSC
                CLC
                ADC     #10
                TCS
                TYA
                PHA
                LDA     _fcc_img24
                BEQ     _ternary_struct_deref_L83
                LDA     _fcc_img25
                BRA     _ternary_struct_deref_L84
_ternary_struct_deref_L83
                LDA     _fcc_img27
_ternary_struct_deref_L84
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BEQ     _ternary_struct_deref_L80
                LDA     #11
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-26
                TCS
                BRA     main_bandx
_ternary_struct_deref_L80
_ternary_struct_deref_L8
                INC     _fcc_img24
                BRL     _ternary_struct_deref_L7
_ternary_struct_deref_L9
                LDA     #42
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-26
                TCS
main_bandx
                PLA
                STA     _fcc_img28
                PLA
                STA     _fcc_img27
                PLA
                STA     _fcc_img26
                PLA
                STA     _fcc_img25
                PLA
                STA     _fcc_img24
                PLA
                STA     _fcc_img23
                PLA
                STA     _fcc_img22
                PLA
                STA     _fcc_img21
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
main_FRAMESIZE   EQU     74
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 20
