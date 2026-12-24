                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from constexpr_relop.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT classify
classify            ENT
                PEI     _fcc_fb
                TSC
classify_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     6+classify_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                CMP     #10
                BEQ     _constexpr_relop_L1
                CMP     #20
                BEQ     _constexpr_relop_L2
                BRA     _constexpr_relop_L3
_constexpr_relop_L1
                LDA     #1
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_constexpr_relop_L2
                LDA     #2
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_constexpr_relop_L3
                LDA     #0
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_constexpr_relop_L0
                LDA     #0
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
classify_FRAMESIZE   EQU     0
classify_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
main_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDX     #0
                LDA:    _sa_dinode_is_64,X
                AND     #$00FF
                PHA
                LDX     #0
                LDA:    _sa_pdp_alignment,X
                AND     #$00FF
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                PHA
                LDA     #10
                PHA
                FGX2_FARCALL classify
                PLY
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                PHA
                LDA     #20
                PHA
                FGX2_FARCALL classify
                PLY
                ASL
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 5
