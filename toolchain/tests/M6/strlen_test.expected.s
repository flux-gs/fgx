                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from strlen_test.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT clearbuf
clearbuf            ENT
                PHA
clearbuf_stkok
                LDA     8+clearbuf_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_img1
                LDA     #0
                STA     _fcc_img0
_strlen_test_L0
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img0
                SEC
                SBC     _fcc_img1
                BVC     _strlen_test_L2
                EOR     #$8000
_strlen_test_L2
                BPL     _strlen_test_L1
                LDA     6+clearbuf_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_ptr+2
                LDA     4+clearbuf_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                PHA
                LDA     _fcc_img0
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                TAY
                LDA     _fcc_ptr+2
                PHA
                TYA
                PHA
                LDA     #0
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
                LDA     _fcc_img0
                TAX
                CLC
                ADC     #1
                STA     _fcc_img0
                BRA     _strlen_test_L0
_strlen_test_L1
                PLX
                RTL
clearbuf_FRAMESIZE   EQU     2
clearbuf_STKGUARD    EQU     0
                FGX2_EXPORT strlen_
strlen_            ENT
                PHA
strlen__stkok
                LDA     4+strlen__FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_img1
                LDA     6+strlen__FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_img2
                LDA     #0
                STA     _fcc_img0
_strlen_test_L3
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     [_fcc_img1]
                AND     #$00FF
                BEQ     _strlen_test_L4
                LDA     _fcc_img2
                STA     _fcc_ptr+2
                INC     _fcc_img1
                LDA     _fcc_img0
                TAX
                CLC
                ADC     #1
                STA     _fcc_img0
                BRA     _strlen_test_L3
_strlen_test_L4
                LDA     _fcc_img0
                PLX
                RTL
strlen__FRAMESIZE   EQU     2
strlen__STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #main_FRAMESIZE
main_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #8
                PHA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL clearbuf
                PLY
                PLY
                PLY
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
                LDA     #14
                TAY
                LDA     1,S
                STA     _fcc_ptr
                STZ     _fcc_ptr+2
                TYA
                SEP     #$20
                MX      %10
                STA     [_fcc_ptr]
                REP     #$20
                MX      %00
                PLA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PHA
                LDA     #1
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #14
                TAY
                LDA     1,S
                STA     _fcc_ptr
                STZ     _fcc_ptr+2
                TYA
                SEP     #$20
                MX      %10
                STA     [_fcc_ptr]
                REP     #$20
                MX      %00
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
                LDA     #14
                TAY
                LDA     1,S
                STA     _fcc_ptr
                STZ     _fcc_ptr+2
                TYA
                SEP     #$20
                MX      %10
                STA     [_fcc_ptr]
                REP     #$20
                MX      %00
                PLA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL strlen_
                PLY
                PLY
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                ASL
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     8
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 6
