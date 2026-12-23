                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from switch_enum.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
                PHA
                DO      main_STKGUARD
                BCC     main_stkovf
                CMP     _fcc_stkfloor
                BCS     main_stkok
main_stkovf       JMP     _fcc_stkoflow
                FIN
main_stkok
                LDA     #2
                STA     1,S   ; fccstk d=0 b=1
                CMP     #1
                BEQ     _switch_enum_L1
                CMP     #2
                BEQ     _switch_enum_L2
                CMP     #3
                BEQ     _switch_enum_L3
                BRA     _switch_enum_L0
_switch_enum_L1
                LDA     #10
                PLX
                RTL
_switch_enum_L2
                LDA     #42
                PLX
                RTL
_switch_enum_L3
                LDA     #30
                PLX
                RTL
_switch_enum_L0
                LDA     #0
                PLX
                RTL
main_FRAMESIZE   EQU     2
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
