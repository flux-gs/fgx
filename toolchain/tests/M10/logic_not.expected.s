                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from logic_not.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
                PHA
                PHA
                DO      main_STKGUARD
                BCC     main_stkovf
                CMP     _fcc_stkfloor
                BCS     main_stkok
main_stkovf       JMP     _fcc_stkoflow
                FIN
main_stkok
                LDA     #0
                BEQ     _logic_not_L0
                LDA     #0
                BRA     _logic_not_L1
_logic_not_L0
                LDA     #1
_logic_not_L1
                STA     1,S   ; fccstk d=0 b=1
                LDA     #1
                BEQ     _logic_not_L2
                LDA     #0
                BRA     _logic_not_L3
_logic_not_L2
                LDA     #1
_logic_not_L3
                STA     3,S   ; fccstk d=0 b=3
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     3,S   ; fccstk d=0 b=3
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                PLX
                PLX
                RTL
main_FRAMESIZE   EQU     4
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
