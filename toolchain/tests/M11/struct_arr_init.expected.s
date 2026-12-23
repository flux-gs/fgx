                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from struct_arr_init.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_img16
                PEI     _fcc_img17
                PHA
                PHA
                DO      main_STKGUARD
                BCC     main_stkovf
                CMP     _fcc_stkfloor
                BCS     main_stkok
main_stkovf       JMP     _fcc_stkoflow
                FIN
main_stkok
                STZ     _fcc_img17
                LDA     #0
                STA     _fcc_img16
_struct_arr_init_L0
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                TAX
                SEC
                SBC     #3
                BVC     _struct_arr_init_L3
                EOR     #$8000
_struct_arr_init_L3
                BPL     _struct_arr_init_L2
                LDA     _fcc_img17
                PHA
                LDA     _fcc_img16
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     #items
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDY     #4
                LDA     [_fcc_fpr0],Y
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     _fcc_img17
_struct_arr_init_L1
                LDA     _fcc_img16
                TAX
                CLC
                ADC     #1
                STA     _fcc_img16
                BRA     _struct_arr_init_L0
_struct_arr_init_L2
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_struct_arr_init_S1
                PEI     _fcc_fpr0+2
                PHA
                LDA     #1
                ASL
                INC
                ASL
                CLC
                ADC     #items
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     [_fcc_fpr0]
                PHA
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL strcmp
                PLY
                PLY
                PLY
                PLY
                CMP     #0
                BEQ     _struct_arr_init_L4
                LDA     #0
                BRA     main_bandx
_struct_arr_init_L4
                LDA     _fcc_img17
main_bandx
                PLX
                PLX
                PLX
                STX     _fcc_img17
                PLX
                STX     _fcc_img16
                RTL
main_FRAMESIZE   EQU     8
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 3
