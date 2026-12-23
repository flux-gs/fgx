                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from dblparen_lv.c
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
                LDA     #40
                STA     gv+0
                LDA     #1
                BEQ     _dblparen_lv_L0
                LDA     #gv
                PHA
                LDA     #0
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                STA     _fcc_ptr
                PHB
                PHB
                PLA
                STA     _fcc_ptr+2
                LDA     [_fcc_ptr]
                INC
                INC
                TAY
                LDA     1,S
                TAX
                TYA
                STA:    $0000,X
                PLA
_dblparen_lv_L0
                LDA     #15
                AND     #6
                STA     _fcc_img0
                LDA     #100
                STA     gsv
                LDA     #7
                STA     gsv
                LDA     _fcc_img0
                CMP     #6
                BEQ     _dblparen_lv_L1
                LDA     #1
                PLX
                RTL
_dblparen_lv_L1
                LDA     gsv
                CMP     #7
                BEQ     _dblparen_lv_L2
                LDA     #2
                PLX
                RTL
_dblparen_lv_L2
                LDA     #0
                ASL
                TAX
                LDA:    gv,X
                PLX
                RTL
main_FRAMESIZE   EQU     2
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
