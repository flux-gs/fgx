                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from nullstructcast.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
                PHA
                DO      main_STKGUARD
                BCC     main_stkovf
                CMP     _fcc_stkfloor
                BCS     main_stkok
main_stkovf       JMP     _fcc_stkoflow
                FIN
main_stkok
                STZ     _fcc_img0
                LDA     _nullstructcast_ns_zero+8
                STA     _fcc_fpr0+2
                LDA     _nullstructcast_ns_zero+6
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BNE     _nullstructcast_L0
                LDA     _nullstructcast_ns_zero+12
                STA     _fcc_fpr0+2
                LDA     _nullstructcast_ns_zero+10
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BNE     _nullstructcast_L0
                LDA     _nullstructcast_ns_zero+16
                STA     _fcc_fpr0+2
                LDA     _nullstructcast_ns_zero+14
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BNE     _nullstructcast_L0
                LDA     _nullstructcast_ns_zero+20
                STA     _fcc_fpr0+2
                LDA     _nullstructcast_ns_zero+18
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BNE     _nullstructcast_L0
                LDA     _fcc_img0
                CLC
                ADC     #21
                STA     _fcc_img0
_nullstructcast_L0
                LDA     _fcc_img0
                PHA
                LDA     _nullstructcast_ns_zero+22
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                PLX
                RTL
main_FRAMESIZE   EQU     2
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
