                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from usetjmp.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT usj_deep
usj_deep            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #usj_deep_FRAMESIZE
                DO      usj_deep_STKGUARD
                BCC     usj_deep_stkovf
                CMP     _fcc_stkfloor
                BCS     usj_deep_stkok
usj_deep_stkovf       JMP     _fcc_stkoflow
                FIN
usj_deep_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
                LDA     #usj_env
                PHA
                DO      8+usj_deep_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+usj_deep_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+usj_deep_FRAMESIZE,S   ; fccstk d=2 b=6 fs
                FIN
                PLX
                FGX2_FARCALL _longjmp
                TAY
                TSC
                CLC
                ADC     #usj_deep_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
usj_deep_FRAMESIZE   EQU     0
usj_deep_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #main_FRAMESIZE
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
                LDA     #0
                STA     usj_n
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
                LDA     #usj_env
                TAX
                FGX2_FARCALL _setjmp
                LDA     usj_n
                STA     _fcc_tmp_b
                INC
                STA     usj_n
                LDA     _fcc_tmp_b
                SEC
                SBC     #2
                BVC     _usetjmp_L1
                EOR     #$8000
_usetjmp_L1
                BPL     _usetjmp_L0
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
                LDA     #usj_env
                PHA
                LDA     #9
                PLX
                FGX2_FARCALL _longjmp
_usetjmp_L0
                LDA     usj_n
                TAX
                CMP     #3
                BEQ     _usetjmp_L2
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
_usetjmp_L2
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
                LDA     #usj_env
                TAX
                FGX2_FARCALL _setjmp
                STA     3,S   ; fccstk d=0 b=3
                CMP     #0
                BNE     _usetjmp_L3
                LDA     #5
                PHA
                FGX2_FARCALL usj_deep
                PLY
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
_usetjmp_L3
                LDA     3,S   ; fccstk d=0 b=3
                TAX
                CMP     #5
                BEQ     _usetjmp_L4
                LDA     #3
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_usetjmp_L4
                LDA     #0
                STA     usj_n
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
                LDA     #usj_env
                TAX
                FGX2_FARCALL _setjmp
                CMP     #0
                BNE     _usetjmp_L5
                LDA     #1
                STA     usj_n
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
                LDA     #usj_env
                PHA
                LDA     #0
                PLX
                FGX2_FARCALL _longjmp
                LDA     #4
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_usetjmp_L5
                LDA     usj_n
                TAX
                CMP     #1
                BEQ     _usetjmp_L6
                LDA     #5
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_usetjmp_L6
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #14
                STA     1,S   ; fccstk d=0 b=1
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$0000
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL sigsetmask
                PLY
                PLY
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
                LDA     #usj_env
                TAX
                FGX2_FARCALL _setjmp
                CMP     #0
                BNE     _usetjmp_L7
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$0001
                ASL
                ROL     _fcc_long_hi
                ASL
                ROL     _fcc_long_hi
                ASL
                ROL     _fcc_long_hi
                ASL
                ROL     _fcc_long_hi
                ASL
                ROL     _fcc_long_hi
                ASL
                ROL     _fcc_long_hi
                ASL
                ROL     _fcc_long_hi
                ASL
                ROL     _fcc_long_hi
                ASL
                ROL     _fcc_long_hi
                ASL
                ROL     _fcc_long_hi
                ASL
                ROL     _fcc_long_hi
                ASL
                ROL     _fcc_long_hi
                ASL
                ROL     _fcc_long_hi
                ASL
                ROL     _fcc_long_hi
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL sigblock
                PLY
                PLY
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
                LDA     #usj_env
                PHA
                LDA     #1
                PLX
                FGX2_FARCALL _longjmp
_usetjmp_L7
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$0000
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL sigblock
                PLY
                PLY
                AND     #16384
                STZ     _fcc_long_hi
                ORA     _fcc_long_hi
                BEQ     _usetjmp_L8
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #14
                STA     1,S   ; fccstk d=0 b=1
_usetjmp_L8
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$0000
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL sigsetmask
                PLY
                PLY
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
                LDA     #usj_env
                TAX
                FGX2_FARCALL setjmp
                CMP     #0
                BNE     _usetjmp_L9
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$0001
                ASL
                ROL     _fcc_long_hi
                ASL
                ROL     _fcc_long_hi
                ASL
                ROL     _fcc_long_hi
                ASL
                ROL     _fcc_long_hi
                ASL
                ROL     _fcc_long_hi
                ASL
                ROL     _fcc_long_hi
                ASL
                ROL     _fcc_long_hi
                ASL
                ROL     _fcc_long_hi
                ASL
                ROL     _fcc_long_hi
                ASL
                ROL     _fcc_long_hi
                ASL
                ROL     _fcc_long_hi
                ASL
                ROL     _fcc_long_hi
                ASL
                ROL     _fcc_long_hi
                ASL
                ROL     _fcc_long_hi
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL sigblock
                PLY
                PLY
                SEP     #$20
                MX      %10
                PHB
                PLA
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
                LDA     #usj_env
                PHA
                LDA     #1
                PLX
                FGX2_FARCALL longjmp
_usetjmp_L9
                LDA     #$0000
                STA     _fcc_long_hi
                LDA     #$0000
                TAY
                LDA     _fcc_long_hi
                PHA
                TYA
                PHA
                FGX2_FARCALL sigblock
                PLY
                PLY
                AND     #16384
                STZ     _fcc_long_hi
                LDX     #0
                STX     _fcc_long_b_lo
                LDX     #0
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _usetjmp_L10
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _usetjmp_L10
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #14
                STA     1,S   ; fccstk d=0 b=1
_usetjmp_L10
                LDA     1,S   ; fccstk d=0 b=1
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     4
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 20
