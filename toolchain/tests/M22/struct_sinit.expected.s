                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from struct_sinit.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
                DO      main_STKGUARD
                BCC     main_stkovf
                CMP     _fcc_stkfloor
                BCS     main_stkok
main_stkovf       JMP     _fcc_stkoflow
                FIN
main_stkok
                LDA     g+0
                TAX
                CMP     #40
                BEQ     _struct_sinit_L0
                LDA     #1
                RTL
_struct_sinit_L0
                LDA     g+2
                TAX
                CMP     #2
                BEQ     _struct_sinit_L1
                LDA     #2
                RTL
_struct_sinit_L1
                LDA     g+4
                AND     #$00FF
                TAX
                CMP     #7
                BEQ     _struct_sinit_L2
                LDA     #3
                RTL
_struct_sinit_L2
                LDA     g+0
                PHA
                LDA     g+2
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
