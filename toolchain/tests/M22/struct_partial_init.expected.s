                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from struct_partial_init.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
main_stkok
                LDA     _struct_partial_init_g+0
                BNE     _struct_partial_init_L1
                LDA     _struct_partial_init_g+2
                BEQ     _struct_partial_init_L0
_struct_partial_init_L1
                LDA     #1
                RTL
_struct_partial_init_L0
                LDA     arr
                CMP     #1
                BNE     _struct_partial_init_L3
                LDA     arr+2
                CMP     #2
                BEQ     _struct_partial_init_L2
_struct_partial_init_L3
                LDA     #2
                RTL
_struct_partial_init_L2
                LDA     arr+4
                CMP     #3
                BNE     _struct_partial_init_L5
                LDA     arr+6
                BEQ     _struct_partial_init_L4
_struct_partial_init_L5
                LDA     #3
                RTL
_struct_partial_init_L4
                LDA     #42
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
