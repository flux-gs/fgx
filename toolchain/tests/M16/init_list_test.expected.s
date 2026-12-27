                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from init_list_test.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
                TSC
                SEC
                SBC     #main_FRAMESIZE
main_stkok        TCS
                LDX     #0
                LDA:    g_explicit,X
                PHA
                LDX     #2
                LDA:    g_explicit,X
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                PHA
                LDX     #4
                LDA:    g_explicit,X
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                PHA
                LDX     #6
                LDA:    g_explicit,X
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                PHA
                LDX     #8
                LDA:    g_explicit,X
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     _fcc_img0
                LDX     #0
                LDA:    g_inferred,X
                PHA
                LDX     #2
                LDA:    g_inferred,X
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                PHA
                LDX     #4
                LDA:    g_inferred,X
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     3,S   ; fccstk d=0 b=3
                LDX     #4
                LDA:    g_negs,X
                PHA
                LDX     #0
                LDA:    g_negs,X
                STA     _fcc_tmp_b
                PLA
                SEC
                SBC     _fcc_tmp_b
                PHA
                LDX     #2
                LDA:    g_negs,X
                STA     _fcc_tmp_b
                PLA
                SEC
                SBC     _fcc_tmp_b
                PHA
                LDX     #4
                LDA:    g_negs,X
                STA     _fcc_tmp_b
                PLA
                SEC
                SBC     _fcc_tmp_b
                STA     5,S   ; fccstk d=0 b=5
                LDA     _fcc_img0
                CMP     #42
                BEQ     _init_list_test_L0
                LDA     #1
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                TYA
                RTL
_init_list_test_L0
                LDA     3,S   ; fccstk d=0 b=3
                CMP     #42
                BEQ     _init_list_test_L1
                LDA     #2
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                TYA
                RTL
_init_list_test_L1
                LDA     5,S   ; fccstk d=0 b=5
                CMP     #3
                BEQ     _init_list_test_L2
                LDA     #3
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                TYA
                RTL
_init_list_test_L2
                LDA     _fcc_img0
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                TYA
                RTL
main_FRAMESIZE   EQU     6
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
