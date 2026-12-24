                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from scanf.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT _scanf_mag
_scanf_mag            ENT
                PEI     _fcc_fb
                TSC
                DO      _scanf_mag_STKGUARD
                BCC     _scanf_mag_stkovf
                CMP     _fcc_stkfloor
                BCS     _scanf_mag_stkok
_scanf_mag_stkovf       JMP     _fcc_stkoflow
                FIN
_scanf_mag_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                DO      12+_scanf_mag_FRAMESIZE/256
                TSC
                CLC
                ADC     #12+_scanf_mag_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     12+_scanf_mag_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                FIN
                STA     _fcc_q3
                DO      10+_scanf_mag_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+_scanf_mag_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+_scanf_mag_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                STA     _fcc_q2
                DO      8+_scanf_mag_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+_scanf_mag_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+_scanf_mag_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_long_hi
                DO      6+_scanf_mag_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+_scanf_mag_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+_scanf_mag_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #0
                JSR     _fcc_long_from_int
                FGX2_FARCALL _fcc_dfroml
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                LDX     _fcc_q2
                STX     _fcc_qb2
                LDX     _fcc_q3
                STX     _fcc_qb3
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_dcmp
                BMI     _scanf_L2
                LDA     #0
                BRA     _scanf_L3
_scanf_L2
                LDA     #1
_scanf_L3
                CMP     #0
                BEQ     _scanf_L0
                DO      12+_scanf_mag_FRAMESIZE/256
                TSC
                CLC
                ADC     #12+_scanf_mag_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     12+_scanf_mag_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                FIN
                STA     _fcc_q3
                DO      10+_scanf_mag_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+_scanf_mag_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+_scanf_mag_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                STA     _fcc_q2
                DO      8+_scanf_mag_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+_scanf_mag_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+_scanf_mag_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_long_hi
                DO      6+_scanf_mag_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+_scanf_mag_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+_scanf_mag_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                TAY
                LDA     _fcc_q3
                EOR     #$8000
                STA     _fcc_q3
                TYA
                BRA     _scanf_L1
_scanf_L0
                DO      12+_scanf_mag_FRAMESIZE/256
                TSC
                CLC
                ADC     #12+_scanf_mag_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     12+_scanf_mag_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                FIN
                STA     _fcc_q3
                DO      10+_scanf_mag_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+_scanf_mag_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+_scanf_mag_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                STA     _fcc_q2
                DO      8+_scanf_mag_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+_scanf_mag_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+_scanf_mag_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_long_hi
                DO      6+_scanf_mag_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+_scanf_mag_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+_scanf_mag_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
_scanf_L1
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_scanf_mag_FRAMESIZE   EQU     0
_scanf_mag_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                PEI     _fcc_img16
                PEI     _fcc_img17
                TSC
                SEC
                SBC     #main_FRAMESIZE-4
                DO      main_STKGUARD
                BCC     main_stkovf
                CMP     _fcc_stkfloor
                BCS     main_stkok
main_stkovf       JMP     _fcc_stkoflow
                FIN
main_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #6
                PEI     _fcc_fpr0+2
                PHA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #4
                PEI     _fcc_fpr0+2
                PHA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                INC
                INC
                PEI     _fcc_fpr0+2
                PHA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_scanf_S1
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_scanf_S0
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL sscanf
                TAY
                TSC
                CLC
                ADC     #24
                TCS
                TYA
                STA     9,S   ; fccstk d=0 b=9
                TAX
                CMP     #4
                BNE     _scanf_L5
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CMP     #12
                BNE     _scanf_L5
                LDA     3,S   ; fccstk d=0 b=3
                CMP     #$FFDE
                BNE     _scanf_L5
                LDA     5,S   ; fccstk d=0 b=5
                TAX
                CMP     #63
                BNE     _scanf_L5
                LDA     7,S   ; fccstk d=0 b=7
                TAX
                CMP     #255
                BEQ     _scanf_L4
_scanf_L5
                LDA     #1
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_scanf_L4
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #14
                PEI     _fcc_fpr0+2
                PHA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #10
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_scanf_S3
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_scanf_S2
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL sscanf
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                STA     9,S   ; fccstk d=0 b=9
                TAX
                CMP     #2
                BNE     _scanf_L7
                LDA     13,S   ; fccstk d=0 b=13
                STA     _fcc_long_hi
                LDA     11,S   ; fccstk d=0 b=11
                LDX     #4464
                STX     _fcc_long_b_lo
                LDX     #1
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _scanf_L7
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _scanf_L7
                LDA     15,S   ; fccstk d=0 b=15
                CMP     #$FFFB
                BEQ     _scanf_L6
_scanf_L7
                LDA     #2
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_scanf_L6
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                INC
                INC
                PEI     _fcc_fpr0+2
                PHA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_scanf_S5
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_scanf_S4
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL sscanf
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                STA     9,S   ; fccstk d=0 b=9
                TAX
                CMP     #2
                BNE     _scanf_L9
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CMP     #123
                BNE     _scanf_L9
                LDA     3,S   ; fccstk d=0 b=3
                TAX
                CMP     #45
                BEQ     _scanf_L8
_scanf_L9
                LDA     #3
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_scanf_L8
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_scanf_S7
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_scanf_S6
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL sscanf
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                STA     9,S   ; fccstk d=0 b=9
                TAX
                CMP     #1
                BNE     _scanf_L11
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CMP     #8
                BEQ     _scanf_L10
_scanf_L11
                LDA     #4
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_scanf_L10
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #16
                PEI     _fcc_fpr0+2
                PHA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #42
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_scanf_S9
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_scanf_S8
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL sscanf
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                STA     9,S   ; fccstk d=0 b=9
                TAX
                CMP     #2
                BNE     _scanf_L13
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #42
                PHA
                LDA     #0
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                TAX
                CMP     #104
                BNE     _scanf_L13
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #42
                PHA
                LDA     #4
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                TAX
                CMP     #111
                BNE     _scanf_L13
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #42
                PHA
                LDA     #5
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                BNE     _scanf_L13
                LDA     17,S   ; fccstk d=0 b=17
                AND     #$00FF
                TAX
                CMP     #120
                BEQ     _scanf_L12
_scanf_L13
                LDA     #5
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_scanf_L12
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PEI     _fcc_fpr0+2
                PHA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #58
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_scanf_S11
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_scanf_S10
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL sscanf
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                STA     9,S   ; fccstk d=0 b=9
                TAX
                CMP     #2
                BNE     _scanf_L15
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #58
                PHA
                LDA     #2
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                TAX
                CMP     #99
                BNE     _scanf_L15
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #58
                PHA
                LDA     #3
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                BNE     _scanf_L15
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CMP     #123
                BEQ     _scanf_L14
_scanf_L15
                LDA     #6
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_scanf_L14
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                INC
                INC
                PEI     _fcc_fpr0+2
                PHA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_scanf_S13
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_scanf_S12
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL sscanf
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                STA     9,S   ; fccstk d=0 b=9
                TAX
                CMP     #2
                BNE     _scanf_L17
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CMP     #1
                BNE     _scanf_L17
                LDA     3,S   ; fccstk d=0 b=3
                TAX
                CMP     #2
                BEQ     _scanf_L16
_scanf_L17
                LDA     #7
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_scanf_L16
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #18
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_scanf_S15
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_scanf_S14
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL sscanf
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                STA     9,S   ; fccstk d=0 b=9
                TAX
                CMP     #1
                BNE     _scanf_L19
                LDA     21,S   ; fccstk d=0 b=21
                STA     _fcc_long_hi
                LDA     19,S   ; fccstk d=0 b=19
                PEI     _fcc_long_hi
                PHA
                LDA     #$4020
                STA     _fcc_long_hi
                STZ     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_fne
                CMP     #0
                BEQ     _scanf_L18
_scanf_L19
                LDA     #8
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_scanf_L18
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #18
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_scanf_S17
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_scanf_S16
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL sscanf
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                STA     9,S   ; fccstk d=0 b=9
                TAX
                CMP     #1
                BNE     _scanf_L21
                LDA     21,S   ; fccstk d=0 b=21
                STA     _fcc_long_hi
                LDA     19,S   ; fccstk d=0 b=19
                PEI     _fcc_long_hi
                PHA
                LDA     #$447A
                STA     _fcc_long_hi
                STZ     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_fne
                CMP     #0
                BEQ     _scanf_L20
_scanf_L21
                LDA     #9
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_scanf_L20
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #18
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_scanf_S19
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_scanf_S18
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL sscanf
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                STA     9,S   ; fccstk d=0 b=9
                TAX
                CMP     #1
                BNE     _scanf_L23
                LDA     21,S   ; fccstk d=0 b=21
                STA     _fcc_long_hi
                LDA     19,S   ; fccstk d=0 b=19
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #$3EC0
                STA     _fcc_long_hi
                LDA     #$0000
                JSR     _fcc_fneg
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_fne
                CMP     #0
                BEQ     _scanf_L22
_scanf_L23
                LDA     #10
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_scanf_L22
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #22
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_scanf_S21
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_scanf_S20
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL sscanf
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                STA     9,S   ; fccstk d=0 b=9
                TAX
                CMP     #1
                BNE     _scanf_L25
                LDA     29,S   ; fccstk d=0 b=29
                STA     _fcc_q3
                LDA     27,S   ; fccstk d=0 b=27
                STA     _fcc_q2
                LDA     25,S   ; fccstk d=0 b=25
                STA     _fcc_long_hi
                LDA     23,S   ; fccstk d=0 b=23
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #16313
                STA     _fcc_q3
                LDA     #39321
                STA     _fcc_q2
                LDA     #39321
                STA     _fcc_long_hi
                LDA     #39322
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                LDX     _fcc_q2
                STX     _fcc_qb2
                LDX     _fcc_q3
                STX     _fcc_qb3
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_dcmp
                BNE     _scanf_L26
                LDA     #0
                BRA     _scanf_L27
_scanf_L26
                LDA     #1
_scanf_L27
                CMP     #0
                BEQ     _scanf_L24
_scanf_L25
                LDA     #11
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_scanf_L24
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #22
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_scanf_S23
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_scanf_S22
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL sscanf
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                STA     9,S   ; fccstk d=0 b=9
                TAX
                CMP     #1
                BEQ     *+5
                BRL     _scanf_L29
                LDA     29,S   ; fccstk d=0 b=29
                STA     _fcc_q3
                LDA     27,S   ; fccstk d=0 b=27
                STA     _fcc_q2
                LDA     25,S   ; fccstk d=0 b=25
                STA     _fcc_long_hi
                LDA     23,S   ; fccstk d=0 b=23
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #16877
                STA     _fcc_q3
                LDA     #37932
                STA     _fcc_q2
                LDA     #36870
                STA     _fcc_long_hi
                LDA     #28312
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                LDX     _fcc_q2
                STX     _fcc_qb2
                LDX     _fcc_q3
                STX     _fcc_qb3
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_dsub
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL _scanf_mag
                PLY
                PLY
                PLY
                PLY
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #16048
                STA     _fcc_q3
                LDA     #50935
                STA     _fcc_q2
                LDA     #41141
                STA     _fcc_long_hi
                LDA     #60813
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                LDX     _fcc_q2
                STX     _fcc_qb2
                LDX     _fcc_q3
                STX     _fcc_qb3
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_dcmp
                CMP     #1
                BEQ     _scanf_L30
                LDA     #0
                BRA     _scanf_L31
_scanf_L30
                LDA     #1
_scanf_L31
                CMP     #0
                BEQ     _scanf_L28
_scanf_L29
                LDA     #12
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_scanf_L28
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #22
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_scanf_S25
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_scanf_S24
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL sscanf
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                STA     9,S   ; fccstk d=0 b=9
                TAX
                CMP     #1
                BEQ     *+5
                BRL     _scanf_L33
                LDA     29,S   ; fccstk d=0 b=29
                STA     _fcc_q3
                LDA     27,S   ; fccstk d=0 b=27
                STA     _fcc_q2
                LDA     25,S   ; fccstk d=0 b=25
                STA     _fcc_long_hi
                LDA     23,S   ; fccstk d=0 b=23
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #16228
                STA     _fcc_q3
                LDA     #31457
                STA     _fcc_q2
                LDA     #18350
                STA     _fcc_long_hi
                LDA     #5243
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                LDX     _fcc_q2
                STX     _fcc_qb2
                LDX     _fcc_q3
                STX     _fcc_qb3
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_dadd
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL _scanf_mag
                PLY
                PLY
                PLY
                PLY
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #15410
                STA     _fcc_q3
                LDA     #29277
                STA     _fcc_q2
                LDA     #53714
                STA     _fcc_long_hi
                LDA     #17324
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                LDX     _fcc_q2
                STX     _fcc_qb2
                LDX     _fcc_q3
                STX     _fcc_qb3
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_dcmp
                CMP     #1
                BEQ     _scanf_L34
                LDA     #0
                BRA     _scanf_L35
_scanf_L34
                LDA     #1
_scanf_L35
                CMP     #0
                BEQ     _scanf_L32
_scanf_L33
                LDA     #13
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_scanf_L32
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #30
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_scanf_S26
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_scanf_S18
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL sscanf
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                STA     9,S   ; fccstk d=0 b=9
                TAX
                CMP     #1
                BNE     _scanf_L37
                LDA     37,S   ; fccstk d=0 b=37
                STA     _fcc_q3
                LDA     35,S   ; fccstk d=0 b=35
                STA     _fcc_q2
                LDA     33,S   ; fccstk d=0 b=33
                STA     _fcc_long_hi
                LDA     31,S   ; fccstk d=0 b=31
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #16344
                STA     _fcc_q3
                STZ     _fcc_q2
                STZ     _fcc_long_hi
                LDA     #0
                TAY
                LDA     _fcc_q3
                EOR     #$8000
                STA     _fcc_q3
                TYA
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                LDX     _fcc_q2
                STX     _fcc_qb2
                LDX     _fcc_q3
                STX     _fcc_qb3
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_dcmp
                BNE     _scanf_L38
                LDA     #0
                BRA     _scanf_L39
_scanf_L38
                LDA     #1
_scanf_L39
                CMP     #0
                BEQ     _scanf_L36
_scanf_L37
                LDA     #14
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_scanf_L36
                LDA     #99
                STA     1,S   ; fccstk d=0 b=1
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_scanf_S28
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_scanf_S27
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL sscanf
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                CMP     #$FFFF
                BNE     _scanf_L41
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CMP     #99
                BEQ     _scanf_L40
_scanf_L41
                LDA     #15
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_scanf_L40
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_scanf_S28
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_scanf_S29
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL sscanf
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                BNE     _scanf_L43
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CMP     #99
                BEQ     _scanf_L42
_scanf_L43
                LDA     #16
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_scanf_L42
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_scanf_S31
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_scanf_S30
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL fopen
                PLY
                PLY
                PLY
                PLY
                LDA     _fcc_fpr0+2
                STA     _fcc_img17
                LDA     _fcc_fpr0
                STA     _fcc_img16
                LDA     _fcc_img17
                AND     #$00FF
                ORA     _fcc_img16
                BNE     _scanf_L44
                LDA     #17
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_scanf_L44
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_scanf_S32
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL fputs
                PLY
                PLY
                PLY
                PLY
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                FGX2_FARCALL fclose
                PLY
                PLY
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_scanf_S33
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_scanf_S30
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL fopen
                PLY
                PLY
                PLY
                PLY
                LDA     _fcc_fpr0+2
                STA     _fcc_img17
                LDA     _fcc_fpr0
                STA     _fcc_img16
                LDA     _fcc_img17
                AND     #$00FF
                ORA     _fcc_img16
                BNE     _scanf_L45
                LDA     #18
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_scanf_L45
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #22
                PEI     _fcc_fpr0+2
                PHA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_scanf_S34
                PEI     _fcc_fpr0+2
                PHA
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                FGX2_FARCALL fscanf
                TAY
                TSC
                CLC
                ADC     #16
                TCS
                TYA
                STA     9,S   ; fccstk d=0 b=9
                TAX
                CMP     #2
                BNE     _scanf_L47
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CMP     #42
                BNE     _scanf_L47
                LDA     29,S   ; fccstk d=0 b=29
                STA     _fcc_q3
                LDA     27,S   ; fccstk d=0 b=27
                STA     _fcc_q2
                LDA     25,S   ; fccstk d=0 b=25
                STA     _fcc_long_hi
                LDA     23,S   ; fccstk d=0 b=23
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #16394
                STA     _fcc_q3
                STZ     _fcc_q2
                STZ     _fcc_long_hi
                STZ     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                LDX     _fcc_q2
                STX     _fcc_qb2
                LDX     _fcc_q3
                STX     _fcc_qb3
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                PLA
                STA     _fcc_q2
                PLA
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_dcmp
                BNE     _scanf_L48
                LDA     #0
                BRA     _scanf_L49
_scanf_L48
                LDA     #1
_scanf_L49
                CMP     #0
                BEQ     _scanf_L46
_scanf_L47
                LDA     #19
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRL     main_bandx
_scanf_L46
                LDA     [_fcc_img16]
                DEC
                STA     [_fcc_img16]
                BMI     _scanf_L51
                LDY     #2
                LDA     [_fcc_img16],Y
                STA     _fcc_tmp_b
                INC
                STA     [_fcc_img16],Y
                LDY     #4
                LDA     [_fcc_img16],Y
                STA     _fcc_fpr0+2
                LDA     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                BRA     _scanf_L52
_scanf_L51
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                FGX2_FARCALL _filbuf
                PLY
                PLY
_scanf_L52
                TAX
                CMP     #10
                BEQ     _scanf_L50
                LDA     #20
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRA     main_bandx
_scanf_L50
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_scanf_S28
                PEI     _fcc_fpr0+2
                PHA
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                FGX2_FARCALL fscanf
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                CMP     #$FFFF
                BEQ     _scanf_L53
                LDA     #21
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                BRA     main_bandx
_scanf_L53
                LDA     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img16
                FGX2_FARCALL fclose
                PLY
                PLY
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_scanf_S30
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL unlink
                PLY
                PLY
                LDA     #42
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
main_bandx
                PLA
                STA     _fcc_img17
                PLA
                STA     _fcc_img16
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     78
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 39
