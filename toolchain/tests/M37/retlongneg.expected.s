                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from retlongneg.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT retneg
retneg            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #retneg_FRAMESIZE
                DO      retneg_STKGUARD
                BCC     retneg_stkovf
                CMP     _fcc_stkfloor
                BCS     retneg_stkok
retneg_stkovf       JMP     _fcc_stkoflow
                FIN
retneg_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+retneg_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+retneg_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+retneg_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                CMP     #0
                BEQ     _retlongneg_L0
                LDA     #$FFFF
                JSR     _fcc_long_from_int
                TAY
                TSC
                CLC
                ADC     #retneg_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_retlongneg_L0
                LDA     #65
                JSR     _fcc_long_from_int
                TAY
                TSC
                CLC
                ADC     #retneg_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
retneg_FRAMESIZE   EQU     0
retneg_STKGUARD    EQU     0
                FGX2_EXPORT retbig
retbig            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #retbig_FRAMESIZE
                DO      retbig_STKGUARD
                BCC     retbig_stkovf
                CMP     _fcc_stkfloor
                BCS     retbig_stkok
retbig_stkovf       JMP     _fcc_stkoflow
                FIN
retbig_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$86A0
                TAY
                TSC
                CLC
                ADC     #retbig_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
retbig_FRAMESIZE   EQU     0
retbig_STKGUARD    EQU     0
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
                FGX2_FARCALL retneg
                PLY
                LDX     #65535
                STX     _fcc_long_b_lo
                LDX     #65535
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _retlongneg_L2
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _retlongneg_L1
_retlongneg_L2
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
_retlongneg_L1
                LDA     #1
                PHA
                FGX2_FARCALL retneg
                PLY
                LDX     #0
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                LDA     _fcc_long_hi
                SBC     _fcc_long_b_hi
                BVC     _retlongneg_L4
                EOR     #$8000
_retlongneg_L4
                BMI     _retlongneg_L3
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
_retlongneg_L3
                LDA     #0
                PHA
                FGX2_FARCALL retneg
                PLY
                LDX     #65
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _retlongneg_L6
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _retlongneg_L5
_retlongneg_L6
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
_retlongneg_L5
                FGX2_FARCALL retbig
                LDX     #34464
                STX     _fcc_long_b_lo
                LDX     #1
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _retlongneg_L8
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _retlongneg_L7
_retlongneg_L8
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
_retlongneg_L7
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
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 8
