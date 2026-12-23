                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from strblob.c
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
                LDA     #0
                STA     _fcc_img0
_strblob_L0
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDX     _fcc_img0
                LDA:    _strblob_big,X
                AND     #$00FF
                CMP     #0
                BEQ     _strblob_L1
                INC     _fcc_img0
                BRA     _strblob_L0
_strblob_L1
                LDA     _fcc_img0
                CMP     #2109
                BEQ     _strblob_L2
                LDA     #1
                PLX
                RTL
_strblob_L2
                LDX     #0
                LDA:    _strblob_big,X
                AND     #$00FF
                CMP     #65
                BNE     _strblob_L4
                LDX     #61
                LDA:    _strblob_big,X
                AND     #$00FF
                CMP     #65
                BEQ     _strblob_L3
_strblob_L4
                LDA     #2
                PLX
                RTL
_strblob_L3
                LDX     #62
                LDA:    _strblob_big,X
                AND     #$00FF
                CMP     #66
                BEQ     _strblob_L5
                LDA     #3
                PLX
                RTL
_strblob_L5
                LDX     #2108
                LDA:    _strblob_big,X
                AND     #$00FF
                CMP     #64
                BEQ     _strblob_L6
                LDA     #4
                PLX
                RTL
_strblob_L6
                LDX     #2109
                LDA:    _strblob_big,X
                AND     #$00FF
                BEQ     _strblob_L7
                LDA     #5
                PLX
                RTL
_strblob_L7
                LDA     #42
                PLX
                RTL
main_FRAMESIZE   EQU     2
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
