                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from sigdbr.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT sig_handler
sig_handler            ENT
                PEI     _fcc_fb
                TSC
sig_handler_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #16896
                CLC
                ADC     6+sig_handler_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     sig_flag
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
sig_handler_FRAMESIZE   EQU     0
sig_handler_STKGUARD    EQU     0
                FGX2_EXPORT churn
churn            ENT
                PHA
churn_stkok
                LDA     4+churn_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                INC
                STA     1,S   ; fccstk d=0 b=1
                PLX
                RTL
churn_FRAMESIZE   EQU     2
churn_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PHA
main_stkok
                LDA     _sigdbr_FA1+2
                STA     _fcc_fpr0+2
                LDA     _sigdbr_FA1
                PEI     _fcc_fpr0+2
                PHA
                LDA     #2
                PHA
                FGX2_FARCALL signal
                PLY
                PLY
                PLY
                CMP     #$FFFF
                BNE     _sigdbr_L0
                LDA     #1
                PLX
                RTL
_sigdbr_L0
                LDA     #1
                PHA
                FGX2_FARCALL churn
                PLY
                PHA
                LDA     #2
                PHA
                FGX2_FARCALL churn
                PLY
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     1,S   ; fccstk d=0 b=1
                CMP     #5
                BEQ     _sigdbr_L2
                LDA     #2
                PLX
                RTL
_sigdbr_L2
                LDA     #2
                PHA
                FGX2_FARCALL getpid
                PHA
                FGX2_FARCALL kill
                PLY
                PLY
                LDA     sig_flag
                CMP     #16898
                BEQ     _sigdbr_L3
                LDA     #3
                PLX
                RTL
_sigdbr_L3
                LDA     #42
                PLX
                RTL
main_FRAMESIZE   EQU     2
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 9
