                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from sizeof_deref.c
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
                LDA     #1
                TAX
                CMP     #1
                BEQ     _sizeof_deref_L0
                LDA     #1
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_sizeof_deref_L0
                PEA     1
                PLA
                CMP     #1
                BEQ     _sizeof_deref_L1
                LDA     #2
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_sizeof_deref_L1
                PEA     4
                PLA
                CMP     #4
                BEQ     _sizeof_deref_L2
                LDA     #3
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_sizeof_deref_L2
                PEA     4
                PLA
                CMP     #4
                BEQ     _sizeof_deref_L3
                LDA     #4
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_sizeof_deref_L3
                PEA     16
                PLA
                CMP     #16
                BEQ     _sizeof_deref_L4
                LDA     #5
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_sizeof_deref_L4
                LDA     #42
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
