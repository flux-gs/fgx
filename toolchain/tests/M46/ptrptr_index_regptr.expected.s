                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from ptrptr_index_regptr.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT base
base            ENT
base_stkok
                LDA     ofile+2
                AND     #$00FF
                ORA     ofile
                BNE     _ptrptr_index_regptr_L0
                LDA     #0
                STA     _fcc_fpr0
                STZ     _fcc_fpr0+2
                RTL
_ptrptr_index_regptr_L0
                LDA     ofile+2
                STA     _fcc_fpr0+2
                LDA     ofile
                STA     _fcc_fpr0
                LDA     4+base_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                RTL
base_FRAMESIZE   EQU     0
base_STKGUARD    EQU     0
                FGX2_EXPORT f
f            ENT
                PEI     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img18
                PEI     _fcc_img19
                PEI     _fcc_img20
                TSC
                SEC
                SBC     #f_FRAMESIZE-10
f_stkok        TCS
                LDA     6+f_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_img16
                LDA     8+f_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_img17
                STA     _fcc_ptr+2
                LDA     _fcc_img16
                PHA
                LDA     #2
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                BMI     _ptrptr_index_regptr_L1
                BEQ     _ptrptr_index_regptr_L1
_ptrptr_index_regptr_L3
                LDA     _fcc_img17
                STA     _fcc_ptr+2
                LDA     _fcc_img16
                PHA
                LDA     #2
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                STA     _fcc_tmp_b
                LDA     #4
                SEC
                SBC     _fcc_tmp_b
                BVC     _ptrptr_index_regptr_L4
                EOR     #$8000
_ptrptr_index_regptr_L4
                BMI     _ptrptr_index_regptr_L1
                LDA     pool_p+2
                STA     _fcc_fpr0+2
                LDA     pool_p
                STA     _fcc_fpr0
                LDA     _fcc_img17
                STA     _fcc_ptr+2
                LDA     _fcc_img16
                PHA
                LDA     #2
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                DEC
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                BRA     _ptrptr_index_regptr_L2
_ptrptr_index_regptr_L1
                LDA     #0
                STA     _fcc_fpr0
                STZ     _fcc_fpr0+2
_ptrptr_index_regptr_L2
                LDA     _fcc_fpr0+2
                STA     _fcc_img19
                LDA     _fcc_fpr0
                STA     _fcc_img18
                LDA     _fcc_img17
                STA     _fcc_ptr+2
                LDA     _fcc_img16
                PHA
                LDA     #0
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                BEQ     _ptrptr_index_regptr_L6
                BRL     _ptrptr_index_regptr_L5
_ptrptr_index_regptr_L6
                LDA     4+f_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                PHA
                FGX2_FARCALL base
                PLY
                LDA     _fcc_fpr0+2
                STA     7,S   ; fccstk d=0 b=7
                LDA     _fcc_fpr0
                STA     5,S   ; fccstk d=0 b=5
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_fpr0+2
                LDA     5,S   ; fccstk d=0 b=5
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BEQ     _ptrptr_index_regptr_L8
                LDA     _fcc_img17
                STA     _fcc_ptr+2
                LDA     _fcc_img16
                PHA
                LDA     #2
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                BMI     _ptrptr_index_regptr_L8
                LDA     _fcc_img17
                STA     _fcc_ptr+2
                LDA     _fcc_img16
                PHA
                LDA     #2
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                TAX
                SEC
                SBC     #4
                BVC     _ptrptr_index_regptr_L9
                EOR     #$8000
_ptrptr_index_regptr_L9
                BPL     _ptrptr_index_regptr_L8
                LDA     5,S   ; fccstk d=0 b=5
                PHA
                LDA     _fcc_img17
                STA     _fcc_ptr+2
                LDA     _fcc_img16
                PHA
                LDA     #2
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                ASL
                ASL
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                TAY
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_ptr+2
                TYA
                LDY     #2
                LDA     [_fcc_ptr],Y
                AND     #$00FF
                STA     _fcc_fpr0+2
                LDA     [_fcc_ptr]
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                AND     #$00FF
                ORA     _fcc_fpr0
                BNE     _ptrptr_index_regptr_L7
_ptrptr_index_regptr_L8
                LDA     #0
                TAY
                BRL     f_bandx
_ptrptr_index_regptr_L7
                LDA     #0
                STA     _fcc_img20
_ptrptr_index_regptr_L10
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img20
                TAX
                SEC
                SBC     #4
                BVC     _ptrptr_index_regptr_L13
                EOR     #$8000
_ptrptr_index_regptr_L13
                BPL     _ptrptr_index_regptr_L12
                LDA     5,S   ; fccstk d=0 b=5
                PHA
                LDA     _fcc_img17
                STA     _fcc_ptr+2
                LDA     _fcc_img16
                PHA
                LDA     #2
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                ASL
                ASL
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                TAY
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_ptr+2
                TYA
                LDY     #2
                LDA     [_fcc_ptr],Y
                AND     #$00FF
                STA     _fcc_fpr0+2
                LDA     [_fcc_ptr]
                STA     _fcc_fpr0
                LDA     pool_p+2
                STA     _fcc_fpr1+2
                LDA     pool_p
                STA     _fcc_fpr1
                LDA     _fcc_img20
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_fpr1
                STA     _fcc_fpr1
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BNE     _ptrptr_index_regptr_L14
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BNE     _ptrptr_index_regptr_L14
                LDA     _fcc_img20
                INC
                TAY
                BRA     f_bandx
_ptrptr_index_regptr_L14
_ptrptr_index_regptr_L11
                INC     _fcc_img20
                BRL     _ptrptr_index_regptr_L10
_ptrptr_index_regptr_L12
                LDA     #0
                TAY
                BRA     f_bandx
_ptrptr_index_regptr_L5
                LDA     _fcc_img19
                STA     _fcc_fpr0+2
                LDA     _fcc_img18
                STA     _fcc_fpr0
                STZ     _fcc_fpr1
                STZ     _fcc_fpr1+2
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BNE     _ptrptr_index_regptr_L15
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BNE     _ptrptr_index_regptr_L15
                LDA     #0
                BRA     _ptrptr_index_regptr_L16
_ptrptr_index_regptr_L15
                LDA     #1
_ptrptr_index_regptr_L16
                TAY
f_bandx
                TSC
                CLC
                ADC     #f_FRAMESIZE-10
                TCS
                PLA
                STA     _fcc_img20
                PLA
                STA     _fcc_img19
                PLA
                STA     _fcc_img18
                PLA
                STA     _fcc_img17
                PLA
                STA     _fcc_img16
                TYA
                RTL
f_FRAMESIZE   EQU     26
f_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #main_FRAMESIZE
main_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #pool
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0
                STA     pool_p
                LDA     _fcc_fpr0+2
                STA     pool_p+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #tab
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0
                STA     ofile
                LDA     _fcc_fpr0+2
                STA     ofile+2
                LDA     #tab
                PHA
                LDA     #2
                INC
                ASL
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #pool+48
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0+2
                STA     _fcc_ptr+2
                LDA     _fcc_fpr0
                TAY
                LDA     1,S
                TAX
                TYA
                STA:    $0000,X
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA:    $0002,X
                REP     #$20
                MX      %00
                PLA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PHA
                LDA     #0
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #0
                TAY
                LDA     1,S
                STA     _fcc_ptr
                STZ     _fcc_ptr+2
                TYA
                STA     [_fcc_ptr]
                PLA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PHA
                LDA     #2
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #1
                TAY
                LDA     1,S
                STA     _fcc_ptr
                STZ     _fcc_ptr+2
                TYA
                STA     [_fcc_ptr]
                PLA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PEI     _fcc_fpr0+2
                PHA
                LDA     #1
                PHA
                FGX2_FARCALL f
                PLY
                PLY
                PLY
                CMP     #3
                BNE     _ptrptr_index_regptr_L17
                LDA     #42
                BRA     _ptrptr_index_regptr_L18
_ptrptr_index_regptr_L17
                LDA     #1
_ptrptr_index_regptr_L18
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     4
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 6
