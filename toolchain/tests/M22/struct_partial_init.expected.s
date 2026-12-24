                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from struct_partial_init.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
main_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     _struct_partial_init_g+0
                BNE     _struct_partial_init_L1
                LDA     _struct_partial_init_g+2
                BEQ     _struct_partial_init_L0
_struct_partial_init_L1
                LDA     #1
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_struct_partial_init_L0
                LDA     #arr
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     [_fcc_fpr0]
                CMP     #1
                BNE     _struct_partial_init_L3
                LDY     #2
                LDA     [_fcc_fpr0],Y
                CMP     #2
                BEQ     _struct_partial_init_L2
_struct_partial_init_L3
                LDA     #2
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_struct_partial_init_L2
                LDA     #arr+4
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     [_fcc_fpr0]
                CMP     #3
                BNE     _struct_partial_init_L5
                LDY     #2
                LDA     [_fcc_fpr0],Y
                BEQ     _struct_partial_init_L4
_struct_partial_init_L5
                LDA     #3
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_struct_partial_init_L4
                LDA     #42
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
