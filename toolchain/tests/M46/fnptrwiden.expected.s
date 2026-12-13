                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from fnptrwiden.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT got
got            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #got_FRAMESIZE
                DO      got_STKGUARD
                BCC     got_stkovf
                CMP     _fcc_stkfloor
                BCS     got_stkok
got_stkovf       JMP     _fcc_stkoflow
                FIN
got_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      12+got_FRAMESIZE/256
                TSC
                CLC
                ADC     #12+got_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     12+got_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                FIN
                STA     _fcc_long_hi
                DO      10+got_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+got_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+got_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                LDX     #7
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _fnptrwiden_L0
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _fnptrwiden_L0
                DO      14+got_FRAMESIZE/256
                TSC
                CLC
                ADC     #14+got_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     14+got_FRAMESIZE,S   ; fccstk d=0 b=14 fs
                FIN
                STA     _fcc_ptr
                DO      16+got_FRAMESIZE/256
                TSC
                CLC
                ADC     #16+got_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     16+got_FRAMESIZE,S   ; fccstk d=0 b=16 fs
                FIN
                STA     _fcc_ptr+2
                LDA     [_fcc_ptr]
                AND     #$00FF
                TAX
                CMP     #113
                BNE     _fnptrwiden_L0
                DO      6+got_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+got_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+got_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_ptr
                DO      8+got_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+got_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+got_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_ptr+2
                LDA     [_fcc_ptr]
                AND     #$00FF
                TAX
                CMP     #112
                BNE     _fnptrwiden_L0
                LDA     #1
                BRA     _fnptrwiden_L1
_fnptrwiden_L0
                LDA     #0
_fnptrwiden_L1
                TAY
                TSC
                CLC
                ADC     #got_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
got_FRAMESIZE   EQU     0
got_STKGUARD    EQU     0
                FGX2_EXPORT rnd
rnd            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #rnd_FRAMESIZE
                DO      rnd_STKGUARD
                BCC     rnd_stkovf
                CMP     _fcc_stkfloor
                BCS     rnd_stkok
rnd_stkovf       JMP     _fcc_stkoflow
                FIN
rnd_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+rnd_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+rnd_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+rnd_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                TAY
                TSC
                CLC
                ADC     #rnd_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
rnd_FRAMESIZE   EQU     0
rnd_STKGUARD    EQU     0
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
                LDA     #7
                STA     1,S   ; fccstk d=0 b=1
                LDA     #0
                STA     3,S   ; fccstk d=0 b=3
                SEP     #$20
                MX      %10
                LDA     op+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     op
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                PHA
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #_fnptrwiden_S1
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     9,S   ; fccstk d=8 b=1
                LDX     #0
                STX     _fcc_long_hi
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #_fnptrwiden_S0
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     13,S
                STA     _fcc_fpr0
                LDA     15,S
                STA     _fcc_fpr0+2
                PHK
                PEA     _fnptrwiden_L3-1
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
_fnptrwiden_L3
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                BEQ     _fnptrwiden_L2
                LDA     3,S   ; fccstk d=0 b=3
                CLC
                ADC     #20
                STA     3,S   ; fccstk d=0 b=3
_fnptrwiden_L2
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #_fnptrwiden_S1
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     5,S   ; fccstk d=4 b=1
                LDX     #0
                STX     _fcc_long_hi
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #_fnptrwiden_S0
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     o+2
                STA     _fcc_fpr0+2
                LDA     o+0
                STA     _fcc_fpr0
                PHK
                PEA     _fnptrwiden_L5-1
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
_fnptrwiden_L5
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                BEQ     _fnptrwiden_L4
                LDA     3,S   ; fccstk d=0 b=3
                CLC
                ADC     #2
                STA     3,S   ; fccstk d=0 b=3
_fnptrwiden_L4
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #_fnptrwiden_S1
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     5,S   ; fccstk d=4 b=1
                LDX     #0
                STX     _fcc_long_hi
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #_fnptrwiden_S0
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL got
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                BEQ     _fnptrwiden_L6
                LDA     3,S   ; fccstk d=0 b=3
                TAX
                CLC
                ADC     #10
                STA     3,S   ; fccstk d=0 b=3
_fnptrwiden_L6
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$0007
                PHA
                FGX2_FARCALL rnd
                PLY
                TAX
                CMP     #7
                BNE     _fnptrwiden_L7
                LDA     3,S   ; fccstk d=0 b=3
                TAX
                CLC
                ADC     #10
                STA     3,S   ; fccstk d=0 b=3
_fnptrwiden_L7
                LDA     3,S   ; fccstk d=0 b=3
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     4
main_STKGUARD    EQU     1
                FGX2_RELOC_COUNT 6
