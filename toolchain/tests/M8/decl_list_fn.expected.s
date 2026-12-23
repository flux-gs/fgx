                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from decl_list_fn.c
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
                LDA     #30
                STA     timedout
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$86A0
                STA     y
                TAY
                LDA     _fcc_long_hi
                STA     y+2
                TYA
                FGX2_FARCALL timeout
                PHA
                FGX2_FARCALL g
                SEC
                SBC     #34454
                TAX
                LDA     _fcc_long_hi
                SBC     #1
                STA     _fcc_long_hi
                TXA
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_EXPORT timeout
timeout            ENT
                DO      timeout_STKGUARD
                BCC     timeout_stkovf
                CMP     _fcc_stkfloor
                BCS     timeout_stkok
timeout_stkovf       JMP     _fcc_stkoflow
                FIN
timeout_stkok
                LDA     timedout
                RTL
timeout_FRAMESIZE   EQU     0
timeout_STKGUARD    EQU     0
                FGX2_EXPORT g
g            ENT
                DO      g_STKGUARD
                BCC     g_stkovf
                CMP     _fcc_stkfloor
                BCS     g_stkok
g_stkovf       JMP     _fcc_stkoflow
                FIN
g_stkok
                LDA     y+2
                STA     _fcc_long_hi
                LDA     y
                CLC
                ADC     #2
                BCC     _decl_list_fn_L0
                INC     _fcc_long_hi
_decl_list_fn_L0
                RTL
g_FRAMESIZE   EQU     0
g_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 6
