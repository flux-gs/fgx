                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from lprobe.c
;---------------------------------------

                MX      %00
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
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #hstore
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0
                STA     htab
                LDA     _fcc_fpr0+2
                STA     htab+2
                PHA
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     #cstore
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0
                STA     codetab
                LDA     _fcc_fpr0+2
                STA     codetab+2
                LDA     #0
                STA     _fcc_img16
_lprobe_L0
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                TAX
                SEC
                SBC     #5010
                BVC     _lprobe_L3
                EOR     #$8000
_lprobe_L3
                BPL     _lprobe_L2
                SEP     #$20
                MX      %10
                LDA     htab+2
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
                LDA     htab
                PHA
                LDA     _fcc_img16
                ASL
                ASL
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
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$0001
                JSR     _fcc_long_neg
                STA     _fcc_tmp_b
                LDA     1,S
                STA     _fcc_ptr
                LDA     3,S
                STA     _fcc_ptr+2
                LDA     _fcc_tmp_b
                STA     [_fcc_ptr]
                LDA     _fcc_long_hi
                LDY     #2
                STA     [_fcc_ptr],Y
                PLA
                PLA
                SEP     #$20
                MX      %10
                LDA     codetab+2
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
                LDA     codetab
                PHA
                LDA     _fcc_img16
                ASL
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
                STA     [_fcc_ptr]
                PLA
                PLA
                TYA
_lprobe_L1
                INC     _fcc_img16
                BRL     _lprobe_L0
_lprobe_L2
                LDA     #5003
                STA     5,S   ; fccstk d=0 b=5
                TAY
                JSR     _fcc_long_from_int
                LDA     _fcc_long_hi
                STA     7,S   ; fccstk d=0 b=7
                TYA
                LDA     #$0006
                STA     _fcc_long_hi
                LDA     #$E065
                STA     11,S   ; fccstk d=0 b=11
                TAY
                LDA     _fcc_long_hi
                STA     13,S   ; fccstk d=0 b=13
                TYA
                SEP     #$20
                MX      %10
                LDA     htab+2
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
                LDA     htab
                PHA
                LDA     #200
                ASL
                ASL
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
                LDA     17,S   ; fccstk d=4 b=13
                STA     _fcc_long_hi
                LDA     15,S   ; fccstk d=4 b=11
                STA     _fcc_tmp_b
                LDA     1,S
                STA     _fcc_ptr
                LDA     3,S
                STA     _fcc_ptr+2
                LDA     _fcc_tmp_b
                STA     [_fcc_ptr]
                LDA     _fcc_long_hi
                LDY     #2
                STA     [_fcc_ptr],Y
                PLA
                PLA
                SEP     #$20
                MX      %10
                LDA     codetab+2
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
                LDA     codetab
                PHA
                LDA     #200
                ASL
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
                LDA     #77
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
                LDA     #100
                STA     1,S   ; fccstk d=0 b=1
                TAY
                JSR     _fcc_long_from_int
                LDA     _fcc_long_hi
                STA     3,S   ; fccstk d=0 b=3
                TYA
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_long_hi
                LDA     5,S   ; fccstk d=0 b=5
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     7,S   ; fccstk d=4 b=3
                STA     _fcc_long_hi
                LDA     5,S   ; fccstk d=4 b=1
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_sub
                STA     9,S   ; fccstk d=0 b=9
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_long_hi
                LDA     1,S   ; fccstk d=0 b=1
                LDX     #0
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _lprobe_L4
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _lprobe_L4
                LDA     #1
                STA     9,S   ; fccstk d=0 b=9
_lprobe_L4
main_uL_probe
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_long_hi
                LDA     1,S   ; fccstk d=0 b=1
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     13,S   ; fccstk d=4 b=9
                JSR     _fcc_long_from_int
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_sub
                STA     1,S   ; fccstk d=0 b=1
                TAY
                LDA     _fcc_long_hi
                STA     3,S   ; fccstk d=0 b=3
                TYA
                LDX     #0
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                LDA     _fcc_long_hi
                SBC     _fcc_long_b_hi
                BVC     _lprobe_L6
                EOR     #$8000
_lprobe_L6
                BPL     _lprobe_L5
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_long_hi
                LDA     1,S   ; fccstk d=0 b=1
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     11,S   ; fccstk d=4 b=7
                STA     _fcc_long_hi
                LDA     9,S   ; fccstk d=4 b=5
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_add
                STA     1,S   ; fccstk d=0 b=1
                TAY
                LDA     _fcc_long_hi
                STA     3,S   ; fccstk d=0 b=3
                TYA
_lprobe_L5
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_long_hi
                LDA     1,S   ; fccstk d=0 b=1
                LDX     #200
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _lprobe_L8
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _lprobe_L7
_lprobe_L8
                LDA     #1
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-2
                TCS
                BRL     main_bandx
_lprobe_L7
                LDA     13,S   ; fccstk d=0 b=13
                STA     _fcc_long_hi
                LDA     11,S   ; fccstk d=0 b=11
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     7,S   ; fccstk d=4 b=3
                STA     _fcc_long_hi
                LDA     5,S   ; fccstk d=4 b=1
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL htabof_eq
                PLY
                PLY
                PLY
                PLY
                CMP     #0
                BNE     *+5
                BRL     _lprobe_L9
                LDA     3,S   ; fccstk d=0 b=3
                STA     _fcc_long_hi
                LDA     1,S   ; fccstk d=0 b=1
                ASL
                STA     _fcc_tmp_b
                SEP     #$20
                MX      %10
                LDA     codetab+2
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
                LDA     codetab
                CLC
                ADC     _fcc_tmp_b
                STA     _fcc_ptr
                LDA     [_fcc_ptr]
                TAX
                CMP     #77
                BEQ     _lprobe_L10
                LDA     #2
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-2
                TCS
                BRL     main_bandx
_lprobe_L10
                LDA     1,S   ; fccstk d=0 b=1
                ASL
                ASL
                STA     _fcc_tmp_b
                SEP     #$20
                MX      %10
                LDA     htab+2
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
                LDA     htab
                CLC
                ADC     _fcc_tmp_b
                STA     _fcc_ptr
                LDY     #2
                LDA     [_fcc_ptr],Y
                STA     _fcc_long_hi
                LDA     [_fcc_ptr]
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     17,S   ; fccstk d=4 b=13
                STA     _fcc_long_hi
                LDA     15,S   ; fccstk d=4 b=11
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                CMP     _fcc_long_b_lo
                BNE     _lprobe_L12
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _lprobe_L11
_lprobe_L12
                LDA     #3
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-2
                TCS
                BRL     main_bandx
_lprobe_L11
                LDA     1,S   ; fccstk d=0 b=1
                ASL
                ASL
                STA     _fcc_tmp_b
                SEP     #$20
                MX      %10
                LDA     htab+2
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
                LDA     htab
                CLC
                ADC     _fcc_tmp_b
                STA     _fcc_ptr
                LDY     #2
                LDA     [_fcc_ptr],Y
                STA     _fcc_long_hi
                LDA     [_fcc_ptr]
                LDX     #0
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                STA     _fcc_long_gts_tmp_lo
                LDA     _fcc_long_b_lo
                CMP     _fcc_long_gts_tmp_lo
                LDA     _fcc_long_b_hi
                SBC     _fcc_long_hi
                BVC     _lprobe_L14
                EOR     #$8000
_lprobe_L14
                BMI     _lprobe_L13
                LDA     #4
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-2
                TCS
                BRL     main_bandx
_lprobe_L13
                SEP     #$20
                MX      %10
                LDA     htab+2
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
                LDA     htab
                PHA
                LDA     3,S   ; fccstk d=2 b=1
                ASL
                ASL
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
                LDA     17,S   ; fccstk d=4 b=13
                STA     _fcc_long_hi
                LDA     15,S   ; fccstk d=4 b=11
                STA     _fcc_tmp_b
                LDA     1,S
                STA     _fcc_ptr
                LDA     3,S
                STA     _fcc_ptr+2
                LDA     _fcc_tmp_b
                STA     [_fcc_ptr]
                LDA     _fcc_long_hi
                LDY     #2
                STA     [_fcc_ptr],Y
                PLA
                PLA
                SEP     #$20
                MX      %10
                LDA     codetab+2
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
                LDA     codetab
                PHA
                LDA     5,S   ; fccstk d=2 b=3
                STA     _fcc_long_hi
                LDA     3,S   ; fccstk d=2 b=1
                ASL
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
                LDA     #88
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
                LDA     #200
                ASL
                TAX
                LDA:    cstore,X
                TAX
                CMP     #88
                BEQ     _lprobe_L15
                LDA     #5
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-2
                TCS
                BRA     main_bandx
_lprobe_L15
                LDA     #200
                ASL
                ASL
                TAX
                LDA:    hstore+2,X
                STA     _fcc_long_hi
                LDA:    hstore,X
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                LDA     17,S   ; fccstk d=4 b=13
                STA     _fcc_long_hi
                LDA     15,S   ; fccstk d=4 b=11
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                CMP     _fcc_long_b_lo
                BNE     _lprobe_L17
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BEQ     _lprobe_L16
_lprobe_L17
                LDA     #6
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-2
                TCS
                BRA     main_bandx
_lprobe_L16
                LDA     #42
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-2
                TCS
                BRA     main_bandx
_lprobe_L9
                LDA     #7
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
main_FRAMESIZE   EQU     18
main_STKGUARD    EQU     0
                FGX2_EXPORT htabof_eq
htabof_eq            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #htabof_eq_FRAMESIZE
                DO      htabof_eq_STKGUARD
                BCC     htabof_eq_stkovf
                CMP     _fcc_stkfloor
                BCS     htabof_eq_stkok
htabof_eq_stkovf       JMP     _fcc_stkoflow
                FIN
htabof_eq_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      8+htabof_eq_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+htabof_eq_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+htabof_eq_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                DO      6+htabof_eq_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+htabof_eq_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+htabof_eq_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                ASL
                ASL
                STA     _fcc_tmp_b
                SEP     #$20
                MX      %10
                LDA     htab+2
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
                LDA     htab
                CLC
                ADC     _fcc_tmp_b
                STA     _fcc_ptr
                LDY     #2
                LDA     [_fcc_ptr],Y
                STA     _fcc_long_hi
                LDA     [_fcc_ptr]
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                DO      16+htabof_eq_FRAMESIZE/256
                TSC
                CLC
                ADC     #16+htabof_eq_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     16+htabof_eq_FRAMESIZE,S   ; fccstk d=4 b=12 fs
                FIN
                STA     _fcc_long_hi
                DO      14+htabof_eq_FRAMESIZE/256
                TSC
                CLC
                ADC     #14+htabof_eq_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     14+htabof_eq_FRAMESIZE,S   ; fccstk d=4 b=10 fs
                FIN
                STA     _fcc_long_b_lo
                LDX     _fcc_long_hi
                STX     _fcc_long_b_hi
                PLA
                TAY
                PLA
                STA     _fcc_long_hi
                TYA
                JSR     _fcc_long_eq
                TAY
                TSC
                CLC
                ADC     #htabof_eq_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
htabof_eq_FRAMESIZE   EQU     0
htabof_eq_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 4
