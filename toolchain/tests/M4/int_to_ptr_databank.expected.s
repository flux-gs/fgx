                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from int_to_ptr_databank.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT reconstitute
reconstitute            ENT
reconstitute_stkok
                LDA     4+reconstitute_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_fpr0
                JSR     _fcc_bank_for_int
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0
                RTL
reconstitute_FRAMESIZE   EQU     0
reconstitute_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                TSC
                SEC
                SBC     #main_FRAMESIZE
main_stkok        TCS
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #g
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0+2
                STA     3,S   ; fccstk d=0 b=3
                LDA     _fcc_fpr0
                STA     1,S   ; fccstk d=0 b=1
                LDA     _fcc_fpr0
                PHA
                FGX2_FARCALL reconstitute
                PLY
                LDA     _fcc_fpr0+2
                STA     7,S   ; fccstk d=0 b=7
                LDA     _fcc_fpr0
                STA     5,S   ; fccstk d=0 b=5
                LDA     #7
                STA     [_fcc_fpr0]
                LDA     g
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                TYA
                RTL
main_FRAMESIZE   EQU     8
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 4
