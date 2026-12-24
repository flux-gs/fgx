                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from fnptrwiden.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT got
got            ENT
                PEI     _fcc_fb
                TSC
got_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     12+got_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                STA     _fcc_long_hi
                LDA     10+got_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                LDX     #7
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _fnptrwiden_L0
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _fnptrwiden_L0
                LDA     14+got_FRAMESIZE,S   ; fccstk d=0 b=14 fs
                STA     _fcc_ptr
                LDA     16+got_FRAMESIZE,S   ; fccstk d=0 b=16 fs
                STA     _fcc_ptr+2
                LDA     [_fcc_ptr]
                AND     #$00FF
                CMP     #113
                BNE     _fnptrwiden_L0
                LDA     6+got_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_ptr
                LDA     8+got_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_ptr+2
                LDA     [_fcc_ptr]
                AND     #$00FF
                CMP     #112
                BNE     _fnptrwiden_L0
                LDA     #1
                BRA     _fnptrwiden_L1
_fnptrwiden_L0
                LDA     #0
_fnptrwiden_L1
                TAY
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
rnd_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     6+rnd_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
rnd_FRAMESIZE   EQU     0
rnd_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                TSC
                SEC
                SBC     #main_FRAMESIZE
                BCC     main_stkovf
                CMP     _fcc_stkfloor
                BCS     main_stkok
main_stkovf       JMP     _fcc_stkoflow
main_stkok        TCS
                LDA     #7
                STA     1,S   ; fccstk d=0 b=1
                LDA     #0
                STA     3,S   ; fccstk d=0 b=3
                LDA     op+2
                STA     _fcc_fpr0+2
                LDA     op
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                PHA
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_fnptrwiden_S1
                PEI     _fcc_fpr0+2
                PHA
                LDA     9,S   ; fccstk d=8 b=1
                LDX     #0
                STX     _fcc_long_hi
                PEI     _fcc_long_hi
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_fnptrwiden_S0
                PEI     _fcc_fpr0+2
                PHA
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
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_fnptrwiden_S1
                PEI     _fcc_fpr0+2
                PHA
                LDA     5,S   ; fccstk d=4 b=1
                LDX     #0
                STX     _fcc_long_hi
                PEI     _fcc_long_hi
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_fnptrwiden_S0
                PEI     _fcc_fpr0+2
                PHA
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
                INC
                INC
                STA     3,S   ; fccstk d=0 b=3
_fnptrwiden_L4
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_fnptrwiden_S1
                PEI     _fcc_fpr0+2
                PHA
                LDA     5,S   ; fccstk d=4 b=1
                LDX     #0
                STX     _fcc_long_hi
                PEI     _fcc_long_hi
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_fnptrwiden_S0
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL got
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                BEQ     _fnptrwiden_L6
                LDA     3,S   ; fccstk d=0 b=3
                CLC
                ADC     #10
                STA     3,S   ; fccstk d=0 b=3
_fnptrwiden_L6
                STZ     _fcc_long_hi
                LDA     #$0007
                PHA
                FGX2_FARCALL rnd
                PLY
                CMP     #7
                BNE     _fnptrwiden_L7
                LDA     3,S   ; fccstk d=0 b=3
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
                TYA
                RTL
main_FRAMESIZE   EQU     4
main_STKGUARD    EQU     1
                FGX2_RELOC_COUNT 6
