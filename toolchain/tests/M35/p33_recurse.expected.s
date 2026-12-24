                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from p33_recurse.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT fib
fib            ENT
                TSC
                SEC
                SBC     #fib_FRAMESIZE
                BCC     fib_stkovf
                CMP     _fcc_stkfloor
                BCS     fib_stkok
fib_stkovf       JMP     _fcc_stkoflow
fib_stkok        TCS
                LDA     4+fib_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                SEC
                SBC     #2
                BVC     _p33_recurse_L1
                EOR     #$8000
_p33_recurse_L1
                BPL     _p33_recurse_L0
                LDA     4+fib_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                TAY
                TSC
                CLC
                ADC     #fib_FRAMESIZE
                TCS
                TYA
                RTL
_p33_recurse_L0
                LDA     4+fib_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                DEC
                PHA
                FGX2_FARCALL fib
                PLY
                STA     1,S   ; fccstk d=0 b=1
                LDA     4+fib_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                DEC
                DEC
                PHA
                FGX2_FARCALL fib
                PLY
                STA     3,S   ; fccstk d=0 b=3
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     3,S   ; fccstk d=0 b=3
                TAY
                TSC
                CLC
                ADC     #fib_FRAMESIZE
                TCS
                TYA
                RTL
fib_FRAMESIZE   EQU     4
fib_STKGUARD    EQU     1
                FGX2_EXPORT fact
fact            ENT
                TSC
                SEC
                SBC     #fact_FRAMESIZE
                BCC     fact_stkovf
                CMP     _fcc_stkfloor
                BCS     fact_stkok
fact_stkovf       JMP     _fcc_stkoflow
fact_stkok        TCS
                LDA     4+fact_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_tmp_b
                LDA     #1
                SEC
                SBC     _fcc_tmp_b
                BVC     _p33_recurse_L3
                EOR     #$8000
_p33_recurse_L3
                BMI     _p33_recurse_L2
                LDA     #1
                TAY
                TSC
                CLC
                ADC     #fact_FRAMESIZE
                TCS
                TYA
                RTL
_p33_recurse_L2
                LDA     4+fact_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     1,S   ; fccstk d=0 b=1
                PHA
                LDA     6+fact_FRAMESIZE,S   ; fccstk d=2 b=4 fs
                SEC
                SBC     #1
                PHA
                FGX2_FARCALL fact
                PLY
                STA     _fcc_tmp_b
                PLA
                JSR     _fcc_mul16
                TAY
                TSC
                CLC
                ADC     #fact_FRAMESIZE
                TCS
                TYA
                RTL
fact_FRAMESIZE   EQU     2
fact_STKGUARD    EQU     1
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
main_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #10
                PHA
                FGX2_FARCALL fib
                PLY
                CMP     #55
                BEQ     _p33_recurse_L4
                LDA     #1
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_p33_recurse_L4
                LDA     #5
                PHA
                FGX2_FARCALL fact
                PLY
                CMP     #120
                BEQ     _p33_recurse_L5
                LDA     #2
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_p33_recurse_L5
                LDA     #15
                PHA
                FGX2_FARCALL fib
                PLY
                CMP     #610
                BEQ     _p33_recurse_L6
                LDA     #3
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_p33_recurse_L6
                LDA     #42
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 10
