                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from pp_if_signed_hex.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
                DO      main_STKGUARD
                BCC     main_stkovf
                CMP     _fcc_stkfloor
                BCS     main_stkok
main_stkovf       JMP     _fcc_stkoflow
                FIN
main_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #$FFFF
                TAX
                CMP     #65535
                BCS     _pp_if_signed_hex_L0
                LDA     #8
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_pp_if_signed_hex_L0
                LDA     #42
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
