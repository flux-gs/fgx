                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from clhash.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT cl_hash_idiom
cl_hash_idiom            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #cl_hash_idiom_FRAMESIZE
                DO      cl_hash_idiom_STKGUARD
                BCC     cl_hash_idiom_stkovf
                CMP     _fcc_stkfloor
                BCS     cl_hash_idiom_stkok
cl_hash_idiom_stkovf       JMP     _fcc_stkoflow
                FIN
cl_hash_idiom_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                SEP     #$20
                MX      %10
                LDA     htab+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     htab
                STA     _fcc_fpr0
                DO      8+cl_hash_idiom_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+cl_hash_idiom_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+cl_hash_idiom_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_long_hi
                DO      6+cl_hash_idiom_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+cl_hash_idiom_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+cl_hash_idiom_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     3,S   ; fccstk d=0 b=3
                LDA     _fcc_fpr0
                STA     1,S   ; fccstk d=0 b=1
                LDA     #$FFFF
                STA     _fcc_img0
                TAY
                JSR     _fcc_long_from_int
                LDA     _fcc_long_hi
                STA     _fcc_img1
                TYA
                DO      8+cl_hash_idiom_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+cl_hash_idiom_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+cl_hash_idiom_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_long_hi
                DO      6+cl_hash_idiom_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+cl_hash_idiom_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+cl_hash_idiom_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                LDX     #16
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_sub
                STA     _fcc_img2
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img3
                TYA
_clhash_L0
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                LDA     #16
                ASL
                ASL
                STA     _fcc_tmp_b
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     _fcc_img1
                STA     _fcc_long_hi
                LDA     _fcc_img0
                STA     [_fcc_fpr0]
                TAX
                LDA     _fcc_long_hi
                LDY     #2
                STA     [_fcc_fpr0],Y
                TXA
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                LDA     #15
                ASL
                ASL
                STA     _fcc_tmp_b
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     _fcc_img1
                STA     _fcc_long_hi
                LDA     _fcc_img0
                STA     [_fcc_fpr0]
                TAX
                LDA     _fcc_long_hi
                LDY     #2
                STA     [_fcc_fpr0],Y
                TXA
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                LDA     #14
                ASL
                ASL
                STA     _fcc_tmp_b
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     _fcc_img1
                STA     _fcc_long_hi
                LDA     _fcc_img0
                STA     [_fcc_fpr0]
                TAX
                LDA     _fcc_long_hi
                LDY     #2
                STA     [_fcc_fpr0],Y
                TXA
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                LDA     #13
                ASL
                ASL
                STA     _fcc_tmp_b
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     _fcc_img1
                STA     _fcc_long_hi
                LDA     _fcc_img0
                STA     [_fcc_fpr0]
                TAX
                LDA     _fcc_long_hi
                LDY     #2
                STA     [_fcc_fpr0],Y
                TXA
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                LDA     #12
                ASL
                ASL
                STA     _fcc_tmp_b
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     _fcc_img1
                STA     _fcc_long_hi
                LDA     _fcc_img0
                STA     [_fcc_fpr0]
                TAX
                LDA     _fcc_long_hi
                LDY     #2
                STA     [_fcc_fpr0],Y
                TXA
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                LDA     #11
                ASL
                ASL
                STA     _fcc_tmp_b
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     _fcc_img1
                STA     _fcc_long_hi
                LDA     _fcc_img0
                STA     [_fcc_fpr0]
                TAX
                LDA     _fcc_long_hi
                LDY     #2
                STA     [_fcc_fpr0],Y
                TXA
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                LDA     #10
                ASL
                ASL
                STA     _fcc_tmp_b
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     _fcc_img1
                STA     _fcc_long_hi
                LDA     _fcc_img0
                STA     [_fcc_fpr0]
                TAX
                LDA     _fcc_long_hi
                LDY     #2
                STA     [_fcc_fpr0],Y
                TXA
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                LDA     #9
                ASL
                ASL
                STA     _fcc_tmp_b
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     _fcc_img1
                STA     _fcc_long_hi
                LDA     _fcc_img0
                STA     [_fcc_fpr0]
                TAX
                LDA     _fcc_long_hi
                LDY     #2
                STA     [_fcc_fpr0],Y
                TXA
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                LDA     #8
                ASL
                ASL
                STA     _fcc_tmp_b
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     _fcc_img1
                STA     _fcc_long_hi
                LDA     _fcc_img0
                STA     [_fcc_fpr0]
                TAX
                LDA     _fcc_long_hi
                LDY     #2
                STA     [_fcc_fpr0],Y
                TXA
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                LDA     #7
                ASL
                ASL
                STA     _fcc_tmp_b
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     _fcc_img1
                STA     _fcc_long_hi
                LDA     _fcc_img0
                STA     [_fcc_fpr0]
                TAX
                LDA     _fcc_long_hi
                LDY     #2
                STA     [_fcc_fpr0],Y
                TXA
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                LDA     #6
                ASL
                ASL
                STA     _fcc_tmp_b
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     _fcc_img1
                STA     _fcc_long_hi
                LDA     _fcc_img0
                STA     [_fcc_fpr0]
                TAX
                LDA     _fcc_long_hi
                LDY     #2
                STA     [_fcc_fpr0],Y
                TXA
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                LDA     #5
                ASL
                ASL
                STA     _fcc_tmp_b
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     _fcc_img1
                STA     _fcc_long_hi
                LDA     _fcc_img0
                STA     [_fcc_fpr0]
                TAX
                LDA     _fcc_long_hi
                LDY     #2
                STA     [_fcc_fpr0],Y
                TXA
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                LDA     #4
                ASL
                ASL
                STA     _fcc_tmp_b
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     _fcc_img1
                STA     _fcc_long_hi
                LDA     _fcc_img0
                STA     [_fcc_fpr0]
                TAX
                LDA     _fcc_long_hi
                LDY     #2
                STA     [_fcc_fpr0],Y
                TXA
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                LDA     #3
                ASL
                ASL
                STA     _fcc_tmp_b
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     _fcc_img1
                STA     _fcc_long_hi
                LDA     _fcc_img0
                STA     [_fcc_fpr0]
                TAX
                LDA     _fcc_long_hi
                LDY     #2
                STA     [_fcc_fpr0],Y
                TXA
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                LDA     #2
                ASL
                ASL
                STA     _fcc_tmp_b
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     _fcc_img1
                STA     _fcc_long_hi
                LDA     _fcc_img0
                STA     [_fcc_fpr0]
                TAX
                LDA     _fcc_long_hi
                LDY     #2
                STA     [_fcc_fpr0],Y
                TXA
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                LDA     #1
                ASL
                ASL
                STA     _fcc_tmp_b
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     _fcc_img1
                STA     _fcc_long_hi
                LDA     _fcc_img0
                STA     [_fcc_fpr0]
                TAX
                LDA     _fcc_long_hi
                LDY     #2
                STA     [_fcc_fpr0],Y
                TXA
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_fpr0+2
                LDA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                LDA     #16
                ASL
                ASL
                STA     _fcc_tmp_b
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     3,S   ; fccstk d=0 b=3
                LDA     _fcc_fpr0
                STA     1,S   ; fccstk d=0 b=1
_clhash_L1
                LDA     _fcc_img3
                STA     _fcc_long_hi
                LDA     _fcc_img2
                LDX     #16
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_sub
                STA     _fcc_img2
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img3
                TYA
                LDX     #0
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                LDA     _fcc_long_hi
                SBC     _fcc_long_b_hi
                BVC     _clhash_L3
                EOR     #$8000
_clhash_L3
                BMI     _clhash_L2
                BRL     _clhash_L0
_clhash_L2
                LDA     _fcc_img3
                STA     _fcc_long_hi
                LDA     _fcc_img2
                LDX     #16
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                JSR     _fcc_long_add
                STA     _fcc_img2
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img3
                TYA
_clhash_L4
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img3
                STA     _fcc_long_hi
                LDA     _fcc_img2
                LDX     #0
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                STA     _fcc_long_gts_tmp_lo
                LDA     _fcc_long_b_lo
                CMP     _fcc_long_gts_tmp_lo
                LDA     _fcc_long_b_hi
                SBC     _fcc_long_hi
                BVC     _clhash_L7
                EOR     #$8000
_clhash_L7
                BPL     _clhash_L6
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_ptr+2
                LDA     1,S   ; fccstk d=0 b=1
                SEC
                SBC     #4
                STA     1,S   ; fccstk d=0 b=1
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_img1
                STA     _fcc_long_hi
                LDA     _fcc_img0
                STA     [_fcc_fpr0]
                TAX
                LDA     _fcc_long_hi
                LDY     #2
                STA     [_fcc_fpr0],Y
                TXA
_clhash_L5
                LDA     #$FFFF
                JSR     _fcc_long_from_int
                STA     _fcc_long_b_lo
                LDA     _fcc_long_hi
                STA     _fcc_long_b_hi
                LDA     _fcc_img3
                STA     _fcc_long_hi
                LDA     _fcc_img2
                JSR     _fcc_long_add
                STA     _fcc_img2
                TAY
                LDA     _fcc_long_hi
                STA     _fcc_img3
                TYA
                BRA     _clhash_L4
_clhash_L6
                LDA     #0
                TAY
                TSC
                CLC
                ADC     #cl_hash_idiom_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
cl_hash_idiom_FRAMESIZE   EQU     12
cl_hash_idiom_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                PEI     _fcc_img16
                TSC
                SEC
                SBC     #main_FRAMESIZE-2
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
                STA     _fcc_img16
_clhash_L8
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                TAX
                SEC
                SBC     #5006
                BVC     _clhash_L11
                EOR     #$8000
_clhash_L11
                BPL     _clhash_L10
                LDA     #arr
                PHA
                LDA     _fcc_img16
                ASL
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #$5555
                STA     _fcc_long_hi
                LDA     #$5555
                TAY
                LDA     1,S
                TAX
                TYA
                STA:    $0000,X
                LDA     _fcc_long_hi
                STA:    $0002,X
                PLA
_clhash_L9
                INC     _fcc_img16
                BRA     _clhash_L8
_clhash_L10
                LDA     #1
                ASL
                ASL
                CLC
                ADC     #arr
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                STA     htab
                LDA     _fcc_fpr0+2
                STA     htab+2
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$138B
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL cl_hash_idiom
                PLY
                PLY
                LDA     #0
                ASL
                ASL
                TAX
                LDA:    arr+2,X
                STA     _fcc_long_hi
                LDA:    arr,X
                LDX     #21845
                STX     _fcc_long_b_lo
                LDX     #21845
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _clhash_L13
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _clhash_L12
_clhash_L13
                LDA     #1
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-2
                TCS
                BRL     main_bandx
_clhash_L12
                LDA     #5004
                ASL
                ASL
                TAX
                LDA:    arr+2,X
                STA     _fcc_long_hi
                LDA:    arr,X
                LDX     #21845
                STX     _fcc_long_b_lo
                LDX     #21845
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _clhash_L15
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _clhash_L14
_clhash_L15
                LDA     #2
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-2
                TCS
                BRL     main_bandx
_clhash_L14
                LDA     #5005
                ASL
                ASL
                TAX
                LDA:    arr+2,X
                STA     _fcc_long_hi
                LDA:    arr,X
                LDX     #21845
                STX     _fcc_long_b_lo
                LDX     #21845
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _clhash_L17
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _clhash_L16
_clhash_L17
                LDA     #3
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-2
                TCS
                BRA     main_bandx
_clhash_L16
                LDA     #0
                STA     _fcc_img16
_clhash_L18
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                TAX
                SEC
                SBC     #5003
                BVC     _clhash_L21
                EOR     #$8000
_clhash_L21
                BPL     _clhash_L20
                LDA     #1
                CLC
                ADC     _fcc_img16
                ASL
                ASL
                TAX
                LDA:    arr+2,X
                STA     _fcc_long_hi
                LDA:    arr,X
                LDX     #65535
                STX     _fcc_long_b_lo
                LDX     #65535
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _clhash_L23
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _clhash_L22
_clhash_L23
                LDA     #4
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-2
                TCS
                BRA     main_bandx
_clhash_L22
_clhash_L19
                INC     _fcc_img16
                BRA     _clhash_L18
_clhash_L20
                LDA     #42
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-2
                TCS
main_bandx
                PLA
                STA     _fcc_img16
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     4
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 4
