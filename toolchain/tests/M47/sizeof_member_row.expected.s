                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from sizeof_member_row.c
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
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #g
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0+2
                STA     3,S   ; fccstk d=0 b=3
                LDA     _fcc_fpr0
                STA     1,S   ; fccstk d=0 b=1
                LDA     #37
                CMP     #37
                BEQ     _sizeof_member_row_L0
                LDA     #1
                PLX
                PLX
                RTL
_sizeof_member_row_L0
                LDA     #6
                CMP     #6
                BEQ     _sizeof_member_row_L1
                LDA     #2
                PLX
                PLX
                RTL
_sizeof_member_row_L1
                LDA     #3330
                CMP     #3330
                BEQ     _sizeof_member_row_L2
                LDA     #3
                PLX
                PLX
                RTL
_sizeof_member_row_L2
                LDA     #1
                CMP     #1
                BEQ     _sizeof_member_row_L3
                LDA     #4
                PLX
                PLX
                RTL
_sizeof_member_row_L3
                LDA     #2
                CMP     #2
                BEQ     _sizeof_member_row_L4
                LDA     #5
                PLX
                PLX
                RTL
_sizeof_member_row_L4
                LDA     #37
                CMP     #37
                BEQ     _sizeof_member_row_L5
                LDA     #6
                PLX
                PLX
                RTL
_sizeof_member_row_L5
                LDA     #6
                CMP     #6
                BEQ     _sizeof_member_row_L6
                LDA     #7
                PLX
                PLX
                RTL
_sizeof_member_row_L6
                LDA     #37
                CMP     #37
                BEQ     _sizeof_member_row_L7
                LDA     #8
                PLX
                PLX
                RTL
_sizeof_member_row_L7
                LDA     #81
                CMP     #81
                BEQ     _sizeof_member_row_L8
                LDA     #9
                PLX
                PLX
                RTL
_sizeof_member_row_L8
                LDA     #42
                PLX
                PLX
                RTL
main_FRAMESIZE   EQU     4
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
