                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from seekrw.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT _seekrw_filesize
_seekrw_filesize            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #_seekrw_filesize_FRAMESIZE
                DO      _seekrw_filesize_STKGUARD
                BCC     _seekrw_filesize_stkovf
                CMP     _fcc_stkfloor
                BCS     _seekrw_filesize_stkok
_seekrw_filesize_stkovf       JMP     _fcc_stkoflow
                FIN
_seekrw_filesize_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #0
                PHA
                LDA     #0
                PHA
                DO      12+_seekrw_filesize_FRAMESIZE/256
                TSC
                CLC
                ADC     #12+_seekrw_filesize_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     12+_seekrw_filesize_FRAMESIZE,S   ; fccstk d=4 b=8 fs
                FIN
                STA     _fcc_fpr0+2
                DO      10+_seekrw_filesize_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+_seekrw_filesize_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+_seekrw_filesize_FRAMESIZE,S   ; fccstk d=4 b=6 fs
                FIN
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL open
                PLY
                PLY
                PLY
                PLY
                STA     1,S   ; fccstk d=0 b=1
                CMP     #0
                BPL     _seekrw_L0
                LDA     #$FFFF
                TAY
                TSC
                CLC
                ADC     #_seekrw_filesize_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_seekrw_L0
                PEA     2
                STZ     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                LDA     7,S   ; fccstk d=6 b=1
                PHA
                FGX2_FARCALL lseek
                PLY
                PLY
                PLY
                PLY
                STA     3,S   ; fccstk d=0 b=3
                LDA     1,S   ; fccstk d=0 b=1
                PHA
                FGX2_FARCALL close
                PLY
                LDA     3,S   ; fccstk d=0 b=3
                TAY
                TSC
                CLC
                ADC     #_seekrw_filesize_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_seekrw_filesize_FRAMESIZE   EQU     4
_seekrw_filesize_STKGUARD    EQU     0
                FGX2_EXPORT _seekrw_mk35
_seekrw_mk35            ENT
                PEI     _fcc_fb
                PEI     _fcc_img16
                TSC
                SEC
                SBC     #_seekrw_mk35_FRAMESIZE-2
                DO      _seekrw_mk35_STKGUARD
                BCC     _seekrw_mk35_stkovf
                CMP     _fcc_stkfloor
                BCS     _seekrw_mk35_stkok
_seekrw_mk35_stkovf       JMP     _fcc_stkoflow
                FIN
_seekrw_mk35_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #0
                STA     _fcc_img16
_seekrw_L1
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                TAX
                SEC
                SBC     #35
                BVC     _seekrw_L4
                EOR     #$8000
_seekrw_L4
                BPL     _seekrw_L3
                LDA     #buf
                PHA
                LDA     _fcc_img16
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #97
                TAY
                LDA     1,S
                TAX
                TYA
                SEP     #$20
                MX      %10
                STA:    $0000,X
                REP     #$20
                MX      %00
                PLA
_seekrw_L2
                INC     _fcc_img16
                BRA     _seekrw_L1
_seekrw_L3
                PEA     420
                LDA     #1537
                PHA
                DO      12+_seekrw_mk35_FRAMESIZE/256
                TSC
                CLC
                ADC     #12+_seekrw_mk35_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     12+_seekrw_mk35_FRAMESIZE,S   ; fccstk d=4 b=8 fs
                FIN
                STA     _fcc_fpr0+2
                DO      10+_seekrw_mk35_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+_seekrw_mk35_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+_seekrw_mk35_FRAMESIZE,S   ; fccstk d=4 b=6 fs
                FIN
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL open
                PLY
                PLY
                PLY
                PLY
                STA     1,S   ; fccstk d=0 b=1
                CMP     #0
                BPL     _seekrw_L5
                LDA     #$FFFF
                TAY
                TSC
                CLC
                ADC     #_seekrw_mk35_FRAMESIZE-2
                TCS
                BRA     _seekrw_mk35_bandx
_seekrw_L5
                LDA     #35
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
                LDA     7,S   ; fccstk d=6 b=1
                PHA
                FGX2_FARCALL write
                PLY
                PLY
                PLY
                PLY
                LDA     1,S   ; fccstk d=0 b=1
                PHA
                FGX2_FARCALL close
                PLY
                LDA     #0
                TAY
                TSC
                CLC
                ADC     #_seekrw_mk35_FRAMESIZE-2
                TCS
_seekrw_mk35_bandx
                PLA
                STA     _fcc_img16
                PLA
                STA     _fcc_fb
                TYA
                RTL
_seekrw_mk35_FRAMESIZE   EQU     6
_seekrw_mk35_STKGUARD    EQU     0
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
                STA     1,S   ; fccstk d=0 b=1
                PEA     420
                LDA     #1537
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_seekrw_S0
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL open
                PLY
                PLY
                PLY
                PLY
                STA     3,S   ; fccstk d=0 b=3
                CMP     #0
                BPL     _seekrw_L6
                LDA     #0
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-2
                TCS
                BRL     main_bandx
_seekrw_L6
                LDA     #0
                PHA
                STZ     _fcc_long_hi
                LDA     #$0020
                PEI     _fcc_long_hi
                PHA
                LDA     9,S   ; fccstk d=6 b=3
                PHA
                FGX2_FARCALL lseek
                PLY
                PLY
                PLY
                PLY
                LDA     #3
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_seekrw_S1
                PEI     _fcc_fpr0+2
                PHA
                LDA     9,S   ; fccstk d=6 b=3
                PHA
                FGX2_FARCALL write
                PLY
                PLY
                PLY
                PLY
                LDA     3,S   ; fccstk d=0 b=3
                PHA
                FGX2_FARCALL close
                PLY
                LDA     #0
                PHA
                LDA     #0
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_seekrw_S0
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL open
                PLY
                PLY
                PLY
                PLY
                STA     3,S   ; fccstk d=0 b=3
                LDA     #64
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
                LDA     9,S   ; fccstk d=6 b=3
                PHA
                FGX2_FARCALL read
                PLY
                PLY
                PLY
                PLY
                STA     5,S   ; fccstk d=0 b=5
                LDA     3,S   ; fccstk d=0 b=3
                PHA
                FGX2_FARCALL close
                PLY
                LDA     #1
                STA     11,S   ; fccstk d=0 b=11
                STZ     _fcc_img16
                LDA     11,S   ; fccstk d=0 b=11
                STA     _fcc_img0
_seekrw_L7
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                SEC
                SBC     #32
                BVC     _seekrw_L10
                EOR     #$8000
_seekrw_L10
                BPL     _seekrw_L9
                LDX     _fcc_img16
                LDA:    buf,X
                AND     #$00FF
                CMP     #0
                BEQ     _seekrw_L11
                LDA     #0
                STA     _fcc_img0
_seekrw_L11
_seekrw_L8
                INC     _fcc_img16
                BRA     _seekrw_L7
_seekrw_L9
                LDA     _fcc_img0
                STA     11,S   ; fccstk d=0 b=11
                LDA     5,S   ; fccstk d=0 b=5
                TAX
                CMP     #35
                BNE     _seekrw_L12
                LDA     11,S   ; fccstk d=0 b=11
                BEQ     _seekrw_L12
                LDX     #32
                LDA:    buf,X
                AND     #$00FF
                TAX
                CMP     #88
                BNE     _seekrw_L12
                LDX     #34
                LDA:    buf,X
                AND     #$00FF
                TAX
                CMP     #90
                BNE     _seekrw_L12
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                INC
                STA     1,S   ; fccstk d=0 b=1
_seekrw_L12
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_seekrw_S0
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL _seekrw_mk35
                PLY
                PLY
                LDA     #0
                PHA
                LDA     #1
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_seekrw_S0
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL open
                PLY
                PLY
                PLY
                PLY
                STA     3,S   ; fccstk d=0 b=3
                LDA     #0
                PHA
                STZ     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                LDA     9,S   ; fccstk d=6 b=3
                PHA
                FGX2_FARCALL lseek
                PLY
                PLY
                PLY
                PLY
                LDA     #8
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_seekrw_S2
                PEI     _fcc_fpr0+2
                PHA
                LDA     9,S   ; fccstk d=6 b=3
                PHA
                FGX2_FARCALL write
                PLY
                PLY
                PLY
                PLY
                LDA     3,S   ; fccstk d=0 b=3
                PHA
                FGX2_FARCALL close
                PLY
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_seekrw_S0
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL _seekrw_filesize
                PLY
                PLY
                STA     5,S   ; fccstk d=0 b=5
                LDA     #0
                PHA
                LDA     #0
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_seekrw_S0
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL open
                PLY
                PLY
                PLY
                PLY
                STA     3,S   ; fccstk d=0 b=3
                LDA     #64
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
                LDA     9,S   ; fccstk d=6 b=3
                PHA
                FGX2_FARCALL read
                PLY
                PLY
                PLY
                PLY
                LDA     3,S   ; fccstk d=0 b=3
                PHA
                FGX2_FARCALL close
                PLY
                LDA     5,S   ; fccstk d=0 b=5
                TAX
                CMP     #35
                BNE     _seekrw_L13
                LDX     #0
                LDA:    buf,X
                AND     #$00FF
                TAX
                CMP     #48
                BNE     _seekrw_L13
                LDX     #7
                LDA:    buf,X
                AND     #$00FF
                TAX
                CMP     #55
                BNE     _seekrw_L13
                LDX     #8
                LDA:    buf,X
                AND     #$00FF
                TAX
                CMP     #97
                BNE     _seekrw_L13
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                INC
                INC
                STA     1,S   ; fccstk d=0 b=1
_seekrw_L13
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_seekrw_S0
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL _seekrw_mk35
                PLY
                PLY
                LDA     #0
                PHA
                LDA     #2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_seekrw_S0
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL open
                PLY
                PLY
                PLY
                PLY
                STA     3,S   ; fccstk d=0 b=3
                LDA     #8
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
                LDA     9,S   ; fccstk d=6 b=3
                PHA
                FGX2_FARCALL read
                PLY
                PLY
                PLY
                PLY
                STA     _fcc_img16
                LDA     #0
                PHA
                STZ     _fcc_long_hi
                LDA     #$0000
                PEI     _fcc_long_hi
                PHA
                LDA     9,S   ; fccstk d=6 b=3
                PHA
                FGX2_FARCALL lseek
                PLY
                PLY
                PLY
                PLY
                LDA     _fcc_img16
                TAX
                CMP     #8
                BNE     _seekrw_L14
                LDA     #8
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_seekrw_S3
                PEI     _fcc_fpr0+2
                PHA
                LDA     9,S   ; fccstk d=6 b=3
                PHA
                FGX2_FARCALL write
                PLY
                PLY
                PLY
                PLY
                TAX
                CMP     #8
                BNE     _seekrw_L14
                LDA     #1
                STA     _fcc_img16
                BRA     _seekrw_L15
_seekrw_L14
                LDA     #0
                STA     _fcc_img16
_seekrw_L15
                LDA     3,S   ; fccstk d=0 b=3
                PHA
                FGX2_FARCALL close
                PLY
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_seekrw_S0
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL _seekrw_filesize
                PLY
                PLY
                STA     5,S   ; fccstk d=0 b=5
                LDA     #0
                PHA
                LDA     #0
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_seekrw_S0
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL open
                PLY
                PLY
                PLY
                PLY
                STA     3,S   ; fccstk d=0 b=3
                LDA     #64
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
                LDA     9,S   ; fccstk d=6 b=3
                PHA
                FGX2_FARCALL read
                PLY
                PLY
                PLY
                PLY
                LDA     3,S   ; fccstk d=0 b=3
                PHA
                FGX2_FARCALL close
                PLY
                LDA     _fcc_img16
                CMP     #0
                BEQ     _seekrw_L16
                LDA     5,S   ; fccstk d=0 b=5
                TAX
                CMP     #35
                BNE     _seekrw_L16
                LDX     #0
                LDA:    buf,X
                AND     #$00FF
                TAX
                CMP     #56
                BNE     _seekrw_L16
                LDX     #7
                LDA:    buf,X
                AND     #$00FF
                TAX
                CMP     #102
                BNE     _seekrw_L16
                LDX     #8
                LDA:    buf,X
                AND     #$00FF
                TAX
                CMP     #97
                BNE     _seekrw_L16
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #4
                STA     1,S   ; fccstk d=0 b=1
_seekrw_L16
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_seekrw_S0
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL _seekrw_mk35
                PLY
                PLY
                LDA     #0
                PHA
                LDA     #2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_seekrw_S0
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL open
                PLY
                PLY
                PLY
                PLY
                STA     3,S   ; fccstk d=0 b=3
                LDA     #16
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
                LDA     9,S   ; fccstk d=6 b=3
                PHA
                FGX2_FARCALL read
                PLY
                PLY
                PLY
                PLY
                STA     _fcc_img16
                PEA     1
                STZ     _fcc_long_hi
                LDA     #$0008
                JSR     _fcc_long_neg
                PEI     _fcc_long_hi
                PHA
                LDA     9,S   ; fccstk d=6 b=3
                PHA
                FGX2_FARCALL lseek
                PLY
                PLY
                PLY
                PLY
                STA     9,S   ; fccstk d=0 b=9
                LDA     _fcc_img16
                TAX
                CMP     #16
                BNE     _seekrw_L17
                LDA     9,S   ; fccstk d=0 b=9
                TAX
                CMP     #8
                BNE     _seekrw_L17
                LDA     #8
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_seekrw_S4
                PEI     _fcc_fpr0+2
                PHA
                LDA     9,S   ; fccstk d=6 b=3
                PHA
                FGX2_FARCALL write
                PLY
                PLY
                PLY
                PLY
                TAX
                CMP     #8
                BNE     _seekrw_L17
                LDA     #1
                STA     _fcc_img16
                BRA     _seekrw_L18
_seekrw_L17
                LDA     #0
                STA     _fcc_img16
_seekrw_L18
                PEA     1
                STZ     _fcc_long_hi
                LDA     #$0010
                JSR     _fcc_long_neg
                PEI     _fcc_long_hi
                PHA
                LDA     9,S   ; fccstk d=6 b=3
                PHA
                FGX2_FARCALL lseek
                PLY
                PLY
                PLY
                PLY
                STA     9,S   ; fccstk d=0 b=9
                CMP     #0
                BNE     _seekrw_L20
                LDA     #8
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_seekrw_S2
                PEI     _fcc_fpr0+2
                PHA
                LDA     9,S   ; fccstk d=6 b=3
                PHA
                FGX2_FARCALL write
                PLY
                PLY
                PLY
                PLY
                TAX
                CMP     #8
                BEQ     _seekrw_L19
_seekrw_L20
                LDA     #0
                STA     _fcc_img16
_seekrw_L19
                LDA     3,S   ; fccstk d=0 b=3
                PHA
                FGX2_FARCALL close
                PLY
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_seekrw_S0
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL _seekrw_filesize
                PLY
                PLY
                STA     5,S   ; fccstk d=0 b=5
                LDA     #0
                PHA
                LDA     #0
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_seekrw_S0
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL open
                PLY
                PLY
                PLY
                PLY
                STA     3,S   ; fccstk d=0 b=3
                LDA     #64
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
                LDA     9,S   ; fccstk d=6 b=3
                PHA
                FGX2_FARCALL read
                PLY
                PLY
                PLY
                PLY
                LDA     3,S   ; fccstk d=0 b=3
                PHA
                FGX2_FARCALL close
                PLY
                LDA     _fcc_img16
                BEQ     _seekrw_L21
                LDA     5,S   ; fccstk d=0 b=5
                TAX
                CMP     #35
                BNE     _seekrw_L21
                LDX     #0
                LDA:    buf,X
                AND     #$00FF
                TAX
                CMP     #48
                BNE     _seekrw_L21
                LDX     #7
                LDA:    buf,X
                AND     #$00FF
                TAX
                CMP     #55
                BNE     _seekrw_L21
                LDX     #8
                LDA:    buf,X
                AND     #$00FF
                TAX
                CMP     #73
                BNE     _seekrw_L21
                LDX     #15
                LDA:    buf,X
                AND     #$00FF
                TAX
                CMP     #80
                BNE     _seekrw_L21
                LDX     #16
                LDA:    buf,X
                AND     #$00FF
                TAX
                CMP     #97
                BNE     _seekrw_L21
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #8
                STA     1,S   ; fccstk d=0 b=1
_seekrw_L21
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_seekrw_S0
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL unlink
                PLY
                PLY
                LDA     1,S   ; fccstk d=0 b=1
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
main_FRAMESIZE   EQU     14
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 49
