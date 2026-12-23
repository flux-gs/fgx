                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from sprintf9.c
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
                PEA     99
                PEA     88
                PEA     77
                PEA     66
                PEA     55
                PEA     44
                PEA     33
                PEA     22
                LDA     #11
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_sprintf9_S0
                PEI     _fcc_fpr0+2
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #buf
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL sprintf
                TSC
                CLC
                ADC     #26
                TCS
                LDX     #0
                LDA:    buf,X
                AND     #$00FF
                TAX
                CMP     #49
                BEQ     _sprintf9_L0
                LDA     #10
                RTL
_sprintf9_L0
                LDX     #2
                LDA:    buf,X
                AND     #$00FF
                TAX
                CMP     #46
                BEQ     _sprintf9_L1
                LDA     #11
                RTL
_sprintf9_L1
                LDX     #12
                LDA:    buf,X
                AND     #$00FF
                TAX
                CMP     #53
                BEQ     _sprintf9_L2
                LDA     #12
                RTL
_sprintf9_L2
                LDX     #24
                LDA:    buf,X
                AND     #$00FF
                TAX
                CMP     #57
                BEQ     _sprintf9_L3
                LDA     #13
                RTL
_sprintf9_L3
                LDX     #25
                LDA:    buf,X
                AND     #$00FF
                TAX
                CMP     #57
                BEQ     _sprintf9_L4
                LDA     #14
                RTL
_sprintf9_L4
                LDX     #26
                LDA:    buf,X
                AND     #$00FF
                BEQ     _sprintf9_L5
                LDA     #15
                RTL
_sprintf9_L5
                LDA     #0
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 3
