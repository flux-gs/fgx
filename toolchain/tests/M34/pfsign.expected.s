                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from pfsign.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #main_FRAMESIZE
                DO      main_STKGUARD
                BCC     main_stkovf
                CMP     _fcc_stkfloor
                BCS     main_stkok
main_stkovf       JMP     _fcc_stkoflow
                FIN
main_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #0
                STA     1,S   ; fccstk d=0 b=1
                LDA     #$FFD6
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pfsign_S0
                PEI     _fcc_fpr0+2
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #buf
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL sprintf
                TSC
                CLC
                ADC     #10
                TCS
                LDX     #0
                LDA:    buf,X
                AND     #$00FF
                TAX
                CMP     #32
                BNE     _pfsign_L0
                LDX     #1
                LDA:    buf,X
                AND     #$00FF
                TAX
                CMP     #32
                BNE     _pfsign_L0
                LDX     #2
                LDA:    buf,X
                AND     #$00FF
                TAX
                CMP     #32
                BNE     _pfsign_L0
                LDX     #3
                LDA:    buf,X
                AND     #$00FF
                TAX
                CMP     #45
                BNE     _pfsign_L0
                LDX     #4
                LDA:    buf,X
                AND     #$00FF
                TAX
                CMP     #52
                BNE     _pfsign_L0
                LDX     #5
                LDA:    buf,X
                AND     #$00FF
                TAX
                CMP     #50
                BNE     _pfsign_L0
                LDX     #6
                LDA:    buf,X
                AND     #$00FF
                BNE     _pfsign_L0
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #20
                STA     1,S   ; fccstk d=0 b=1
_pfsign_L0
                LDA     #$FFD6
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pfsign_S1
                PEI     _fcc_fpr0+2
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #buf
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL sprintf
                TSC
                CLC
                ADC     #10
                TCS
                LDX     #0
                LDA:    buf,X
                AND     #$00FF
                TAX
                CMP     #45
                BNE     _pfsign_L1
                LDX     #1
                LDA:    buf,X
                AND     #$00FF
                TAX
                CMP     #48
                BNE     _pfsign_L1
                LDX     #2
                LDA:    buf,X
                AND     #$00FF
                TAX
                CMP     #48
                BNE     _pfsign_L1
                LDX     #3
                LDA:    buf,X
                AND     #$00FF
                TAX
                CMP     #48
                BNE     _pfsign_L1
                LDX     #4
                LDA:    buf,X
                AND     #$00FF
                TAX
                CMP     #52
                BNE     _pfsign_L1
                LDX     #5
                LDA:    buf,X
                AND     #$00FF
                TAX
                CMP     #50
                BNE     _pfsign_L1
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #10
                STA     1,S   ; fccstk d=0 b=1
_pfsign_L1
                LDA     #$FFD6
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pfsign_S2
                PEI     _fcc_fpr0+2
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #buf
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL sprintf
                TSC
                CLC
                ADC     #10
                TCS
                LDX     #0
                LDA:    buf,X
                AND     #$00FF
                TAX
                CMP     #45
                BNE     _pfsign_L2
                LDX     #1
                LDA:    buf,X
                AND     #$00FF
                TAX
                CMP     #52
                BNE     _pfsign_L2
                LDX     #2
                LDA:    buf,X
                AND     #$00FF
                TAX
                CMP     #50
                BNE     _pfsign_L2
                LDX     #3
                LDA:    buf,X
                AND     #$00FF
                TAX
                CMP     #32
                BNE     _pfsign_L2
                LDX     #5
                LDA:    buf,X
                AND     #$00FF
                TAX
                CMP     #32
                BNE     _pfsign_L2
                LDX     #6
                LDA:    buf,X
                AND     #$00FF
                TAX
                CMP     #88
                BNE     _pfsign_L2
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #8
                STA     1,S   ; fccstk d=0 b=1
_pfsign_L2
                LDA     #$0001
                STA     _fcc_long_hi
                LDA     #$1170
                JSR     _fcc_long_neg
                PEI     _fcc_long_hi
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_pfsign_S3
                PEI     _fcc_fpr0+2
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #buf
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL sprintf
                TSC
                CLC
                ADC     #12
                TCS
                LDX     #0
                LDA:    buf,X
                AND     #$00FF
                TAX
                CMP     #32
                BNE     _pfsign_L3
                LDX     #1
                LDA:    buf,X
                AND     #$00FF
                TAX
                CMP     #32
                BNE     _pfsign_L3
                LDX     #2
                LDA:    buf,X
                AND     #$00FF
                TAX
                CMP     #45
                BNE     _pfsign_L3
                LDX     #3
                LDA:    buf,X
                AND     #$00FF
                TAX
                CMP     #55
                BNE     _pfsign_L3
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #4
                STA     1,S   ; fccstk d=0 b=1
_pfsign_L3
                LDA     1,S   ; fccstk d=0 b=1
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     2
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 6
