                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from sl_init.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT seq
seq            ENT
seq_stkok
                LDA     seq_sl_n
                INC
                STA     seq_sl_n
                RTL
seq_FRAMESIZE   EQU     0
seq_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
main_stkok
                FGX2_FARCALL seq
                FGX2_FARCALL seq
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 5
