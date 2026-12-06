                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from calldesig.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT _calldesig_twice
_calldesig_twice            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #_calldesig_twice_FRAMESIZE
                DO      _calldesig_twice_STKGUARD
                BCC     _calldesig_twice_stkovf
                CMP     _fcc_stkfloor
                BCS     _calldesig_twice_stkok
_calldesig_twice_stkovf       JMP     _fcc_stkoflow
                FIN
_calldesig_twice_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+_calldesig_twice_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+_calldesig_twice_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+_calldesig_twice_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                TAX
                DO      6+_calldesig_twice_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+_calldesig_twice_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+_calldesig_twice_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_tmp_b
                TXA
                CLC
                ADC     _fcc_tmp_b
                TAY
                TSC
                CLC
                ADC     #_calldesig_twice_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_calldesig_twice_FRAMESIZE   EQU     0
_calldesig_twice_STKGUARD    EQU     0
                FGX2_EXPORT _calldesig_neg
_calldesig_neg            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #_calldesig_neg_FRAMESIZE
                DO      _calldesig_neg_STKGUARD
                BCC     _calldesig_neg_stkovf
                CMP     _fcc_stkfloor
                BCS     _calldesig_neg_stkok
_calldesig_neg_stkovf       JMP     _fcc_stkoflow
                FIN
_calldesig_neg_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+_calldesig_neg_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+_calldesig_neg_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+_calldesig_neg_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                EOR     #$FFFF
                INC
                TAY
                TSC
                CLC
                ADC     #_calldesig_neg_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_calldesig_neg_FRAMESIZE   EQU     0
_calldesig_neg_STKGUARD    EQU     0
                FGX2_EXPORT _calldesig_big
_calldesig_big            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #_calldesig_big_FRAMESIZE
                DO      _calldesig_big_STKGUARD
                BCC     _calldesig_big_stkovf
                CMP     _fcc_stkfloor
                BCS     _calldesig_big_stkok
_calldesig_big_stkovf       JMP     _fcc_stkoflow
                FIN
_calldesig_big_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      8+_calldesig_big_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+_calldesig_big_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+_calldesig_big_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_long_hi
                DO      6+_calldesig_big_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+_calldesig_big_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+_calldesig_big_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                DO      14+_calldesig_big_FRAMESIZE/256
                TSC
                CLC
                ADC     #14+_calldesig_big_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     14+_calldesig_big_FRAMESIZE,S   ; fccstk d=4 b=10 fs
                FIN
                JSR     _fcc_long_from_int
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                TAY
                TSC
                CLC
                ADC     #_calldesig_big_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_calldesig_big_FRAMESIZE   EQU     0
_calldesig_big_STKGUARD    EQU     0
                FGX2_EXPORT _calldesig_small
_calldesig_small            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #_calldesig_small_FRAMESIZE
                DO      _calldesig_small_STKGUARD
                BCC     _calldesig_small_stkovf
                CMP     _fcc_stkfloor
                BCS     _calldesig_small_stkok
_calldesig_small_stkovf       JMP     _fcc_stkoflow
                FIN
_calldesig_small_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      8+_calldesig_small_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+_calldesig_small_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+_calldesig_small_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_long_hi
                DO      6+_calldesig_small_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+_calldesig_small_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+_calldesig_small_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                DO      14+_calldesig_small_FRAMESIZE/256
                TSC
                CLC
                ADC     #14+_calldesig_small_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     14+_calldesig_small_FRAMESIZE,S   ; fccstk d=4 b=10 fs
                FIN
                JSR     _fcc_long_from_int
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_sub
                TAY
                TSC
                CLC
                ADC     #_calldesig_small_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_calldesig_small_FRAMESIZE   EQU     0
_calldesig_small_STKGUARD    EQU     0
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
                LDA     sel
                BEQ     _calldesig_L1
                SEP     #$20
                MX      %10
                LDA     _calldesig_FA3+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _calldesig_FA3
                STA     _fcc_fpr0
                BRA     _calldesig_L2
_calldesig_L1
                SEP     #$20
                MX      %10
                LDA     _calldesig_FA4+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _calldesig_FA4
                STA     _fcc_fpr0
_calldesig_L2
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     #4
                PHA
                LDA     3,S
                STA     _fcc_fpr0
                LDA     5,S
                STA     _fcc_fpr0+2
                PHK
                PEA     _calldesig_L5-1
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
_calldesig_L5
                TAY
                TSC
                CLC
                ADC     #6
                TCS
                TYA
                TAX
                CMP     #8
                BNE     _calldesig_L0
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #6
                STA     1,S   ; fccstk d=0 b=1
_calldesig_L0
                LDA     sel
                BNE     _calldesig_L7
                SEP     #$20
                MX      %10
                LDA     _calldesig_FA9+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _calldesig_FA9
                STA     _fcc_fpr0
                BRA     _calldesig_L8
_calldesig_L7
                SEP     #$20
                MX      %10
                LDA     _calldesig_FA10+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _calldesig_FA10
                STA     _fcc_fpr0
_calldesig_L8
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     #4
                PHA
                LDA     3,S
                STA     _fcc_fpr0
                LDA     5,S
                STA     _fcc_fpr0+2
                PHK
                PEA     _calldesig_L11-1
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
_calldesig_L11
                TAY
                TSC
                CLC
                ADC     #6
                TCS
                TYA
                CMP     #$FFFC
                BNE     _calldesig_L6
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #6
                STA     1,S   ; fccstk d=0 b=1
_calldesig_L6
                SEP     #$20
                MX      %10
                LDA     _calldesig_FA13+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _calldesig_FA13
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     #5
                PHA
                LDA     3,S
                STA     _fcc_fpr0
                LDA     5,S
                STA     _fcc_fpr0+2
                PHK
                PEA     _calldesig_L14-1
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
_calldesig_L14
                TAY
                TSC
                CLC
                ADC     #6
                TCS
                TYA
                TAX
                CMP     #10
                BNE     _calldesig_L12
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #6
                STA     1,S   ; fccstk d=0 b=1
_calldesig_L12
                LDA     sel
                BEQ     _calldesig_L16
                SEP     #$20
                MX      %10
                LDA     _calldesig_FA18+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _calldesig_FA18
                STA     _fcc_fpr0
                BRA     _calldesig_L17
_calldesig_L16
                SEP     #$20
                MX      %10
                LDA     _calldesig_FA19+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _calldesig_FA19
                STA     _fcc_fpr0
_calldesig_L17
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     #6
                PHA
                LDA     3,S
                STA     _fcc_fpr0
                LDA     5,S
                STA     _fcc_fpr0+2
                PHK
                PEA     _calldesig_L20-1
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
_calldesig_L20
                TAY
                TSC
                CLC
                ADC     #6
                TCS
                TYA
                TAX
                CMP     #12
                BNE     _calldesig_L15
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #6
                STA     1,S   ; fccstk d=0 b=1
_calldesig_L15
                LDA     sel
                BEQ     _calldesig_L22
                SEP     #$20
                MX      %10
                LDA     _calldesig_FA24+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _calldesig_FA24
                STA     _fcc_fpr0
                BRA     _calldesig_L23
_calldesig_L22
                SEP     #$20
                MX      %10
                LDA     _calldesig_FA25+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _calldesig_FA25
                STA     _fcc_fpr0
_calldesig_L23
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     #7
                PHA
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$86A0
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     7,S
                STA     _fcc_fpr0
                LDA     9,S
                STA     _fcc_fpr0+2
                PHK
                PEA     _calldesig_L26-1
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
_calldesig_L26
                TAY
                TSC
                CLC
                ADC     #10
                TCS
                TYA
                LDX     #34471
                STX     _fcc_long_b_lo
                LDX     #1
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BEQ     *+5
                BRL     _calldesig_L21
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _calldesig_L21
                LDA     sel
                BNE     _calldesig_L27
                SEP     #$20
                MX      %10
                LDA     _calldesig_FA29+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _calldesig_FA29
                STA     _fcc_fpr0
                BRA     _calldesig_L28
_calldesig_L27
                SEP     #$20
                MX      %10
                LDA     _calldesig_FA30+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _calldesig_FA30
                STA     _fcc_fpr0
_calldesig_L28
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     #7
                PHA
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$86A0
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     7,S
                STA     _fcc_fpr0
                LDA     9,S
                STA     _fcc_fpr0+2
                PHK
                PEA     _calldesig_L31-1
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
_calldesig_L31
                TAY
                TSC
                CLC
                ADC     #10
                TCS
                TYA
                LDX     #34457
                STX     _fcc_long_b_lo
                LDX     #1
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _calldesig_L21
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _calldesig_L21
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #6
                STA     1,S   ; fccstk d=0 b=1
_calldesig_L21
                LDA     sel
                BEQ     _calldesig_L32
                SEP     #$20
                MX      %10
                LDA     _calldesig_FA34+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _calldesig_FA34
                STA     _fcc_fpr0
                BRA     _calldesig_L33
_calldesig_L32
                SEP     #$20
                MX      %10
                LDA     _calldesig_FA35+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _calldesig_FA35
                STA     _fcc_fpr0
_calldesig_L33
                LDA     _fcc_fpr0+2
                STA     5,S   ; fccstk d=0 b=5
                LDA     _fcc_fpr0
                STA     3,S   ; fccstk d=0 b=3
                LDA     #3
                PHA
                LDA     _fcc_fpr0
                PHK
                PEA     _calldesig_L37-1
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
_calldesig_L37
                PLY
                TAX
                CMP     #6
                BNE     _calldesig_L36
                LDA     5,S   ; fccstk d=0 b=5
                STA     _fcc_fpr0+2
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0
                LDA     _fcc_fpr0
                CMP     _calldesig_FA38
                BNE     _calldesig_L36
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _calldesig_FA38+2
                REP     #$20
                MX      %00
                BNE     _calldesig_L36
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #6
                STA     1,S   ; fccstk d=0 b=1
_calldesig_L36
                LDA     sel
                BEQ     _calldesig_L40
                LDA     5,S   ; fccstk d=0 b=5
                STA     _fcc_fpr0+2
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0
                BRA     _calldesig_L41
_calldesig_L40
                SEP     #$20
                MX      %10
                LDA     _calldesig_FA42+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _calldesig_FA42
                STA     _fcc_fpr0
_calldesig_L41
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     #2
                PHA
                LDA     3,S
                STA     _fcc_fpr0
                LDA     5,S
                STA     _fcc_fpr0+2
                PHK
                PEA     _calldesig_L43-1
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
_calldesig_L43
                TAY
                TSC
                CLC
                ADC     #6
                TCS
                TYA
                TAX
                CMP     #4
                BNE     _calldesig_L39
                LDA     sel
                BEQ     _calldesig_L44
                SEP     #$20
                MX      %10
                LDA     _calldesig_FA46+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _calldesig_FA46
                STA     _fcc_fpr0
                BRA     _calldesig_L45
_calldesig_L44
                LDA     5,S   ; fccstk d=0 b=5
                STA     _fcc_fpr0+2
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0
_calldesig_L45
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     #2
                PHA
                LDA     3,S
                STA     _fcc_fpr0
                LDA     5,S
                STA     _fcc_fpr0+2
                PHK
                PEA     _calldesig_L47-1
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
_calldesig_L47
                TAY
                TSC
                CLC
                ADC     #6
                TCS
                TYA
                CMP     #$FFFE
                BNE     _calldesig_L39
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #6
                STA     1,S   ; fccstk d=0 b=1
_calldesig_L39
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
main_FRAMESIZE   EQU     6
main_STKGUARD    EQU     1
                FGX2_RELOC_COUNT 6
