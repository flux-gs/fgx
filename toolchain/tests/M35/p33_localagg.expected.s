                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from p33_localagg.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT mk
mk            ENT
                PEI     _fcc_fb
                TSC
mk_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     8+mk_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_fpr0+2
                LDA     6+mk_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_fpr0
                LDA     10+mk_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                STA     [_fcc_fpr0]
                LDA     12+mk_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                LDY     #2
                STA     [_fcc_fpr0],Y
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
mk_FRAMESIZE   EQU     0
mk_STKGUARD    EQU     0
                FGX2_EXPORT psum
psum            ENT
                PEI     _fcc_fb
                TSC
psum_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     8+psum_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_fpr0+2
                LDA     6+psum_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                PHA
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
psum_FRAMESIZE   EQU     0
psum_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                PEI     _fcc_img16
                PEI     _fcc_img17
                TSC
                SEC
                SBC     #main_FRAMESIZE-4
main_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                PEA     4
                LDA     #3
                PHA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL mk
                PLY
                PLY
                PLY
                PLY
                LDA     1,S   ; fccstk d=0 b=1
                CMP     #3
                BNE     _p33_localagg_L1
                LDA     3,S   ; fccstk d=0 b=3
                CMP     #4
                BEQ     _p33_localagg_L0
_p33_localagg_L1
                LDA     #1
                TAY
                BRL     main_bandx
_p33_localagg_L0
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL psum
                PLY
                PLY
                TAX
                CMP     #7
                BEQ     _p33_localagg_L2
                LDA     #2
                TAY
                BRL     main_bandx
_p33_localagg_L2
                LDA     #0
                STA     _fcc_img16
_p33_localagg_L3
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                TAX
                SEC
                SBC     #3
                BVC     _p33_localagg_L6
                EOR     #$8000
_p33_localagg_L6
                BPL     _p33_localagg_L5
                LDA     #0
                STA     _fcc_img17
_p33_localagg_L7
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img17
                TAX
                SEC
                SBC     #2
                BVC     _p33_localagg_L10
                EOR     #$8000
_p33_localagg_L10
                BPL     _p33_localagg_L9
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #8
                PHA
                LDA     _fcc_img16
                ASL
                ASL
                PHA
                LDA     _fcc_img17
                ASL
                CLC
                ADC     1,S
                STA     1,S
                PLA
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     _fcc_img16
                STA     _fcc_tmp_b
                ASL
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_img17
                TAY
                LDA     1,S
                STA     _fcc_ptr
                STZ     _fcc_ptr+2
                TYA
                STA     [_fcc_ptr]
                PLA
_p33_localagg_L8
                INC     _fcc_img17
                BRA     _p33_localagg_L7
_p33_localagg_L9
_p33_localagg_L4
                INC     _fcc_img16
                BRA     _p33_localagg_L3
_p33_localagg_L5
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #8
                PHA
                LDA     #0
                PHA
                LDA     #0
                CLC
                ADC     1,S
                STA     1,S
                PLA
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                BEQ     _p33_localagg_L11
                LDA     #3
                TAY
                BRA     main_bandx
_p33_localagg_L11
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #8
                PHA
                LDA     #8
                PHA
                LDA     #2
                CLC
                ADC     1,S
                STA     1,S
                PLA
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                CMP     #21
                BEQ     _p33_localagg_L12
                LDA     #4
                TAY
                BRA     main_bandx
_p33_localagg_L12
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #8
                PHA
                LDA     #4
                PHA
                LDA     #0
                CLC
                ADC     1,S
                STA     1,S
                PLA
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                CMP     #10
                BEQ     _p33_localagg_L13
                LDA     #5
                TAY
                BRA     main_bandx
_p33_localagg_L13
                LDA     #42
                TAY
main_bandx
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                PLA
                STA     _fcc_img17
                PLA
                STA     _fcc_img16
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     24
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 6
