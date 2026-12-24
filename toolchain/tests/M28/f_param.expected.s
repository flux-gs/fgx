                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from f_param.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT addf
addf            ENT
addf_stkok
                LDA     6+addf_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_long_hi
                LDA     4+addf_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                PEI     _fcc_long_hi
                PHA
                LDA     14+addf_FRAMESIZE,S   ; fccstk d=4 b=10 fs
                STA     _fcc_long_hi
                LDA     12+addf_FRAMESIZE,S   ; fccstk d=4 b=8 fs
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_fadd
                RTL
addf_FRAMESIZE   EQU     0
addf_STKGUARD    EQU     0
                FGX2_EXPORT scale
scale            ENT
scale_stkok
                LDA     6+scale_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_long_hi
                LDA     4+scale_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     12+scale_FRAMESIZE,S   ; fccstk d=4 b=8 fs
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
                RTL
scale_FRAMESIZE   EQU     0
scale_STKGUARD    EQU     0
                FGX2_EXPORT negf
negf            ENT
negf_stkok
                LDA     6+negf_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_long_hi
                LDA     4+negf_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                JSR     _fcc_fneg
                RTL
negf_FRAMESIZE   EQU     0
negf_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
main_stkok
                LDA     #16384
                STA     _fcc_q3
                STZ     _fcc_q2
                STZ     _fcc_long_hi
                LDA     #0
                FGX2_FARCALL _fcc_dtof
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #16376
                STA     _fcc_q3
                STZ     _fcc_q2
                STZ     _fcc_long_hi
                LDA     #0
                FGX2_FARCALL _fcc_dtof
                PEI     _fcc_long_hi
                PHA
                FGX2_FARCALL addf
                PLY
                PLY
                PLY
                PLY
                JSR     _fcc_ftoi
                CMP     #3
                BEQ     _f_param_L0
                LDA     #1
                RTL
_f_param_L0
                LDA     #16384
                STA     _fcc_q3
                STZ     _fcc_q2
                STZ     _fcc_long_hi
                LDA     #0
                FGX2_FARCALL _fcc_dtof
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     #16452
                STA     _fcc_q3
                STZ     _fcc_q2
                STZ     _fcc_long_hi
                LDA     #0
                FGX2_FARCALL _fcc_dtof
                PEI     _fcc_long_hi
                PHA
                FGX2_FARCALL addf
                PLY
                PLY
                PLY
                PLY
                JSR     _fcc_ftoi
                CMP     #42
                BEQ     _f_param_L1
                LDA     #2
                RTL
_f_param_L1
                PEA     14
                LDA     #16392
                STA     _fcc_q3
                STZ     _fcc_q2
                STZ     _fcc_long_hi
                LDA     #0
                FGX2_FARCALL _fcc_dtof
                PEI     _fcc_long_hi
                PHA
                FGX2_FARCALL scale
                PLY
                PLY
                PLY
                JSR     _fcc_ftoi
                CMP     #42
                BEQ     _f_param_L2
                LDA     #3
                RTL
_f_param_L2
                LDA     #16453
                STA     _fcc_q3
                STZ     _fcc_q2
                STZ     _fcc_long_hi
                LDA     #0
                TAY
                LDA     _fcc_q3
                EOR     #$8000
                STA     _fcc_q3
                TYA
                FGX2_FARCALL _fcc_dtof
                PEI     _fcc_long_hi
                PHA
                FGX2_FARCALL negf
                PLY
                PLY
                JSR     _fcc_ftoi
                CMP     #42
                BEQ     _f_param_L3
                LDA     #4
                RTL
_f_param_L3
                LDA     #42
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 15
