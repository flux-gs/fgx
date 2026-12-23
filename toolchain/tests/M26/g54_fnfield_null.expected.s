                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from g54_fnfield_null.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT one
one            ENT
                DO      one_STKGUARD
                BCC     one_stkovf
                CMP     _fcc_stkfloor
                BCS     one_stkok
one_stkovf       JMP     _fcc_stkoflow
                FIN
one_stkok
                LDA     #1
                RTL
one_FRAMESIZE   EQU     0
one_STKGUARD    EQU     0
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
                LDA     _g54_fnfield_null_FA0+2
                STA     _fcc_ptr+2
                LDA     _g54_fnfield_null_FA0
                STA     sa+2
                TAY
                LDA     _fcc_ptr+2
                STA     sa+4
                TYA
                LDA     #0
                STA     sa+2
                TAY
                STZ     sa+4
                TYA
                STZ     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #sa+2
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0+2
                STA     _fcc_img1
                LDA     _fcc_fpr0
                STA     _fcc_img0
                LDA     _fcc_img1
                STA     _fcc_ptr+2
                LDA     _fcc_img0
                PHA
                LDA     #0
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                BNE     _g54_fnfield_null_L1
                LDA     _fcc_img1
                STA     _fcc_ptr+2
                LDA     _fcc_img0
                PHA
                LDA     #1
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                BNE     _g54_fnfield_null_L1
                LDA     _fcc_img1
                STA     _fcc_ptr+2
                LDA     _fcc_img0
                PHA
                LDA     #2
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                BNE     _g54_fnfield_null_L1
                LDA     #42
                BRA     _g54_fnfield_null_L2
_g54_fnfield_null_L1
                LDA     #7
_g54_fnfield_null_L2
                PLX
                PLX
                RTL
main_FRAMESIZE   EQU     4
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 3
