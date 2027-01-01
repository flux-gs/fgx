                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from ptr_store_value.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT id
id            ENT
id_stkok
                INC     calls
                LDA     4+id_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                RTL
id_FRAMESIZE   EQU     0
id_STKGUARD    EQU     0
                FGX2_EXPORT same
same            ENT
same_stkok
                LDA     4+same_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_img0
                LDA     6+same_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_img1
                LDA     8+same_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_img2
                LDA     10+same_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                STA     _fcc_img3
_ptr_store_value_L0
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     [_fcc_img0]
                AND     #$00FF
                CMP     #0
                BEQ     _ptr_store_value_L1
                LDA     [_fcc_img0]
                AND     #$00FF
                PHA
                LDA     [_fcc_img2]
                AND     #$00FF
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BNE     _ptr_store_value_L1
                INC     _fcc_img0
                LDA     _fcc_img3
                STA     _fcc_ptr+2
                INC     _fcc_img2
                BRA     _ptr_store_value_L0
_ptr_store_value_L1
                LDA     [_fcc_img0]
                AND     #$00FF
                PHA
                LDA     [_fcc_img2]
                AND     #$00FF
                STA     _fcc_tmp_b
                PLA
                JSR     _fcc_eq16
                RTL
same_FRAMESIZE   EQU     0
same_STKGUARD    EQU     0
                FGX2_EXPORT copy
copy            ENT
                PHA
copy_stkok
                LDA     4+copy_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_img1
                LDA     6+copy_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_img2
                LDA     8+copy_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_img3
                LDA     10+copy_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                STA     _fcc_img4
                LDA     #0
                STA     _fcc_img0
_ptr_store_value_L2
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     [_fcc_img3]
                INC     _fcc_img3
                SEP     #$20
                MX      %10
                STA     [_fcc_img1]
                REP     #$20
                MX      %00
                INC     _fcc_img1
                AND     #$00FF
                BEQ     _ptr_store_value_L3
                INC     _fcc_img0
                BRA     _ptr_store_value_L2
_ptr_store_value_L3
                LDA     _fcc_img0
                PLX
                RTL
copy_FRAMESIZE   EQU     2
copy_STKGUARD    EQU     0
                FGX2_EXPORT copyn
copyn            ENT
copyn_stkok
                LDA     12+copyn_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                STA     _fcc_img0
                LDA     4+copyn_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_img1
                LDA     6+copyn_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_img2
                LDA     8+copyn_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_img3
                LDA     10+copyn_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                STA     _fcc_img4
_ptr_store_value_L4
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     [_fcc_img3]
                INC     _fcc_img3
                SEP     #$20
                MX      %10
                STA     [_fcc_img1]
                REP     #$20
                MX      %00
                INC     _fcc_img1
                AND     #$00FF
                BEQ     _ptr_store_value_L6
_ptr_store_value_L7
_ptr_store_value_L5
                DEC     _fcc_img0
                BNE     _ptr_store_value_L4
_ptr_store_value_L6
                LDA     _fcc_img0
                RTL
copyn_FRAMESIZE   EQU     0
copyn_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_img16
                PEI     _fcc_img17
                PEI     _fcc_img18
                PEI     _fcc_img19
                PEI     _fcc_img20
                PEI     _fcc_img21
                PEI     _fcc_img22
                PEI     _fcc_img23
                PEI     _fcc_img24
                PEI     _fcc_img25
                PEI     _fcc_img26
                PEI     _fcc_img27
                PEI     _fcc_img28
                TSC
                SEC
                SBC     #main_FRAMESIZE-26
main_stkok        TCS
                LDA     #0
                STA     25,S   ; fccstk d=0 b=25
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_ptr_store_value_S0
                PEI     _fcc_fpr0+2
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #a
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL copy
                PLY
                PLY
                PLY
                PLY
                CMP     #5
                BNE     _ptr_store_value_L8
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_ptr_store_value_S0
                PEI     _fcc_fpr0+2
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #a
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL same
                PLY
                PLY
                PLY
                PLY
                CMP     #0
                BEQ     _ptr_store_value_L8
                LDX     #5
                LDA:    a,X
                AND     #$00FF
                BNE     _ptr_store_value_L8
                LDA     25,S   ; fccstk d=0 b=25
                CLC
                ADC     #3
                STA     25,S   ; fccstk d=0 b=25
_ptr_store_value_L8
                LDA     #9
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_ptr_store_value_S1
                PEI     _fcc_fpr0+2
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #b
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL copyn
                TAY
                TSC
                CLC
                ADC     #10
                TCS
                TYA
                CMP     #6
                BNE     _ptr_store_value_L9
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_ptr_store_value_S1
                PEI     _fcc_fpr0+2
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #b
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL same
                PLY
                PLY
                PLY
                PLY
                CMP     #0
                BEQ     _ptr_store_value_L9
                LDA     25,S   ; fccstk d=0 b=25
                CLC
                ADC     #3
                STA     25,S   ; fccstk d=0 b=25
_ptr_store_value_L9
                LDA     #2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_ptr_store_value_S2
                PEI     _fcc_fpr0+2
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #b
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL copyn
                TAY
                TSC
                CLC
                ADC     #10
                TCS
                TYA
                BNE     _ptr_store_value_L10
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_ptr_store_value_S3
                PEI     _fcc_fpr0+2
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #b
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL same
                PLY
                PLY
                PLY
                PLY
                CMP     #0
                BEQ     _ptr_store_value_L10
                LDA     25,S   ; fccstk d=0 b=25
                CLC
                ADC     #3
                STA     25,S   ; fccstk d=0 b=25
_ptr_store_value_L10
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #a
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0+2
                STA     _fcc_img17
                LDA     _fcc_fpr0
                STA     _fcc_img16
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #b
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0+2
                STA     _fcc_img19
                LDA     _fcc_fpr0
                STA     _fcc_img18
                LDA     #0
                STA     _fcc_img26
_ptr_store_value_L11
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img26
                SEC
                SBC     #3
                BVC     _ptr_store_value_L14
                EOR     #$8000
_ptr_store_value_L14
                BPL     _ptr_store_value_L13
                LDA     _fcc_img17
                STA     _fcc_ptr+2
                LDA     _fcc_img16
                STA     _fcc_tmp_b
                INC
                STA     _fcc_img16
                LDA     _fcc_tmp_b
                TAY
                LDA     _fcc_ptr+2
                PHA
                TYA
                PHA
                LDA     _fcc_img19
                STA     _fcc_ptr+2
                LDA     _fcc_img18
                STA     _fcc_tmp_b
                INC
                STA     _fcc_img18
                LDA     _fcc_tmp_b
                TAY
                LDA     _fcc_ptr+2
                PHA
                TYA
                PHA
                LDA     _fcc_img26
                CLC
                ADC     #107
                TAY
                LDA     1,S
                STA     _fcc_ptr
                LDA     3,S
                STA     _fcc_ptr+2
                TYA
                SEP     #$20
                MX      %10
                STA     [_fcc_ptr]
                REP     #$20
                MX      %00
                PLA
                PLA
                TYA
                AND     #$00FF
                TAY
                LDA     1,S
                STA     _fcc_ptr
                LDA     3,S
                STA     _fcc_ptr+2
                TYA
                SEP     #$20
                MX      %10
                STA     [_fcc_ptr]
                REP     #$20
                MX      %00
                PLA
                PLA
                TYA
_ptr_store_value_L12
                INC     _fcc_img26
                BRA     _ptr_store_value_L11
_ptr_store_value_L13
                LDX     #0
                LDA:    a,X
                AND     #$00FF
                CMP     #107
                BNE     _ptr_store_value_L15
                LDX     #2
                LDA:    a,X
                AND     #$00FF
                CMP     #109
                BNE     _ptr_store_value_L15
                LDX     #2
                LDA:    b,X
                AND     #$00FF
                CMP     #109
                BNE     _ptr_store_value_L15
                LDA     #a+3
                STA     _fcc_fpr1
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     _fcc_img16
                CMP     _fcc_fpr1
                BNE     _ptr_store_value_L15
                SEP     #$20
                MX      %10
                LDA     _fcc_img17
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BNE     _ptr_store_value_L15
                LDA     #b+3
                STA     _fcc_fpr1
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     _fcc_img18
                CMP     _fcc_fpr1
                BNE     _ptr_store_value_L15
                SEP     #$20
                MX      %10
                LDA     _fcc_img19
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BNE     _ptr_store_value_L15
                LDA     25,S   ; fccstk d=0 b=25
                CLC
                ADC     #3
                STA     25,S   ; fccstk d=0 b=25
_ptr_store_value_L15
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #a
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0+2
                STA     _fcc_img17
                LDA     _fcc_fpr0
                STA     _fcc_img16
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #b
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0+2
                STA     _fcc_img19
                LDA     _fcc_fpr0
                STA     _fcc_img18
                STZ     _fcc_img27
                LDA     #0
                STA     _fcc_img26
_ptr_store_value_L16
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img26
                SEC
                SBC     #3
                BVC     _ptr_store_value_L19
                EOR     #$8000
_ptr_store_value_L19
                BMI     *+5
                BRL     _ptr_store_value_L18
                LDA     _fcc_img27
                PHA
                LDA     _fcc_img17
                STA     _fcc_ptr+2
                LDA     _fcc_img16
                STA     _fcc_tmp_b
                INC
                STA     _fcc_img16
                LDA     _fcc_tmp_b
                TAY
                LDA     _fcc_ptr+2
                PHA
                TYA
                PHA
                LDA     _fcc_img19
                STA     _fcc_ptr+2
                LDA     _fcc_img18
                STA     _fcc_tmp_b
                INC
                STA     _fcc_img18
                LDA     _fcc_tmp_b
                TAY
                LDA     _fcc_ptr+2
                PHA
                TYA
                PHA
                LDA     _fcc_img26
                INC
                TAY
                LDA     1,S
                STA     _fcc_ptr
                LDA     3,S
                STA     _fcc_ptr+2
                TYA
                SEP     #$20
                MX      %10
                STA     [_fcc_ptr]
                REP     #$20
                MX      %00
                PLA
                PLA
                TYA
                AND     #$00FF
                TAY
                LDA     1,S
                STA     _fcc_ptr
                LDA     3,S
                STA     _fcc_ptr+2
                TYA
                SEP     #$20
                MX      %10
                STA     [_fcc_ptr]
                REP     #$20
                MX      %00
                PLA
                PLA
                TYA
                AND     #$00FF
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     _fcc_img27
_ptr_store_value_L17
                INC     _fcc_img26
                BRL     _ptr_store_value_L16
_ptr_store_value_L18
                LDA     _fcc_img27
                CMP     #60
                BNE     _ptr_store_value_L20
                LDX     #1
                LDA:    a,X
                AND     #$00FF
                CMP     #2
                BNE     _ptr_store_value_L20
                LDX     #2
                LDA:    b,X
                AND     #$00FF
                CMP     #3
                BNE     _ptr_store_value_L20
                LDA     25,S   ; fccstk d=0 b=25
                CLC
                ADC     #3
                STA     25,S   ; fccstk d=0 b=25
_ptr_store_value_L20
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #a
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0+2
                STA     _fcc_img17
                LDA     _fcc_fpr0
                STA     _fcc_img16
                STZ     _fcc_img27
                LDA     #0
                STA     _fcc_img26
_ptr_store_value_L21
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img26
                SEC
                SBC     #2
                BVC     _ptr_store_value_L24
                EOR     #$8000
_ptr_store_value_L24
                BPL     _ptr_store_value_L23
                LDA     _fcc_img27
                PHA
                LDA     _fcc_img17
                STA     _fcc_ptr+2
                LDA     _fcc_img16
                STA     _fcc_tmp_b
                INC
                STA     _fcc_img16
                LDA     _fcc_tmp_b
                TAY
                LDA     _fcc_ptr+2
                PHA
                TYA
                PHA
                LDA     _fcc_img26
                CLC
                ADC     #321
                TAY
                LDA     1,S
                STA     _fcc_ptr
                LDA     3,S
                STA     _fcc_ptr+2
                TYA
                SEP     #$20
                MX      %10
                STA     [_fcc_ptr]
                REP     #$20
                MX      %00
                PLA
                PLA
                TYA
                AND     #$00FF
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     _fcc_img27
_ptr_store_value_L22
                INC     _fcc_img26
                BRA     _ptr_store_value_L21
_ptr_store_value_L23
                LDX     _fcc_img27
                LDA     #65
                TAY
                TYA
                CLC
                ADC     #66
                STA     _fcc_tmp_b
                TXA
                CMP     _fcc_tmp_b
                BNE     _ptr_store_value_L25
                LDA     #a+2
                STA     _fcc_fpr1
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     _fcc_img16
                CMP     _fcc_fpr1
                BNE     _ptr_store_value_L25
                SEP     #$20
                MX      %10
                LDA     _fcc_img17
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BNE     _ptr_store_value_L25
                LDA     25,S   ; fccstk d=0 b=25
                CLC
                ADC     #3
                STA     25,S   ; fccstk d=0 b=25
_ptr_store_value_L25
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #c
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0+2
                STA     _fcc_img17
                LDA     _fcc_fpr0
                STA     _fcc_img16
                STZ     _fcc_img27
                LDA     #0
                STA     _fcc_img26
_ptr_store_value_L26
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img26
                SEC
                SBC     #4
                BVC     _ptr_store_value_L29
                EOR     #$8000
_ptr_store_value_L29
                BPL     _ptr_store_value_L28
                LDA     _fcc_img27
                PHA
                LDA     _fcc_img17
                STA     _fcc_ptr+2
                LDA     _fcc_img16
                STA     _fcc_tmp_b
                INC
                STA     _fcc_img16
                LDA     _fcc_tmp_b
                TAY
                LDA     _fcc_ptr+2
                PHA
                TYA
                PHA
                LDA     _fcc_img26
                ASL
                PHA
                FGX2_FARCALL id
                PLY
                TAY
                LDA     1,S
                STA     _fcc_ptr
                LDA     3,S
                STA     _fcc_ptr+2
                TYA
                SEP     #$20
                MX      %10
                STA     [_fcc_ptr]
                REP     #$20
                MX      %00
                PLA
                PLA
                TYA
                AND     #$00FF
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     _fcc_img27
_ptr_store_value_L27
                INC     _fcc_img26
                BRA     _ptr_store_value_L26
_ptr_store_value_L28
                LDA     _fcc_img27
                CMP     #12
                BNE     _ptr_store_value_L30
                LDA     calls
                CMP     #4
                BNE     _ptr_store_value_L30
                LDX     #3
                LDA:    c,X
                AND     #$00FF
                CMP     #6
                BNE     _ptr_store_value_L30
                LDA     #c+4
                STA     _fcc_fpr1
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     _fcc_img16
                CMP     _fcc_fpr1
                BNE     _ptr_store_value_L30
                SEP     #$20
                MX      %10
                LDA     _fcc_img17
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BNE     _ptr_store_value_L30
                LDA     25,S   ; fccstk d=0 b=25
                CLC
                ADC     #3
                STA     25,S   ; fccstk d=0 b=25
_ptr_store_value_L30
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #c
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0+2
                STA     _fcc_img17
                LDA     _fcc_fpr0
                STA     _fcc_img16
                STZ     _fcc_img27
                LDA     #0
                STA     _fcc_img26
_ptr_store_value_L31
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img26
                SEC
                SBC     #4
                BVC     _ptr_store_value_L34
                EOR     #$8000
_ptr_store_value_L34
                BPL     _ptr_store_value_L33
                LDA     _fcc_img27
                PHA
                LDA     _fcc_img17
                STA     _fcc_ptr+2
                LDA     _fcc_img16
                STA     _fcc_tmp_b
                INC
                STA     _fcc_img16
                LDA     _fcc_tmp_b
                TAY
                LDA     _fcc_ptr+2
                PHA
                TYA
                PHA
                LDA     _fcc_img26
                AND     #1
                BEQ     _ptr_store_value_L35
                LDA     #97
                BRA     _ptr_store_value_L36
_ptr_store_value_L35
                LDA     #98
_ptr_store_value_L36
                TAY
                LDA     1,S
                STA     _fcc_ptr
                LDA     3,S
                STA     _fcc_ptr+2
                TYA
                SEP     #$20
                MX      %10
                STA     [_fcc_ptr]
                REP     #$20
                MX      %00
                PLA
                PLA
                TYA
                AND     #$00FF
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     _fcc_img27
_ptr_store_value_L32
                INC     _fcc_img26
                BRA     _ptr_store_value_L31
_ptr_store_value_L33
                LDX     _fcc_img27
                LDA     #194
                TAY
                TYA
                CLC
                ADC     #196
                STA     _fcc_tmp_b
                TXA
                CMP     _fcc_tmp_b
                BNE     _ptr_store_value_L37
                LDX     #0
                LDA:    c,X
                AND     #$00FF
                TAX
                CMP     #98
                BNE     _ptr_store_value_L37
                LDX     #3
                LDA:    c,X
                AND     #$00FF
                TAX
                CMP     #97
                BNE     _ptr_store_value_L37
                LDA     25,S   ; fccstk d=0 b=25
                TAX
                CLC
                ADC     #3
                STA     25,S   ; fccstk d=0 b=25
_ptr_store_value_L37
                LDA     #a+4
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0+2
                STA     _fcc_img17
                LDA     _fcc_fpr0
                STA     _fcc_img16
                STZ     _fcc_img27
                LDA     #4
                STA     _fcc_img26
_ptr_store_value_L38
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #a
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr1
                CMP     _fcc_img16
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr1+2
                SBC     _fcc_img17
                REP     #$20
                MX      %00
                BCS     _ptr_store_value_L40
                LDA     _fcc_img27
                ASL
                PHA
                LDA     _fcc_img26
                SEP     #$20
                MX      %10
                STA     [_fcc_img16]
                REP     #$20
                MX      %00
                DEC     _fcc_img16
                AND     #$00FF
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     _fcc_img27
_ptr_store_value_L39
                DEC     _fcc_img26
                BRA     _ptr_store_value_L38
_ptr_store_value_L40
                LDX     _fcc_img27
                LDA     #32
                TAY
                TYA
                CLC
                ADC     #12
                TAY
                TYA
                CLC
                ADC     #4
                TAY
                TYA
                INC
                STA     _fcc_tmp_b
                TXA
                CMP     _fcc_tmp_b
                BNE     _ptr_store_value_L41
                LDX     #4
                LDA:    a,X
                AND     #$00FF
                CMP     #4
                BNE     _ptr_store_value_L41
                LDX     #1
                LDA:    a,X
                AND     #$00FF
                CMP     #1
                BNE     _ptr_store_value_L41
                LDA     _fcc_img16
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #a
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_img16
                CMP     _fcc_fpr1
                BNE     _ptr_store_value_L41
                SEP     #$20
                MX      %10
                LDA     _fcc_img17
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BNE     _ptr_store_value_L41
                LDA     25,S   ; fccstk d=0 b=25
                CLC
                ADC     #3
                STA     25,S   ; fccstk d=0 b=25
_ptr_store_value_L41
                LDA     #0
                STA     _fcc_img26
_ptr_store_value_L42
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img26
                TAX
                SEC
                SBC     #7
                BVC     _ptr_store_value_L45
                EOR     #$8000
_ptr_store_value_L45
                BPL     _ptr_store_value_L44
                LDA     #ia
                PHA
                LDA     _fcc_img26
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     _fcc_img26
                INC
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                TAY
                LDA     1,S
                TAX
                TYA
                STA:    $0000,X
                PLA
_ptr_store_value_L43
                INC     _fcc_img26
                BRA     _ptr_store_value_L42
_ptr_store_value_L44
                LDA     #0
                STA     ia+14
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #ib
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0+2
                STA     _fcc_img21
                LDA     _fcc_fpr0
                STA     _fcc_img20
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #ia
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0+2
                STA     _fcc_img23
                LDA     _fcc_fpr0
                STA     _fcc_img22
                LDA     #0
                STA     _fcc_img27
_ptr_store_value_L46
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     [_fcc_img22]
                INC     _fcc_img22
                INC     _fcc_img22
                STA     [_fcc_img20]
                INC     _fcc_img20
                INC     _fcc_img20
                CMP     #0
                BEQ     _ptr_store_value_L47
                INC     _fcc_img27
                BRA     _ptr_store_value_L46
_ptr_store_value_L47
                LDA     _fcc_img27
                CMP     #7
                BNE     _ptr_store_value_L48
                LDX     #12
                LDA:    ib,X
                CMP     #1792
                BNE     _ptr_store_value_L48
                LDX     #14
                LDA:    ib,X
                CMP     #0
                BNE     _ptr_store_value_L48
                LDA     #ib+16
                STA     _fcc_fpr1
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     _fcc_img20
                CMP     _fcc_fpr1
                BNE     _ptr_store_value_L48
                SEP     #$20
                MX      %10
                LDA     _fcc_img21
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BNE     _ptr_store_value_L48
                LDA     #ia+16
                STA     _fcc_fpr1
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     _fcc_img22
                CMP     _fcc_fpr1
                BNE     _ptr_store_value_L48
                SEP     #$20
                MX      %10
                LDA     _fcc_img23
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BNE     _ptr_store_value_L48
                LDA     25,S   ; fccstk d=0 b=25
                CLC
                ADC     #3
                STA     25,S   ; fccstk d=0 b=25
_ptr_store_value_L48
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #ib
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0+2
                STA     _fcc_img21
                LDA     _fcc_fpr0
                STA     _fcc_img20
                STZ     _fcc_img28
                LDA     #0
                STA     _fcc_img26
_ptr_store_value_L49
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img26
                SEC
                SBC     #3
                BVC     _ptr_store_value_L52
                EOR     #$8000
_ptr_store_value_L52
                BPL     _ptr_store_value_L51
                LDA     _fcc_img28
                PHA
                LDA     _fcc_img21
                STA     _fcc_ptr+2
                LDA     _fcc_img20
                STA     _fcc_tmp_b
                INC
                INC
                STA     _fcc_img20
                LDA     _fcc_tmp_b
                TAY
                LDA     _fcc_ptr+2
                PHA
                TYA
                PHA
                LDA     _fcc_img26
                INC
                STA     _fcc_tmp_b
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                ASL
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                TAY
                LDA     1,S
                STA     _fcc_ptr
                LDA     3,S
                STA     _fcc_ptr+2
                TYA
                STA     [_fcc_ptr]
                PLA
                PLA
                TYA
                STA     _fcc_tmp_b
                PLA
                EOR     _fcc_tmp_b
                STA     _fcc_img28
_ptr_store_value_L50
                INC     _fcc_img26
                BRA     _ptr_store_value_L49
_ptr_store_value_L51
                LDA     _fcc_img28
                BNE     _ptr_store_value_L53
                LDX     #4
                LDA:    ib,X
                CMP     #13107
                BNE     _ptr_store_value_L53
                LDA     25,S   ; fccstk d=0 b=25
                CLC
                ADC     #3
                STA     25,S   ; fccstk d=0 b=25
_ptr_store_value_L53
                LDA     #ib+6
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_fpr0+2
                STA     _fcc_img21
                LDA     _fcc_fpr0
                STA     _fcc_img20
                STZ     _fcc_img27
                LDA     #0
                STA     _fcc_img26
_ptr_store_value_L54
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img26
                SEC
                SBC     #3
                BVC     _ptr_store_value_L57
                EOR     #$8000
_ptr_store_value_L57
                BPL     _ptr_store_value_L56
                LDA     _fcc_img26
                STA     [_fcc_img20]
                DEC     _fcc_img20
                DEC     _fcc_img20
                CMP     #0
                BNE     _ptr_store_value_L58
                INC     _fcc_img27
_ptr_store_value_L58
_ptr_store_value_L55
                INC     _fcc_img26
                BRA     _ptr_store_value_L54
_ptr_store_value_L56
                LDA     _fcc_img27
                CMP     #1
                BNE     _ptr_store_value_L59
                LDX     #6
                LDA:    ib,X
                CMP     #0
                BNE     _ptr_store_value_L59
                LDX     #2
                LDA:    ib,X
                CMP     #2
                BNE     _ptr_store_value_L59
                LDA     _fcc_img20
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #ib
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_img20
                CMP     _fcc_fpr1
                BNE     _ptr_store_value_L59
                SEP     #$20
                MX      %10
                LDA     _fcc_img21
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BNE     _ptr_store_value_L59
                LDA     25,S   ; fccstk d=0 b=25
                CLC
                ADC     #3
                STA     25,S   ; fccstk d=0 b=25
_ptr_store_value_L59
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #a
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0+2
                STA     _fcc_img17
                LDA     _fcc_fpr0
                STA     _fcc_img16
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_ptr_store_value_S4
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img19
                LDA     _fcc_fpr0
                STA     _fcc_img18
                LDA     #0
                STA     _fcc_img27
_ptr_store_value_L60
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     [_fcc_img18]
                AND     #$00FF
                CMP     #58
                BEQ     _ptr_store_value_L61
                LDA     [_fcc_img18]
                INC     _fcc_img18
                SEP     #$20
                MX      %10
                STA     [_fcc_img16]
                REP     #$20
                MX      %00
                INC     _fcc_img16
                AND     #$00FF
                BEQ     _ptr_store_value_L61
                INC     _fcc_img27
                BRA     _ptr_store_value_L60
_ptr_store_value_L61
                LDA     #0
                SEP     #$20
                MX      %10
                STA     [_fcc_img16]
                REP     #$20
                MX      %00
                LDA     _fcc_img27
                CMP     #2
                BNE     _ptr_store_value_L62
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_ptr_store_value_S5
                PEI     _fcc_fpr0+2
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #a
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL same
                PLY
                PLY
                PLY
                PLY
                CMP     #0
                BEQ     _ptr_store_value_L62
                LDA     [_fcc_img18]
                AND     #$00FF
                CMP     #58
                BNE     _ptr_store_value_L62
                LDA     25,S   ; fccstk d=0 b=25
                CLC
                ADC     #3
                STA     25,S   ; fccstk d=0 b=25
_ptr_store_value_L62
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #b
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0+2
                STA     _fcc_img25
                LDA     _fcc_fpr0
                STA     _fcc_img24
                LDA     #0
                STA     _fcc_img26
_ptr_store_value_L63
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img26
                TAX
                SEC
                SBC     #2
                BVC     _ptr_store_value_L66
                EOR     #$8000
_ptr_store_value_L66
                BPL     _ptr_store_value_L65
                LDA     _fcc_img25
                STA     _fcc_fpr0+2
                LDA     _fcc_img24
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img17
                LDA     _fcc_fpr0
                STA     _fcc_img16
_ptr_store_value_L67
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     [_fcc_img18]
                INC     _fcc_img18
                SEP     #$20
                MX      %10
                STA     [_fcc_img16]
                REP     #$20
                MX      %00
                INC     _fcc_img16
                AND     #$00FF
                BNE     _ptr_store_value_L67
_ptr_store_value_L68
                LDA     _fcc_img17
                STA     _fcc_img25
                LDA     _fcc_img16
                STA     _fcc_img24
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_ptr_store_value_S6
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img19
                LDA     _fcc_fpr0
                STA     _fcc_img18
_ptr_store_value_L64
                INC     _fcc_img26
                BRA     _ptr_store_value_L63
_ptr_store_value_L65
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_ptr_store_value_S7
                PEI     _fcc_fpr0+2
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #b
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL same
                PLY
                PLY
                PLY
                PLY
                CMP     #0
                BEQ     _ptr_store_value_L69
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_ptr_store_value_S6
                PEI     _fcc_fpr0+2
                PHA
                LDA     #b+4
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL same
                PLY
                PLY
                PLY
                PLY
                CMP     #0
                BEQ     _ptr_store_value_L69
                LDA     #b+7
                STA     _fcc_fpr1
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     _fcc_img24
                CMP     _fcc_fpr1
                BNE     _ptr_store_value_L69
                SEP     #$20
                MX      %10
                LDA     _fcc_img25
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BNE     _ptr_store_value_L69
                LDA     25,S   ; fccstk d=0 b=25
                CLC
                ADC     #3
                STA     25,S   ; fccstk d=0 b=25
_ptr_store_value_L69
                LDA     25,S   ; fccstk d=0 b=25
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-26
                TCS
                PLA
                STA     _fcc_img28
                PLA
                STA     _fcc_img27
                PLA
                STA     _fcc_img26
                PLA
                STA     _fcc_img25
                PLA
                STA     _fcc_img24
                PLA
                STA     _fcc_img23
                PLA
                STA     _fcc_img22
                PLA
                STA     _fcc_img21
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
main_FRAMESIZE   EQU     54
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 16
