                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from sl_counter.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT next_id
next_id            ENT
next_id_stkok
                LDA     next_id_sl_c
                INC
                STA     next_id_sl_c
                RTL
next_id_FRAMESIZE   EQU     0
next_id_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
main_stkok
                FGX2_FARCALL next_id
                FGX2_FARCALL next_id
                FGX2_FARCALL next_id
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 6
