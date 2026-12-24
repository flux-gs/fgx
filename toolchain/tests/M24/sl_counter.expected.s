                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from sl_counter.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT next_id
next_id            ENT
                PEI     _fcc_fb
                TSC
next_id_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     next_id_sl_c
                INC
                STA     next_id_sl_c
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
next_id_FRAMESIZE   EQU     0
next_id_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
main_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                FGX2_FARCALL next_id
                FGX2_FARCALL next_id
                FGX2_FARCALL next_id
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 6
