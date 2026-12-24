                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from getoptops.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT streq
streq            ENT
                PHA
streq_stkok
                LDA     4+streq_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_img1
                LDA     6+streq_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_img2
                LDA     8+streq_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_img3
                LDA     10+streq_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                STA     _fcc_img4
                LDA     #0
                STA     _fcc_img0
_getoptops_L0
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img2
                STA     _fcc_ptr+2
                LDA     _fcc_img1
                PHA
                LDA     _fcc_img0
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                BEQ     _getoptops_L1
                LDA     _fcc_img2
                STA     _fcc_ptr+2
                LDA     _fcc_img1
                PHA
                LDA     _fcc_img0
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                PHA
                LDA     _fcc_img4
                STA     _fcc_ptr+2
                LDA     _fcc_img3
                PHA
                LDA     _fcc_img0
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BNE     _getoptops_L1
                INC     _fcc_img0
                BRA     _getoptops_L0
_getoptops_L1
                LDA     _fcc_img2
                STA     _fcc_ptr+2
                LDA     _fcc_img1
                PHA
                LDA     _fcc_img0
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                PHA
                LDA     _fcc_img4
                STA     _fcc_ptr+2
                LDA     _fcc_img3
                PHA
                LDA     _fcc_img0
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                STA     _fcc_tmp_b
                PLA
                JSR     _fcc_eq16
                PLX
                RTL
streq_FRAMESIZE   EQU     2
streq_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_img16
                PEI     _fcc_img17
                TSC
                SEC
                SBC     #main_FRAMESIZE-4
main_stkok        TCS
                LDA     #0
                STA     1,S   ; fccstk d=0 b=1
                STZ     _fcc_img17
                LDA     #0
                STA     7,S   ; fccstk d=0 b=7
                LDA     #0
                STA     9,S   ; fccstk d=0 b=9
                LDA     #0
                STA     11,S   ; fccstk d=0 b=11
                LDA     #0
                STA     13,S   ; fccstk d=0 b=13
                LDA     #av
                PHA
                LDA     #0
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_getoptops_S0
                STA     _fcc_fpr0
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
                LDA     #av
                PHA
                LDA     #4
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_getoptops_S1
                STA     _fcc_fpr0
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
                LDA     #av
                PHA
                LDA     #8
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_getoptops_S2
                STA     _fcc_fpr0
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
                LDA     #av
                PHA
                LDA     #12
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_getoptops_S3
                STA     _fcc_fpr0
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
                LDA     #av
                PHA
                LDA     #16
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_getoptops_S4
                STA     _fcc_fpr0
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
                LDA     #av
                PHA
                LDA     #20
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_getoptops_S5
                STA     _fcc_fpr0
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
                LDA     #av
                PHA
                LDA     #24
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_getoptops_S6
                STA     _fcc_fpr0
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
                LDA     #av
                PHA
                LDA     #28
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #0
                TAY
                LDA     1,S
                TAX
                TYA
                STA:    $0000,X
                SEP     #$20
                MX      %10
                LDA     #0
                STA:    $0002,X
                REP     #$20
                MX      %00
                PLA
                LDA     #0
                STA     opterr
_getoptops_L2
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_getoptops_S7
                PEI     _fcc_fpr0+2
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #av
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     #7
                PHA
                FGX2_FARCALL getopt
                TAY
                TSC
                CLC
                ADC     #10
                TCS
                TYA
                STA     _fcc_img16
                CMP     #$FFFF
                BNE     *+5
                BRL     _getoptops_L3
                LDA     _fcc_img16
                CMP     #108
                BNE     _getoptops_L4
                LDA     _fcc_img17
                TAX
                ORA     #1
                STA     _fcc_img17
                BRL     _getoptops_L5
_getoptops_L4
                LDA     _fcc_img16
                CMP     #97
                BNE     _getoptops_L6
                LDA     _fcc_img17
                TAX
                ORA     #2
                STA     _fcc_img17
                BRL     _getoptops_L7
_getoptops_L6
                LDA     _fcc_img16
                CMP     #111
                BNE     _getoptops_L8
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_getoptops_S3
                PEI     _fcc_fpr0+2
                PHA
                LDA     optarg+2
                STA     _fcc_fpr0+2
                LDA     optarg
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL streq
                PLY
                PLY
                PLY
                PLY
                CMP     #0
                BEQ     _getoptops_L9
                LDA     #1
                STA     9,S   ; fccstk d=0 b=9
_getoptops_L9
                BRA     _getoptops_L10
_getoptops_L8
                LDA     _fcc_img16
                CMP     #102
                BNE     _getoptops_L11
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_getoptops_S8
                PEI     _fcc_fpr0+2
                PHA
                LDA     optarg+2
                STA     _fcc_fpr0+2
                LDA     optarg
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL streq
                PLY
                PLY
                PLY
                PLY
                CMP     #0
                BEQ     _getoptops_L12
                LDA     #1
                STA     7,S   ; fccstk d=0 b=7
_getoptops_L12
                BRA     _getoptops_L13
_getoptops_L11
                LDA     _fcc_img16
                TAX
                CMP     #63
                BNE     _getoptops_L14
                LDA     optopt
                TAX
                CMP     #122
                BNE     _getoptops_L15
                LDA     #1
                STA     11,S   ; fccstk d=0 b=11
_getoptops_L15
                BRA     _getoptops_L16
_getoptops_L14
                LDA     #$FFFF
                STA     13,S   ; fccstk d=0 b=13
_getoptops_L16
_getoptops_L13
_getoptops_L10
_getoptops_L7
_getoptops_L5
                BRL     _getoptops_L2
_getoptops_L3
                LDA     _fcc_img17
                TAX
                CMP     #3
                BNE     _getoptops_L17
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #6
                STA     1,S   ; fccstk d=0 b=1
_getoptops_L17
                LDA     9,S   ; fccstk d=0 b=9
                BEQ     _getoptops_L18
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #6
                STA     1,S   ; fccstk d=0 b=1
_getoptops_L18
                LDA     7,S   ; fccstk d=0 b=7
                BEQ     _getoptops_L19
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #6
                STA     1,S   ; fccstk d=0 b=1
_getoptops_L19
                LDA     11,S   ; fccstk d=0 b=11
                BEQ     _getoptops_L20
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #6
                STA     1,S   ; fccstk d=0 b=1
_getoptops_L20
                LDA     13,S   ; fccstk d=0 b=13
                BNE     _getoptops_L21
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #6
                STA     1,S   ; fccstk d=0 b=1
_getoptops_L21
                LDA     optind
                CMP     #6
                BNE     _getoptops_L22
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #6
                STA     1,S   ; fccstk d=0 b=1
_getoptops_L22
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_getoptops_S6
                PEI     _fcc_fpr0+2
                PHA
                LDA     optind
                ASL
                ASL
                TAX
                SEP     #$20
                MX      %10
                LDA:    av+2,X
                STA     _fcc_fpr0+2
                STZ     _fcc_fpr0+3
                REP     #$20
                MX      %00
                LDA:    av,X
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL streq
                PLY
                PLY
                PLY
                PLY
                CMP     #0
                BEQ     _getoptops_L23
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #6
                STA     1,S   ; fccstk d=0 b=1
_getoptops_L23
                LDA     1,S   ; fccstk d=0 b=1
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                PLA
                STA     _fcc_img17
                PLA
                STA     _fcc_img16
                TYA
                RTL
main_FRAMESIZE   EQU     18
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 7
