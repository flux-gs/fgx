                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from macro_quoted_comment.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
main_stkok
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_macro_quoted_comment_S0
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_macro_quoted_comment_S0
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL strcmp
                PLY
                PLY
                PLY
                PLY
                CMP     #0
                BEQ     _macro_quoted_comment_L0
                LDA     #1
                RTL
_macro_quoted_comment_L0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_macro_quoted_comment_S1
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_macro_quoted_comment_S1
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL strcmp
                PLY
                PLY
                PLY
                PLY
                CMP     #0
                BNE     _macro_quoted_comment_L2
                LDA     #8
                CMP     #8
                BEQ     _macro_quoted_comment_L1
_macro_quoted_comment_L2
                LDA     #2
                RTL
_macro_quoted_comment_L1
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_macro_quoted_comment_S2
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_macro_quoted_comment_S2
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL strcmp
                PLY
                PLY
                PLY
                PLY
                CMP     #0
                BEQ     _macro_quoted_comment_L3
                LDA     #3
                RTL
_macro_quoted_comment_L3
                LDA     #5
                CMP     #5
                BNE     _macro_quoted_comment_L5
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_macro_quoted_comment_S3
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                CMP     #34
                BNE     _macro_quoted_comment_L5
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_macro_quoted_comment_S3
                INC
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                CMP     #47
                BNE     _macro_quoted_comment_L5
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_macro_quoted_comment_S3
                CLC
                ADC     #3
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                CMP     #92
                BEQ     _macro_quoted_comment_L4
_macro_quoted_comment_L5
                LDA     #4
                RTL
_macro_quoted_comment_L4
                LDA     #34
                CMP     #34
                BNE     _macro_quoted_comment_L7
                LDA     #39
                CMP     #39
                BNE     _macro_quoted_comment_L7
                LDA     #47
                CMP     #47
                BEQ     _macro_quoted_comment_L6
_macro_quoted_comment_L7
                LDA     #5
                RTL
_macro_quoted_comment_L6
                LDA     #42
                CMP     #42
                BEQ     _macro_quoted_comment_L8
                LDA     #6
                RTL
_macro_quoted_comment_L8
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_macro_quoted_comment_S4
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_macro_quoted_comment_S4
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL strcmp
                PLY
                PLY
                PLY
                PLY
                CMP     #0
                BEQ     _macro_quoted_comment_L9
                LDA     #7
                RTL
_macro_quoted_comment_L9
                LDA     #42
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 6
