                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from sizeof_literal.c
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
                PEA     2
                PLA
                CMP     #2
                BNE     _sizeof_literal_L1
                PEA     2
                PLA
                CMP     #2
                BEQ     _sizeof_literal_L0
_sizeof_literal_L1
                LDA     #1
                RTL
_sizeof_literal_L0
                PEA     4
                PLA
                CMP     #4
                BNE     _sizeof_literal_L3
                PEA     4
                PLA
                CMP     #4
                BEQ     _sizeof_literal_L2
_sizeof_literal_L3
                LDA     #2
                RTL
_sizeof_literal_L2
                PEA     2
                PLA
                CMP     #2
                BNE     _sizeof_literal_L5
                PEA     2
                PLA
                CMP     #2
                BEQ     _sizeof_literal_L4
_sizeof_literal_L5
                LDA     #3
                RTL
_sizeof_literal_L4
                PEA     8
                PLA
                CMP     #8
                BNE     _sizeof_literal_L7
                PEA     4
                PLA
                CMP     #4
                BEQ     _sizeof_literal_L6
_sizeof_literal_L7
                LDA     #4
                RTL
_sizeof_literal_L6
                LDA     #42
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
