                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from pp_if_signed_hex.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
main_stkok
                LDA     #$FFFF
                TAX
                CMP     #65535
                BCS     _pp_if_signed_hex_L0
                LDA     #8
                RTL
_pp_if_signed_hex_L0
                LDA     #42
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
