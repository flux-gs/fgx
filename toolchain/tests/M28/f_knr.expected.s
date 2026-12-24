                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from f_knr.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT scale
scale            ENT
scale_stkok
                LDA     10+scale_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                STA     _fcc_q3
                LDA     8+scale_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_q2
                LDA     6+scale_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_long_hi
                LDA     4+scale_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                FGX2_FARCALL _fcc_dtof
                STA     4+scale_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                TAY
                LDA     _fcc_long_hi
                STA     6+scale_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                TYA
                LDA     6+scale_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_long_hi
                LDA     4+scale_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     16+scale_FRAMESIZE,S   ; fccstk d=4 b=12 fs
                JSR     _fcc_itof
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_fmul
                JSR     _fcc_ftoi
                RTL
scale_FRAMESIZE   EQU     0
scale_STKGUARD    EQU     0
                FGX2_EXPORT dpar
dpar            ENT
                PEI     _fcc_fb
                TSC
dpar_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     12+dpar_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                STA     _fcc_q3
                LDA     10+dpar_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                STA     _fcc_q2
                LDA     8+dpar_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_long_hi
                LDA     6+dpar_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     20+dpar_FRAMESIZE,S   ; fccstk d=8 b=12 fs
                STA     _fcc_q3
                LDA     18+dpar_FRAMESIZE,S   ; fccstk d=8 b=10 fs
                STA     _fcc_q2
                LDA     16+dpar_FRAMESIZE,S   ; fccstk d=8 b=8 fs
                STA     _fcc_long_hi
                LDA     14+dpar_FRAMESIZE,S   ; fccstk d=8 b=6 fs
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
                FGX2_FARCALL _fcc_dtol
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
dpar_FRAMESIZE   EQU     0
dpar_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
main_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                PEA     4
                LDA     #16388
                STA     _fcc_q3
                STZ     _fcc_q2
                STZ     _fcc_long_hi
                LDA     #0
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL scale
                TAY
                TSC
                CLC
                ADC     #10
                TCS
                TYA
                CMP     #10
                BEQ     _f_knr_L0
                LDA     #1
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_f_knr_L0
                PEA     84
                LDA     #16352
                STA     _fcc_q3
                STZ     _fcc_q2
                STZ     _fcc_long_hi
                LDA     #0
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL scale
                TAY
                TSC
                CLC
                ADC     #10
                TCS
                TYA
                CMP     #42
                BEQ     _f_knr_L1
                LDA     #2
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_f_knr_L1
                LDA     #16392
                STA     _fcc_q3
                STZ     _fcc_q2
                STZ     _fcc_long_hi
                LDA     #0
                TAY
                LDA     _fcc_q3
                PHA
                LDA     _fcc_q2
                PHA
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL dpar
                PLY
                PLY
                PLY
                PLY
                CMP     #6
                BEQ     _f_knr_L2
                LDA     #3
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_f_knr_L2
                LDA     #42
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 10
