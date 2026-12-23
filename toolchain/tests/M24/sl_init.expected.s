                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from sl_init.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT seq
seq            ENT
                DO      seq_STKGUARD
                BCC     seq_stkovf
                CMP     _fcc_stkfloor
                BCS     seq_stkok
seq_stkovf       JMP     _fcc_stkoflow
                FIN
seq_stkok
                LDA     seq_sl_n
                TAX
                INC
                STA     seq_sl_n
                RTL
seq_FRAMESIZE   EQU     0
seq_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                DO      main_STKGUARD
                BCC     main_stkovf
                CMP     _fcc_stkfloor
                BCS     main_stkok
main_stkovf       JMP     _fcc_stkoflow
                FIN
main_stkok
                FGX2_FARCALL seq
                FGX2_FARCALL seq
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 5
