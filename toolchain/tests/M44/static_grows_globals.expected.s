                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from static_grows_globals.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT f
f            ENT
                PHA
f_stkok
                LDX     a
                LDA     c
                AND     #$00FF
                STA     _fcc_tmp_b
                TXA
                CLC
                ADC     _fcc_tmp_b
                CLC
                ADC     b
                CLC
                ADC     4+f_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_img0
                STA     b
                CLC
                ADC     a
                SEP     #$20
                MX      %10
                STA     c
                REP     #$20
                MX      %00
                LDX     f_sl_s0
                LDA     4+f_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_tmp_b
                TXA
                CLC
                ADC     _fcc_tmp_b
                STA     f_sl_s0
                LDA     f_sl_t0+2
                STA     _fcc_long_hi
                LDA     f_sl_t0
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     f_sl_s0
                JSR     _fcc_long_from_int
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     f_sl_t0
                TAY
                LDA     _fcc_long_hi
                STA     f_sl_t0+2
                TYA
                LDA     _fcc_img0
                PHA
                LDA     f_sl_t0+2
                STA     _fcc_long_hi
                LDA     f_sl_t0
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     b
                JSR     _fcc_long_from_int
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                JSR     _fcc_long_add
                STA     _fcc_img0
                LDA     f_sl_s1
                AND     #$00FF
                PHA
                LDA     c
                AND     #$00FF
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                SEP     #$20
                MX      %10
                STA     f_sl_s1
                REP     #$20
                MX      %00
                LDA     l+2
                STA     _fcc_long_hi
                LDA     l
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     f_sl_s1
                AND     #$00FF
                JSR     _fcc_long_from_int
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     l
                TAY
                LDA     _fcc_long_hi
                STA     l+2
                TYA
                LDA     _fcc_img0
                PHA
                LDA     f_sl_p+2
                STA     _fcc_fpr0+2
                LDA     f_sl_p
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                PHA
                LDA     l+2
                STA     _fcc_long_hi
                LDA     l
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                JSR     _fcc_long_from_int
                PEI     _fcc_long_hi
                PHA
                LDA     _fcc_long_b_lo
                LDX     _fcc_long_b_hi
                STX     _fcc_long_hi
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                SEC
                SBC     #4464
                TAX
                LDA     _fcc_long_hi
                SBC     #1
                STA     _fcc_long_hi
                TXA
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                JSR     _fcc_long_add
                STA     _fcc_img0
                PHA
                LDA     c
                AND     #$00FF
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                SEC
                SBC     b
                PLX
                RTL
f_FRAMESIZE   EQU     2
f_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
main_stkok
                PEA     1
                FGX2_FARCALL f
                PLY
                CMP     #64
                BNE     _static_grows_globals_L1
                LDA     b
                CMP     #16
                BNE     _static_grows_globals_L1
                LDA     c
                AND     #$00FF
                CMP     #19
                BNE     _static_grows_globals_L1
                LDA     l+2
                STA     _fcc_long_hi
                LDA     l
                LDX     #4486
                STX     _fcc_long_b_lo
                LDX     #1
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _static_grows_globals_L2
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _static_grows_globals_L0
_static_grows_globals_L2
_static_grows_globals_L1
                LDA     #1
                RTL
_static_grows_globals_L0
                PEA     2
                FGX2_FARCALL f
                PLY
                CMP     #181
                BNE     _static_grows_globals_L4
                LDA     l+2
                STA     _fcc_long_hi
                LDA     l
                LDX     #4551
                STX     _fcc_long_b_lo
                LDX     #1
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _static_grows_globals_L5
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _static_grows_globals_L3
_static_grows_globals_L5
_static_grows_globals_L4
                LDA     #2
                RTL
_static_grows_globals_L3
                LDA     #42
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 5
