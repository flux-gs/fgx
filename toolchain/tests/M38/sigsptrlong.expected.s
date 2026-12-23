                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from sigsptrlong.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
                PHA
                PHA
                DO      main_STKGUARD
                BCC     main_stkovf
                CMP     _fcc_stkfloor
                BCS     main_stkok
main_stkovf       JMP     _fcc_stkoflow
                FIN
main_stkok
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #buf
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0+2
                STA     3,S   ; fccstk d=0 b=3
                LDA     _fcc_fpr0
                STA     1,S   ; fccstk d=0 b=1
                LDA     _fcc_fpr0+2
                AND     #$00FF
                STA     _fcc_long_hi
                LDA     _fcc_fpr0
                PEI     _fcc_long_hi
                PHA
                LDA     _fcc_fpr0+2
                AND     #$00FF
                STA     _fcc_long_hi
                LDA     _fcc_fpr0
                PEI     _fcc_long_hi
                PHA
                FGX2_FARCALL same
                PLY
                PLY
                PLY
                PLY
                PLX
                PLX
                RTL
main_FRAMESIZE   EQU     4
main_STKGUARD    EQU     0
                FGX2_EXPORT same
same            ENT
                DO      same_STKGUARD
                BCC     same_stkovf
                CMP     _fcc_stkfloor
                BCS     same_stkok
same_stkovf       JMP     _fcc_stkoflow
                FIN
same_stkok
                DO      6+same_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+same_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+same_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_long_hi
                DO      4+same_FRAMESIZE/256
                TSC
                CLC
                ADC     #4+same_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     4+same_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                FIN
                PEI     _fcc_long_hi
                PHA
                DO      14+same_FRAMESIZE/256
                TSC
                CLC
                ADC     #14+same_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     14+same_FRAMESIZE,S   ; fccstk d=4 b=10 fs
                FIN
                STA     _fcc_long_hi
                DO      12+same_FRAMESIZE/256
                TSC
                CLC
                ADC     #12+same_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     12+same_FRAMESIZE,S   ; fccstk d=4 b=8 fs
                FIN
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                CMP     _fcc_long_b_lo
                BNE     _sigsptrlong_L0
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _sigsptrlong_L0
                LDA     #42
                BRA     _sigsptrlong_L1
_sigsptrlong_L0
                LDA     #7
_sigsptrlong_L1
                RTL
same_FRAMESIZE   EQU     0
same_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 4
