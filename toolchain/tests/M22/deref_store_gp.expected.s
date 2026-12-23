                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from deref_store_gp.c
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
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #buf
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0
                STA     gp
                LDA     _fcc_fpr0+2
                STA     gp+2
                STA     _fcc_fpr0+2
                LDA     gp
                STA     _fcc_fpr0
                INC
                STA     gp
                LDA     #65
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                AND     #$00FF
                STA     1,S   ; fccstk d=0 b=1
                CMP     #65
                BEQ     _deref_store_gp_L0
                LDA     #1
                PLX
                RTL
_deref_store_gp_L0
                LDX     #0
                LDA:    buf,X
                AND     #$00FF
                CMP     #65
                BEQ     _deref_store_gp_L1
                LDA     #2
                PLX
                RTL
_deref_store_gp_L1
                LDA     #1
                CLC
                ADC     #buf
                STA     _fcc_fpr1
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     gp
                CMP     _fcc_fpr1
                BNE     _deref_store_gp_L3
                SEP     #$20
                MX      %10
                LDA     gp+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BEQ     _deref_store_gp_L2
_deref_store_gp_L3
                LDA     #3
                PLX
                RTL
_deref_store_gp_L2
                LDA     gp+2
                STA     _fcc_fpr0+2
                LDA     gp
                STA     _fcc_fpr0
                INC
                STA     gp
                LDA     #66
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                AND     #$00FF
                CMP     #66
                BEQ     _deref_store_gp_L4
                LDA     #4
                PLX
                RTL
_deref_store_gp_L4
                LDX     #1
                LDA:    buf,X
                AND     #$00FF
                CMP     #66
                BEQ     _deref_store_gp_L5
                LDA     #5
                PLX
                RTL
_deref_store_gp_L5
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #ibuf
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0
                STA     ip
                LDA     _fcc_fpr0+2
                STA     ip+2
                STA     _fcc_fpr0+2
                LDA     ip
                STA     _fcc_fpr0
                INC
                INC
                STA     ip
                LDA     #1000
                STA     [_fcc_fpr0]
                CMP     #1000
                BEQ     _deref_store_gp_L6
                LDA     #6
                PLX
                RTL
_deref_store_gp_L6
                LDA     #0
                ASL
                TAX
                LDA:    ibuf,X
                CMP     #1000
                BEQ     _deref_store_gp_L7
                LDA     #7
                PLX
                RTL
_deref_store_gp_L7
                LDA     #1
                ASL
                CLC
                ADC     #ibuf
                STA     _fcc_fpr1
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     ip
                CMP     _fcc_fpr1
                BNE     _deref_store_gp_L9
                SEP     #$20
                MX      %10
                LDA     ip+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BEQ     _deref_store_gp_L8
_deref_store_gp_L9
                LDA     #8
                PLX
                RTL
_deref_store_gp_L8
                LDA     #42
                PLX
                RTL
main_FRAMESIZE   EQU     2
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
