                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from m11_libc_test.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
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
                STA     _fcc_fb
                INC     _fcc_fb
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_m11_libc_test_S0
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL strlen
                PLY
                PLY
                STA     1,S   ; fccstk d=0 b=1
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_m11_libc_test_S1
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_m11_libc_test_S1
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL strcmp
                PLY
                PLY
                PLY
                PLY
                STA     3,S   ; fccstk d=0 b=3
                PHA
                LDA     3,S   ; fccstk d=2 b=1
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_m11_libc_test_S2
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL printf
                PLY
                PLY
                PLY
                PLY
                LDA     1,S   ; fccstk d=0 b=1
                ASL
                ASL
                ASL
                TAX
                INC
                INC
                STA     5,S   ; fccstk d=0 b=5
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     6
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 5
