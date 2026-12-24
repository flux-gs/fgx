                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from fn_recurse.c
;---------------------------------------

                MX      %00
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
                BVC     _fn_recurse_L1
                EOR     #$8000
_fn_recurse_L1
                BMI     _fn_recurse_L0
                LDA     #1
                TAY
                TYA
                RTL
_fn_recurse_L0
                LDA     4+fact_FRAMESIZE,S   ; fccstk d=0 b=4 fs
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
                TYA
                RTL
fact_FRAMESIZE   EQU     0
fact_STKGUARD    EQU     1
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
main_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #5
                PHA
                FGX2_FARCALL fact
                PLY
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 5
