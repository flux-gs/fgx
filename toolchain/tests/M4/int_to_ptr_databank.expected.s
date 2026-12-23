                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from int_to_ptr_databank.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT reconstitute
reconstitute            ENT
                DO      reconstitute_STKGUARD
                BCC     reconstitute_stkovf
                CMP     _fcc_stkfloor
                BCS     reconstitute_stkok
reconstitute_stkovf       JMP     _fcc_stkoflow
                FIN
reconstitute_stkok
                DO      4+reconstitute_FRAMESIZE/256
                TSC
                CLC
                ADC     #4+reconstitute_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     4+reconstitute_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                FIN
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
                DO      main_STKGUARD
                BCC     main_stkovf
                CMP     _fcc_stkfloor
                BCS     main_stkok
main_stkovf       JMP     _fcc_stkoflow
                FIN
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
