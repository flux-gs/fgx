                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from sl_counter.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT next_id
next_id            ENT
                DO      next_id_STKGUARD
                BCC     next_id_stkovf
                CMP     _fcc_stkfloor
                BCS     next_id_stkok
next_id_stkovf       JMP     _fcc_stkoflow
                FIN
next_id_stkok
                LDA     next_id_sl_c
                TAX
                INC
                STA     next_id_sl_c
                RTL
next_id_FRAMESIZE   EQU     0
next_id_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                DO      main_STKGUARD
                BCC     main_stkovf
                CMP     _fcc_stkfloor
                BCS     main_stkok
main_stkovf       JMP     _fcc_stkoflow
                FIN
main_stkok
                FGX2_FARCALL next_id
                FGX2_FARCALL next_id
                FGX2_FARCALL next_id
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 6
