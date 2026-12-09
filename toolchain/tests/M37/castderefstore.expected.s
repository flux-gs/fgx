                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from castderefstore.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT _castderefstore_store
_castderefstore_store            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #_castderefstore_store_FRAMESIZE
                DO      _castderefstore_store_STKGUARD
                BCC     _castderefstore_store_stkovf
                CMP     _fcc_stkfloor
                BCS     _castderefstore_store_stkok
_castderefstore_store_stkovf       JMP     _fcc_stkoflow
                FIN
_castderefstore_store_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      8+_castderefstore_store_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+_castderefstore_store_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+_castderefstore_store_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_fpr0+2
                DO      6+_castderefstore_store_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+_castderefstore_store_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+_castderefstore_store_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                INC
                INC
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                PHA
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                CLC
                ADC     #10
                STA     _fcc_fpr0
                LDA     #7
                STA     [_fcc_fpr0]
                DO      8+_castderefstore_store_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+_castderefstore_store_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+_castderefstore_store_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_fpr0+2
                DO      6+_castderefstore_store_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+_castderefstore_store_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+_castderefstore_store_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                INC
                INC
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                PHA
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                STA     _fcc_fpr0
                LDY     #10
                LDA     [_fcc_fpr0],Y
                TAY
                TSC
                CLC
                ADC     #_castderefstore_store_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_castderefstore_store_FRAMESIZE   EQU     0
_castderefstore_store_STKGUARD    EQU     0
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
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #a
                STA     _fcc_fpr0
                PLA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr1+2
                REP     #$20
                MX      %00
                LDA     #head
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr1
                STA     [_fcc_fpr0]
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr1+2
                LDY     #2
                STA     [_fcc_fpr0],Y
                REP     #$20
                MX      %00
                LDA     #99
                STA     head+10
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #hold+2
                STA     _fcc_fpr0
                PLA
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr1+2
                REP     #$20
                MX      %00
                LDA     #a
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr1
                STA     [_fcc_fpr0]
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr1+2
                LDY     #2
                STA     [_fcc_fpr0],Y
                REP     #$20
                MX      %00
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #hold
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL _castderefstore_store
                PLY
                PLY
                CMP     #7
                BNE     _castderefstore_L0
                LDA     a+10
                CMP     #7
                BNE     _castderefstore_L0
                LDA     head+10
                CMP     #99
                BNE     _castderefstore_L0
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #6
                STA     1,S   ; fccstk d=0 b=1
_castderefstore_L0
                LDA     hold+4
                STA     _fcc_fpr0+2
                LDA     hold+2
                CLC
                ADC     #10
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                CLC
                ADC     #3
                STA     [_fcc_fpr0]
                LDA     a+10
                CMP     #10
                BNE     _castderefstore_L1
                LDA     head+10
                CMP     #99
                BNE     _castderefstore_L1
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #6
                STA     1,S   ; fccstk d=0 b=1
_castderefstore_L1
                LDA     hold+4
                STA     _fcc_fpr0+2
                LDA     hold+2
                CLC
                ADC     #10
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                INC
                STA     [_fcc_fpr0]
                LDA     a+10
                CMP     #11
                BNE     _castderefstore_L2
                LDA     head+10
                CMP     #99
                BNE     _castderefstore_L2
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #6
                STA     1,S   ; fccstk d=0 b=1
_castderefstore_L2
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #hold
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0+2
                STA     5,S   ; fccstk d=0 b=5
                LDA     _fcc_fpr0
                STA     3,S   ; fccstk d=0 b=3
                LDA     #2
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                PHA
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_fpr0+2
                PLA
                CLC
                ADC     #8
                STA     _fcc_fpr0
                LDA     #5
                STA     [_fcc_fpr0]
                LDA     a+8
                CMP     #5
                BNE     _castderefstore_L3
                LDA     head+8
                BNE     _castderefstore_L3
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #6
                STA     1,S   ; fccstk d=0 b=1
_castderefstore_L3
                LDA     #3
                STA     raw+10
                CMP     #3
                BNE     _castderefstore_L4
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #6
                STA     1,S   ; fccstk d=0 b=1
_castderefstore_L4
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #raw
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0+2
                STA     5,S   ; fccstk d=0 b=5
                LDA     _fcc_fpr0
                STA     3,S   ; fccstk d=0 b=3
                LDA     #0
                CLC
                ADC     _fcc_fpr0
                CLC
                ADC     #8
                STA     _fcc_fpr0
                LDA     #4
                STA     [_fcc_fpr0]
                LDA     raw+8
                TAX
                CMP     #4
                BNE     _castderefstore_L5
                LDA     #0
                TAX
                LDA:    raw,X
                AND     #$00FF
                BNE     _castderefstore_L5
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #6
                STA     1,S   ; fccstk d=0 b=1
_castderefstore_L5
                LDA     hold+4
                STA     _fcc_fpr0+2
                LDA     hold+2
                STA     _fcc_fpr0
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr1+2
                REP     #$20
                MX      %00
                LDA     #a
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BNE     _castderefstore_L6
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BNE     _castderefstore_L6
                LDA     a+2
                STA     _fcc_fpr0+2
                LDA     a
                STA     _fcc_fpr0
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr1+2
                REP     #$20
                MX      %00
                LDA     #head
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BNE     _castderefstore_L6
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BNE     _castderefstore_L6
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #6
                STA     1,S   ; fccstk d=0 b=1
_castderefstore_L6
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
main_FRAMESIZE   EQU     6
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 4
