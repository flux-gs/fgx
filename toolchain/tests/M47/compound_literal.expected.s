                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from compound_literal.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT open1
open1            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #open1_FRAMESIZE
                DO      open1_STKGUARD
                BCC     open1_stkovf
                CMP     _fcc_stkfloor
                BCS     open1_stkok
open1_stkovf       JMP     _fcc_stkoflow
                FIN
open1_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      12+open1_FRAMESIZE/256
                TSC
                CLC
                ADC     #12+open1_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     12+open1_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                FIN
                STA     _fcc_fpr0+2
                DO      10+open1_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+open1_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+open1_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                STA     1,S   ; fccstk d=0 b=1
                LDA     _fcc_fpr0+2
                STA     3,S   ; fccstk d=0 b=3
                LDA     errv
                STA     5,S   ; fccstk d=0 b=5
                DO      12+open1_FRAMESIZE/256
                TSC
                CLC
                ADC     #12+open1_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     12+open1_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                FIN
                STA     _fcc_fpr0+2
                DO      10+open1_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+open1_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+open1_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                STA     _fcc_fpr0
                STZ     _fcc_fpr1
                STZ     _fcc_fpr1+2
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BNE     _compound_literal_L0
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BNE     _compound_literal_L0
                LDA     #1
                BRA     _compound_literal_L1
_compound_literal_L0
                LDA     #0
_compound_literal_L1
                STA     7,S   ; fccstk d=0 b=7
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                STA     _fcc_fpr0
                JSR     _fcc_bank_from_carrier
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0
                DO      8+open1_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+open1_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+open1_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_fpr1+2
                DO      6+open1_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+open1_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+open1_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_fpr1
                LDY     #6
_compound_literal_L2
                LDA     [_fcc_fpr0],Y
                STA     [_fcc_fpr1],Y
                DEY
                DEY
                BPL     _compound_literal_L2
                LDA     _fcc_fpr1
                STA     _fcc_fpr0
                LDA     _fcc_fpr1+2
                STA     _fcc_fpr0+2
                TAY
                TSC
                CLC
                ADC     #open1_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
open1_FRAMESIZE   EQU     8
open1_STKGUARD    EQU     0
                FGX2_EXPORT sum
sum            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #sum_FRAMESIZE
                DO      sum_STKGUARD
                BCC     sum_stkovf
                CMP     _fcc_stkfloor
                BCS     sum_stkok
sum_stkovf       JMP     _fcc_stkoflow
                FIN
sum_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      10+sum_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+sum_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+sum_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                STA     _fcc_img1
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
                STA     _fcc_img2
                DO      8+sum_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+sum_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+sum_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_img3
                LDA     #0
                STA     _fcc_img0
_compound_literal_L3
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img1
                STA     _fcc_tmp_b
                DEC
                STA     _fcc_img1
                LDA     _fcc_tmp_b
                TAX
                STZ     _fcc_tmp_b
                TXA
                LDX     _fcc_tmp_b
                STA     _fcc_tmp_b
                TXA
                SEC
                SBC     _fcc_tmp_b
                BVC     _compound_literal_L5
                EOR     #$8000
_compound_literal_L5
                BPL     _compound_literal_L4
                LDA     _fcc_img0
                PHA
                LDA     [_fcc_img2]
                INC     _fcc_img2
                AND     #$00FF
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     _fcc_img0
                BRA     _compound_literal_L3
_compound_literal_L4
                LDA     _fcc_img0
                TAY
                TSC
                CLC
                ADC     #sum_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
sum_FRAMESIZE   EQU     2
sum_STKGUARD    EQU     0
                FGX2_EXPORT take
take            ENT
                PEI     _fcc_fb
                TSC
                DO      take_STKGUARD
                BCC     take_stkovf
                CMP     _fcc_stkfloor
                BCS     take_stkok
take_stkovf       JMP     _fcc_stkoflow
                FIN
take_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+take_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+take_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+take_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                AND     #$00FF
                PHA
                DO      9+take_FRAMESIZE/256
                TSC
                CLC
                ADC     #9+take_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     9+take_FRAMESIZE,S   ; fccstk d=2 b=7 fs
                FIN
                AND     #$00FF
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                PHA
                DO      10+take_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+take_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+take_FRAMESIZE,S   ; fccstk d=2 b=8 fs
                FIN
                AND     #$00FF
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                PHA
                DO      12+take_FRAMESIZE/256
                TSC
                CLC
                ADC     #12+take_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     12+take_FRAMESIZE,S   ; fccstk d=2 b=10 fs
                FIN
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     seen
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
take_FRAMESIZE   EQU     0
take_STKGUARD    EQU     0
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
                LDA     #0
                STA     1,S   ; fccstk d=0 b=1
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #2
                STA     _fcc_fpr0
                JSR     _fcc_bank_from_carrier
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                STZ     _fcc_fpr1+2
                LDA     _fcc_fb
                CLC
                ADC     #18
                PEI     _fcc_fpr1+2
                PHA
                STZ     _fcc_fpr1+2
                LDA     _fcc_fb
                CLC
                ADC     #20
                PEI     _fcc_fpr1+2
                PHA
                FGX2_FARCALL open1
                PLY
                PLY
                PLY
                PLY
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
                LDY     #6
_compound_literal_L6
                LDA     [_fcc_fpr1],Y
                STA     [_fcc_fpr0],Y
                DEY
                DEY
                BPL     _compound_literal_L6
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #10
                STA     _fcc_fpr0
                JSR     _fcc_bank_from_carrier
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     #0
                STA     _fcc_fpr1
                STZ     _fcc_fpr1+2
                PEI     _fcc_fpr1+2
                PEI     _fcc_fpr1
                STZ     _fcc_fpr1+2
                LDA     _fcc_fb
                CLC
                ADC     #28
                PEI     _fcc_fpr1+2
                PHA
                FGX2_FARCALL open1
                PLY
                PLY
                PLY
                PLY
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
                LDY     #6
_compound_literal_L7
                LDA     [_fcc_fpr1],Y
                STA     [_fcc_fpr0],Y
                DEY
                DEY
                BPL     _compound_literal_L7
                LDA     5,S   ; fccstk d=0 b=5
                STA     _fcc_fpr0+2
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0
                STZ     _fcc_fpr1+2
                LDA     _fcc_fb
                CLC
                ADC     #18
                STA     _fcc_fpr1
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BNE     _compound_literal_L8
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BNE     _compound_literal_L8
                LDA     7,S   ; fccstk d=0 b=7
                TAX
                CMP     #7
                BNE     _compound_literal_L8
                LDA     9,S   ; fccstk d=0 b=9
                BNE     _compound_literal_L8
                LDA     17,S   ; fccstk d=0 b=17
                TAX
                CMP     #1
                BNE     _compound_literal_L8
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #8
                STA     1,S   ; fccstk d=0 b=1
_compound_literal_L8
                LDA     #1
                SEP     #$20
                MX      %10
                STA     41,S   ; fccstk d=0 b=41
                REP     #$20
                MX      %00
                LDA     #2
                SEP     #$20
                MX      %10
                STA     42,S   ; fccstk d=0 b=42
                REP     #$20
                MX      %00
                LDA     #3
                SEP     #$20
                MX      %10
                STA     43,S   ; fccstk d=0 b=43
                REP     #$20
                MX      %00
                LDA     #3
                PHA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #40
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL sum
                PLY
                PLY
                PLY
                STA     37,S   ; fccstk d=0 b=37
                LDA     #10
                SEP     #$20
                MX      %10
                STA     45,S   ; fccstk d=0 b=45
                REP     #$20
                MX      %00
                LDA     #20
                SEP     #$20
                MX      %10
                STA     46,S   ; fccstk d=0 b=46
                REP     #$20
                MX      %00
                LDA     #2
                PHA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #44
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL sum
                PLY
                PLY
                PLY
                STA     39,S   ; fccstk d=0 b=39
                LDA     37,S   ; fccstk d=0 b=37
                CMP     #6
                BNE     _compound_literal_L9
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #8
                STA     1,S   ; fccstk d=0 b=1
_compound_literal_L9
                LDA     39,S   ; fccstk d=0 b=39
                CMP     #30
                BNE     _compound_literal_L10
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #8
                STA     1,S   ; fccstk d=0 b=1
_compound_literal_L10
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CMP     #24
                BNE     _compound_literal_L11
                LDA     #1
                SEP     #$20
                MX      %10
                STA     47,S   ; fccstk d=0 b=47
                REP     #$20
                MX      %00
                LDA     #2
                SEP     #$20
                MX      %10
                STA     48,S   ; fccstk d=0 b=48
                REP     #$20
                MX      %00
                LDA     #3
                SEP     #$20
                MX      %10
                STA     49,S   ; fccstk d=0 b=49
                REP     #$20
                MX      %00
                LDA     #0
                SEP     #$20
                MX      %10
                STA     50,S   ; fccstk d=0 b=50
                REP     #$20
                MX      %00
                LDA     #4
                PHA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #46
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
_compound_literal_L12
                LDA     [_fcc_fpr0],Y
                STA     [_fcc_fpr1],Y
                DEY
                DEY
                BPL     _compound_literal_L12
                FGX2_FARCALL take
                PLY
                PLY
                PLY
                BRA     _compound_literal_L13
_compound_literal_L11
                LDA     #$FFFF
                STA     seen
_compound_literal_L13
                LDA     seen
                CMP     #10
                BNE     _compound_literal_L14
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #8
                STA     1,S   ; fccstk d=0 b=1
_compound_literal_L14
                LDA     #0
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     #player
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #5
                STA     [_fcc_fpr0]
                LDA     _fcc_fpr0
                INC
                INC
                STA     _fcc_fpr0
                LDA     #3
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     #9
                STA     [_fcc_fpr0]
                LDA     #0
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     #player
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     [_fcc_fpr0]
                TAX
                CMP     #5
                BNE     _compound_literal_L15
                LDA     _fcc_fpr0
                INC
                INC
                STA     _fcc_fpr0
                LDA     #3
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                TAX
                CMP     #9
                BNE     _compound_literal_L15
                LDA     #20
                TAX
                CMP     #20
                BNE     _compound_literal_L15
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #10
                STA     1,S   ; fccstk d=0 b=1
_compound_literal_L15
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
main_FRAMESIZE   EQU     50
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 10
