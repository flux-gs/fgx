                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from octal_lit.c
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
                LDA     #255
                CMP     #255
                BEQ     _octal_lit_L0
                LDA     #1
                PLX
                RTL
_octal_lit_L0
                LDA     #127
                CMP     #127
                BEQ     _octal_lit_L1
                LDA     #2
                PLX
                RTL
_octal_lit_L1
                LDA     #8
                CMP     #8
                BEQ     _octal_lit_L2
                LDA     #3
                PLX
                RTL
_octal_lit_L2
                LDA     #7
                CMP     #7
                BEQ     _octal_lit_L3
                LDA     #4
                PLX
                RTL
_octal_lit_L3
                LDA     #0
                BEQ     _octal_lit_L4
                LDA     #5
                PLX
                RTL
_octal_lit_L4
                LDA     #128
                STA     1,S   ; fccstk d=0 b=1
                AND     #255
                CMP     #128
                BEQ     _octal_lit_L5
                LDA     #6
                PLX
                RTL
_octal_lit_L5
                LDA     #42
                PLX
                RTL
main_FRAMESIZE   EQU     2
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
