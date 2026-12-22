                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from far_byte_field.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT fill
fill            ENT
                PEI     _fcc_fb
                TSC
                DO      fill_STKGUARD
                BCC     fill_stkovf
                CMP     _fcc_stkfloor
                BCS     fill_stkok
fill_stkovf       JMP     _fcc_stkoflow
                FIN
fill_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                DO      10+fill_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+fill_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+fill_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                STA     _fcc_img0
_far_byte_field_L0
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img0
                STA     _fcc_tmp_b
                DEC
                STA     _fcc_img0
                LDA     _fcc_tmp_b
                BEQ     _far_byte_field_L1
                DO      8+fill_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+fill_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+fill_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_ptr+2
                DO      6+fill_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+fill_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+fill_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                PHA
                LDA     _fcc_img0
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
                LDA     #85
                TAY
                LDA     1,S
                STA     _fcc_ptr
                LDA     3,S
                STA     _fcc_ptr+2
                TYA
                SEP     #$20
                MX      %10
                STA     [_fcc_ptr]
                REP     #$20
                MX      %00
                PLA
                PLA
                TYA
                BRA     _far_byte_field_L0
_far_byte_field_L1
                LDA     #0
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
fill_FRAMESIZE   EQU     0
fill_STKGUARD    EQU     0
                FGX2_EXPORT first
first            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #first_FRAMESIZE
                DO      first_STKGUARD
                BCC     first_stkovf
                CMP     _fcc_stkfloor
                BCS     first_stkok
first_stkovf       JMP     _fcc_stkoflow
                FIN
first_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #900
                PHA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL fill
                PLY
                PLY
                PLY
                TAY
                TSC
                CLC
                ADC     #first_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
first_FRAMESIZE   EQU     900
first_STKGUARD    EQU     1
                FGX2_EXPORT second
second            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #second_FRAMESIZE
                DO      second_STKGUARD
                BCC     second_stkovf
                CMP     _fcc_stkfloor
                BCS     second_stkok
second_stkovf       JMP     _fcc_stkoflow
                FIN
second_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                STZ     _fcc_fpr0
                STZ     _fcc_fpr0+2
                LDA     _fcc_fpr0
                STA     1,S   ; fccstk d=0 b=1
                LDA     _fcc_fpr0+2
                STA     3,S   ; fccstk d=0 b=3
                STZ     _fcc_long_hi
                LDA     #$0007
                STA     5,S   ; fccstk d=0 b=5
                LDA     _fcc_long_hi
                STA     7,S   ; fccstk d=0 b=7
                LDA     #0
                SEP     #$20
                MX      %10
                STA     9,S   ; fccstk d=0 b=9
                REP     #$20
                MX      %00
                LDA     #3
                SEP     #$20
                MX      %10
                STA     10,S   ; fccstk d=0 b=10
                REP     #$20
                MX      %00
                STZ     _fcc_fpr0
                STZ     _fcc_fpr0+2
                LDA     _fcc_fpr0
                PHA
                TSC
                CLC
                ADC     #713
                STA     _fcc_fp
                STZ     _fcc_fp+2
                PLA
                STA     [_fcc_fp]
                LDA     _fcc_fpr0+2
                PHA
                TSC
                CLC
                ADC     #715
                STA     _fcc_fp
                STZ     _fcc_fp+2
                PLA
                STA     [_fcc_fp]
                STZ     _fcc_long_hi
                LDA     #$0009
                PHA
                TSC
                CLC
                ADC     #717
                STA     _fcc_fp
                STZ     _fcc_fp+2
                PLA
                STA     [_fcc_fp]
                LDA     _fcc_long_hi
                PHA
                TSC
                CLC
                ADC     #719
                STA     _fcc_fp
                STZ     _fcc_fp+2
                PLA
                STA     [_fcc_fp]
                LDA     #0
                PHA
                TSC
                CLC
                ADC     #721
                STA     _fcc_fp
                STZ     _fcc_fp+2
                PLA
                SEP     #$20
                MX      %10
                STA     [_fcc_fp]
                REP     #$20
                MX      %00
                PEA     4
                TSC
                CLC
                ADC     #722
                STA     _fcc_fp
                STZ     _fcc_fp+2
                PLA
                SEP     #$20
                MX      %10
                STA     [_fcc_fp]
                REP     #$20
                MX      %00
                LDA     #700
                PHA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #10
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL fill
                PLY
                PLY
                PLY
                LDA     9,S   ; fccstk d=0 b=9
                AND     #$00FF
                BNE     _far_byte_field_L3
                LDA     10,S   ; fccstk d=0 b=10
                AND     #$00FF
                TAX
                CMP     #3
                BNE     _far_byte_field_L3
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_long_hi
                LDA     5,S   ; fccstk d=0 b=5
                LDX     #7
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _far_byte_field_L4
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _far_byte_field_L2
_far_byte_field_L4
_far_byte_field_L3
                LDA     #1
                TAY
                TSC
                CLC
                ADC     #second_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_far_byte_field_L2
                TSC
                CLC
                ADC     #719
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                AND     #$00FF
                BNE     _far_byte_field_L6
                TSC
                CLC
                ADC     #720
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                AND     #$00FF
                TAX
                CMP     #4
                BNE     _far_byte_field_L6
                TSC
                CLC
                ADC     #717
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                STA     _fcc_long_hi
                TSC
                CLC
                ADC     #715
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                LDX     #9
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _far_byte_field_L7
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _far_byte_field_L5
_far_byte_field_L7
_far_byte_field_L6
                LDA     #2
                TAY
                TSC
                CLC
                ADC     #second_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_far_byte_field_L5
                PEA     5
                TSC
                CLC
                ADC     #721
                STA     _fcc_fp
                STZ     _fcc_fp+2
                PLA
                SEP     #$20
                MX      %10
                STA     [_fcc_fp]
                REP     #$20
                MX      %00
                LDA     #6
                SEP     #$20
                MX      %10
                STA     10,S   ; fccstk d=0 b=10
                REP     #$20
                MX      %00
                TSC
                CLC
                ADC     #719
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                AND     #$00FF
                TAX
                CMP     #5
                BNE     _far_byte_field_L9
                TSC
                CLC
                ADC     #720
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                AND     #$00FF
                TAX
                CMP     #4
                BNE     _far_byte_field_L9
                LDA     10,S   ; fccstk d=0 b=10
                AND     #$00FF
                TAX
                CMP     #6
                BNE     _far_byte_field_L9
                LDA     9,S   ; fccstk d=0 b=9
                AND     #$00FF
                BEQ     _far_byte_field_L8
_far_byte_field_L9
                LDA     #3
                TAY
                TSC
                CLC
                ADC     #second_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_far_byte_field_L8
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #10
                PHA
                LDA     #0
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                TAX
                CMP     #85
                BNE     _far_byte_field_L11
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #10
                PHA
                LDA     #699
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                TAX
                CMP     #85
                BEQ     _far_byte_field_L10
_far_byte_field_L11
                LDA     #4
                TAY
                TSC
                CLC
                ADC     #second_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_far_byte_field_L10
                LDA     #0
                TAY
                TSC
                CLC
                ADC     #second_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
second_FRAMESIZE   EQU     720
second_STKGUARD    EQU     1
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
                FGX2_FARCALL first
                FGX2_FARCALL second
                STA     1,S   ; fccstk d=0 b=1
                CMP     #0
                BEQ     _far_byte_field_L12
                LDA     1,S   ; fccstk d=0 b=1
                BRA     _far_byte_field_L13
_far_byte_field_L12
                LDA     #42
_far_byte_field_L13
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
                FGX2_RELOC_COUNT 9
