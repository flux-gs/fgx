                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from field_init_null_paren.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
                PHA
                PHA
                DO      main_STKGUARD
                BCC     main_stkovf
                CMP     _fcc_stkfloor
                BCS     main_stkok
main_stkovf       JMP     _fcc_stkoflow
                FIN
main_stkok
                LDA     node+2
                STA     _fcc_fpr0+2
                LDA     node+0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BEQ     _field_init_null_paren_L0
                LDA     #1
                PLX
                PLX
                RTL
_field_init_null_paren_L0
                LDA     node+6
                STA     _fcc_fpr0+2
                LDA     node+4
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BEQ     _field_init_null_paren_L1
                LDA     #2
                PLX
                PLX
                RTL
_field_init_null_paren_L1
                LDA     node+10
                STA     _fcc_fpr0+2
                LDA     node+8
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img1
                LDA     _fcc_fpr0
                STA     _fcc_img0
                LDA     _fcc_img1
                STA     _fcc_ptr+2
                LDA     _fcc_img0
                PHA
                LDA     #0
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                PLX
                PLX
                RTL
main_FRAMESIZE   EQU     4
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
