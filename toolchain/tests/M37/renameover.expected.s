                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from renameover.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT _renameover_put
_renameover_put            ENT
                PHA
_renameover_put_stkok
                PEA     420
                LDA     8+_renameover_put_FRAMESIZE,S   ; fccstk d=2 b=6 fs
                STA     _fcc_fpr0+2
                LDA     6+_renameover_put_FRAMESIZE,S   ; fccstk d=2 b=4 fs
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL creat
                PLY
                PLY
                PLY
                STA     1,S   ; fccstk d=0 b=1
                CMP     #0
                BPL     _renameover_L0
                LDA     #$FFFF
                PLX
                RTL
_renameover_L0
                LDA     12+_renameover_put_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                PHA
                LDA     12+_renameover_put_FRAMESIZE,S   ; fccstk d=2 b=10 fs
                STA     _fcc_fpr0+2
                LDA     10+_renameover_put_FRAMESIZE,S   ; fccstk d=2 b=8 fs
                PEI     _fcc_fpr0+2
                PHA
                LDA     7,S   ; fccstk d=6 b=1
                PHA
                FGX2_FARCALL write
                PLY
                PLY
                PLY
                PLY
                PHA
                LDA     14+_renameover_put_FRAMESIZE,S   ; fccstk d=2 b=12 fs
                STA     _fcc_tmp_b
                PLA
                CMP     _fcc_tmp_b
                BEQ     _renameover_L1
                LDA     1,S   ; fccstk d=0 b=1
                PHA
                FGX2_FARCALL close
                PLY
                LDA     #$FFFF
                PLX
                RTL
_renameover_L1
                LDA     1,S   ; fccstk d=0 b=1
                PHA
                FGX2_FARCALL close
                PLY
                LDA     #0
                PLX
                RTL
_renameover_put_FRAMESIZE   EQU     2
_renameover_put_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #main_FRAMESIZE
main_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #0
                STA     13,S   ; fccstk d=0 b=13
                LDA     #3
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_renameover_S1
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_renameover_S0
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL _renameover_put
                TAY
                TSC
                CLC
                ADC     #10
                TCS
                TYA
                BPL     _renameover_L2
                LDA     #1
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_renameover_L2
                LDA     #6
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_renameover_S3
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_renameover_S2
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL _renameover_put
                TAY
                TSC
                CLC
                ADC     #10
                TCS
                TYA
                BPL     _renameover_L3
                LDA     #2
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_renameover_L3
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_renameover_S2
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_renameover_S0
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL rename
                PLY
                PLY
                PLY
                PLY
                CMP     #0
                BNE     _renameover_L4
                LDA     13,S   ; fccstk d=0 b=13
                CLC
                ADC     #12
                STA     13,S   ; fccstk d=0 b=13
_renameover_L4
                LDA     #0
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_renameover_S2
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL open
                PLY
                PLY
                PLY
                STA     9,S   ; fccstk d=0 b=9
                CMP     #0
                BPL     *+5
                BRL     _renameover_L5
                LDA     #6
                PHA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PEI     _fcc_fpr0+2
                PHA
                LDA     15,S   ; fccstk d=6 b=9
                PHA
                FGX2_FARCALL read
                PLY
                PLY
                PLY
                PLY
                STA     11,S   ; fccstk d=0 b=11
                LDA     9,S   ; fccstk d=0 b=9
                PHA
                FGX2_FARCALL close
                PLY
                LDA     11,S   ; fccstk d=0 b=11
                CMP     #3
                BNE     _renameover_L6
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PHA
                LDA     #0
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                CMP     #78
                BNE     _renameover_L6
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PHA
                LDA     #1
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                CMP     #69
                BNE     _renameover_L6
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PHA
                LDA     #2
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                CMP     #87
                BNE     _renameover_L6
                LDA     13,S   ; fccstk d=0 b=13
                CLC
                ADC     #12
                STA     13,S   ; fccstk d=0 b=13
_renameover_L6
_renameover_L5
                LDA     #0
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_renameover_S0
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL open
                PLY
                PLY
                PLY
                STA     9,S   ; fccstk d=0 b=9
                CMP     #0
                BPL     _renameover_L7
                LDA     13,S   ; fccstk d=0 b=13
                CLC
                ADC     #8
                STA     13,S   ; fccstk d=0 b=13
                BRA     _renameover_L8
_renameover_L7
                LDA     9,S   ; fccstk d=0 b=9
                PHA
                FGX2_FARCALL close
                PLY
_renameover_L8
                LDA     #1
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_renameover_S4
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_renameover_S0
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL _renameover_put
                TAY
                TSC
                CLC
                ADC     #10
                TCS
                TYA
                BNE     _renameover_L9
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_renameover_S5
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_renameover_S0
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL rename
                PLY
                PLY
                PLY
                PLY
                CMP     #0
                BNE     _renameover_L10
                LDA     13,S   ; fccstk d=0 b=13
                CLC
                ADC     #10
                STA     13,S   ; fccstk d=0 b=13
_renameover_L10
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_renameover_S5
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL unlink
                PLY
                PLY
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_renameover_S0
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL unlink
                PLY
                PLY
_renameover_L9
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_renameover_S2
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL unlink
                PLY
                PLY
                LDA     13,S   ; fccstk d=0 b=13
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     14
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 20
