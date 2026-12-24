                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from fn_call_in_expr.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT sq
sq            ENT
sq_stkok
                LDA     4+sq_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                TAX
                LDA     4+sq_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_tmp_b
                TXA
                JSR     _fcc_mul16
                RTL
sq_FRAMESIZE   EQU     0
sq_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
main_stkok
                LDA     #6
                PHA
                FGX2_FARCALL sq
                PLY
                PHA
                LDA     #2
                PHA
                FGX2_FARCALL sq
                PLY
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                INC
                INC
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 5
