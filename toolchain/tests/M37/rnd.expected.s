                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from rnd.c
;---------------------------------------

                MX      %00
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
                LDA     #1
                PHA
                FGX2_FARCALL srand
                PLY
                FGX2_FARCALL rand
                TAX
                CMP     #16838
                BEQ     _rnd_L0
                LDA     #1
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_rnd_L0
                FGX2_FARCALL rand
                TAX
                CMP     #5758
                BEQ     _rnd_L1
                LDA     #2
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_rnd_L1
                FGX2_FARCALL rand
                TAX
                CMP     #10113
                BEQ     _rnd_L2
                LDA     #3
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_rnd_L2
                LDA     #7
                PHA
                FGX2_FARCALL srandom
                PLY
                FGX2_FARCALL random
                STA     1,S   ; fccstk d=0 b=1
                TAY
                LDA     _fcc_long_hi
                STA     3,S   ; fccstk d=0 b=3
                TYA
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_long_hi
                LDA     1,S   ; fccstk d=0 b=1
                LDX     #9806
                STX     _fcc_long_b_lo
                LDX     #19564
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _rnd_L4
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _rnd_L3
_rnd_L4
                LDA     #4
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_rnd_L3
                FGX2_FARCALL random
                STA     1,S   ; fccstk d=0 b=1
                TAY
                LDA     _fcc_long_hi
                STA     3,S   ; fccstk d=0 b=3
                TYA
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_long_hi
                LDA     1,S   ; fccstk d=0 b=1
                LDX     #22674
                STX     _fcc_long_b_lo
                LDX     #10868
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _rnd_L6
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _rnd_L5
_rnd_L6
                LDA     #5
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_rnd_L5
                LDA     #42
                PHA
                FGX2_FARCALL srand
                PLY
                FGX2_FARCALL rand
                CMP     #$8000
                ROR
                CMP     #$8000
                ROR
                CMP     #$8000
                ROR
                CMP     #$8000
                ROR
                CMP     #$8000
                ROR
                PHA
                FGX2_FARCALL rand
                CMP     #$8000
                ROR
                CMP     #$8000
                ROR
                CMP     #$8000
                ROR
                CMP     #$8000
                ROR
                CMP     #$8000
                ROR
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                PHA
                FGX2_FARCALL abs
                PLY
                LDX     #80
                STX     _fcc_tmp_b
                JSR     _fcc_mods16
                TAX
                SEC
                SBC     #80
                BVC     _rnd_L8
                EOR     #$8000
_rnd_L8
                BMI     _rnd_L7
                LDA     #6
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_rnd_L7
                LDA     #$FFF9
                PHA
                FGX2_FARCALL abs
                PLY
                TAX
                CMP     #7
                BNE     _rnd_L10
                LDA     #7
                PHA
                FGX2_FARCALL abs
                PLY
                TAX
                CMP     #7
                BEQ     _rnd_L9
_rnd_L10
                LDA     #7
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_rnd_L9
                LDA     #42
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
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 15
