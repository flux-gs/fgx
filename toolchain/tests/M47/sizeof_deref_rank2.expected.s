                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from sizeof_deref_rank2.c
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
                LDA     #21
                TAX
                CMP     #21
                BEQ     _sizeof_deref_rank2_L0
                LDA     #1
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_sizeof_deref_rank2_L0
                LDA     #21
                TAX
                CMP     #21
                BEQ     _sizeof_deref_rank2_L1
                LDA     #2
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_sizeof_deref_rank2_L1
                LDA     #6
                TAX
                CMP     #6
                BEQ     _sizeof_deref_rank2_L2
                LDA     #3
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_sizeof_deref_rank2_L2
                LDA     #6
                TAX
                CMP     #6
                BEQ     _sizeof_deref_rank2_L3
                LDA     #4
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_sizeof_deref_rank2_L3
                LDA     #21
                TAX
                CMP     #21
                BEQ     _sizeof_deref_rank2_L4
                LDA     #5
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_sizeof_deref_rank2_L4
                LDA     #6
                TAX
                CMP     #6
                BEQ     _sizeof_deref_rank2_L5
                LDA     #6
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_sizeof_deref_rank2_L5
                LDA     #4
                TAX
                CMP     #4
                BEQ     _sizeof_deref_rank2_L6
                LDA     #7
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_sizeof_deref_rank2_L6
                LDA     #2
                TAX
                CMP     #2
                BEQ     _sizeof_deref_rank2_L7
                LDA     #8
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_sizeof_deref_rank2_L7
                LDA     #15
                TAX
                CMP     #15
                BEQ     _sizeof_deref_rank2_L8
                LDA     #9
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_sizeof_deref_rank2_L8
                LDA     #5
                TAX
                CMP     #5
                BEQ     _sizeof_deref_rank2_L9
                LDA     #10
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_sizeof_deref_rank2_L9
                LDA     #1
                TAX
                CMP     #1
                BEQ     _sizeof_deref_rank2_L10
                LDA     #11
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_sizeof_deref_rank2_L10
                LDA     #42
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
