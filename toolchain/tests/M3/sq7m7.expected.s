                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from sq7m7.c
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
                LDA     #7
                PHA
                FGX2_FARCALL sq
                PLY
                SEC
                SBC     #7
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 4
