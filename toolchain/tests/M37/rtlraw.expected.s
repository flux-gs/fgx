                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from rtlraw.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT vsum2
vsum2            ENT
                TSC
                SEC
                SBC     #vsum2_FRAMESIZE
vsum2_stkok        TCS
                LDA     #0
                STA     _fcc_img0
                STZ     _fcc_ptr+2
                TSC
                CLC
                ADC     #4+vsum2_FRAMESIZE
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #2
                TAX
                INC
                AND     #65534
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img2
                LDA     _fcc_fpr0
                STA     _fcc_img1
_rtlraw_L0
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     4+vsum2_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_tmp_b
                DEC
                STA     4+vsum2_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                LDA     _fcc_tmp_b
                BMI     _rtlraw_L1
                BEQ     _rtlraw_L1
_rtlraw_L2
                LDA     _fcc_img0
                PHA
                LDA     _fcc_img2
                STA     _fcc_fpr0+2
                LDA     _fcc_img1
                STA     _fcc_fpr0
                LDA     #2
                INC
                AND     #65534
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img2
                LDA     _fcc_fpr0
                STA     _fcc_img1
                LDA     #2
                TAX
                INC
                AND     #65534
                STA     _fcc_tmp_b
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_tmp_b
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     _fcc_img0
                BRA     _rtlraw_L0
_rtlraw_L1
                STZ     _fcc_fpr0
                STZ     _fcc_fpr0+2
                LDA     _fcc_fpr0+2
                STA     _fcc_img2
                LDA     _fcc_fpr0
                STA     _fcc_img1
                LDA     _fcc_img0
                TAY
                TSC
                CLC
                ADC     #vsum2_FRAMESIZE
                TCS
                TYA
                RTL
vsum2_FRAMESIZE   EQU     6
vsum2_STKGUARD    EQU     0
                FGX2_EXPORT probe
probe            ENT
                TSC
                SEC
                SBC     #probe_FRAMESIZE
probe_stkok        TCS
                LDA     #7
                STA     1,S   ; fccstk d=0 b=1
                TAY
                JSR     _fcc_long_from_int
                LDA     _fcc_long_hi
                STA     3,S   ; fccstk d=0 b=3
                TYA
                LDA     #0
                STA     5,S   ; fccstk d=0 b=5
                LDA     #4
                STA     7,S   ; fccstk d=0 b=7
                LDA     14+probe_FRAMESIZE,S   ; fccstk d=0 b=14 fs
                STA     _fcc_ptr+2
                LDA     12+probe_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                PHA
                LDA     #0
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                PHA
                LDA     9,S   ; fccstk d=2 b=7
                PHA
                LDA     12+probe_FRAMESIZE,S   ; fccstk d=4 b=8 fs
                PHA
                LDA     7,S   ; fccstk d=6 b=1
                PHA
                LDA     14+probe_FRAMESIZE,S   ; fccstk d=8 b=6 fs
                STA     _fcc_long_hi
                LDA     12+probe_FRAMESIZE,S   ; fccstk d=8 b=4 fs
                PHA
                LDA     #5
                PHA
                FGX2_FARCALL vsum2
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                TAY
                TSC
                CLC
                ADC     #probe_FRAMESIZE
                TCS
                TYA
                RTL
probe_FRAMESIZE   EQU     8
probe_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #main_FRAMESIZE
main_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #5
                STA     5,S   ; fccstk d=0 b=5
                LDA     #11
                STA     1,S   ; fccstk d=0 b=1
                LDA     #0
                STA     3,S   ; fccstk d=0 b=3
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #4
                PEI     _fcc_fpr0+2
                PHA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                TSC
                SEC
                SBC     #4
                TCS
                TSC
                INC
                STA     _fcc_fpr1
                STZ     _fcc_fpr1+2
                LDY     #2
_rtlraw_L3
                LDA     [_fcc_fpr0],Y
                STA     [_fcc_fpr1],Y
                DEY
                DEY
                BPL     _rtlraw_L3
                STZ     _fcc_long_hi
                LDA     #$000C
                PEI     _fcc_long_hi
                PHA
                FGX2_FARCALL probe
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                CLC
                ADC     #3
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
                FGX2_RELOC_COUNT 6
