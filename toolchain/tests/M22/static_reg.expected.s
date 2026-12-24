                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from static_reg.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT accum
accum            ENT
                PHA
accum_stkok
                LDA     #7
                STA     1,S   ; fccstk d=0 b=1
                LDA     accum_sl_calls
                CLC
                ADC     #1
                STA     accum_sl_calls
                TAX
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_tmp_b
                TXA
                JSR     _fcc_mul16
                PLX
                RTL
accum_FRAMESIZE   EQU     2
accum_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PHA
main_stkok
                FGX2_FARCALL accum
                STA     1,S   ; fccstk d=0 b=1
                FGX2_FARCALL accum
                STA     1,S   ; fccstk d=0 b=1
                FGX2_FARCALL accum
                STA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #21
                PLX
                RTL
main_FRAMESIZE   EQU     2
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 6
