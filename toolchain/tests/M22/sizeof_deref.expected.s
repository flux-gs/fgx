                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from sizeof_deref.c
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
                LDA     #1
                TAX
                CMP     #1
                BEQ     _sizeof_deref_L0
                LDA     #1
                RTL
_sizeof_deref_L0
                PEA     1
                PLA
                CMP     #1
                BEQ     _sizeof_deref_L1
                LDA     #2
                RTL
_sizeof_deref_L1
                PEA     4
                PLA
                CMP     #4
                BEQ     _sizeof_deref_L2
                LDA     #3
                RTL
_sizeof_deref_L2
                PEA     4
                PLA
                CMP     #4
                BEQ     _sizeof_deref_L3
                LDA     #4
                RTL
_sizeof_deref_L3
                PEA     16
                PLA
                CMP     #16
                BEQ     _sizeof_deref_L4
                LDA     #5
                RTL
_sizeof_deref_L4
                LDA     #42
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
