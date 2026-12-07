                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from protofnptr.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT _protofnptr_twice
_protofnptr_twice            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #_protofnptr_twice_FRAMESIZE
                DO      _protofnptr_twice_STKGUARD
                BCC     _protofnptr_twice_stkovf
                CMP     _fcc_stkfloor
                BCS     _protofnptr_twice_stkok
_protofnptr_twice_stkovf       JMP     _fcc_stkoflow
                FIN
_protofnptr_twice_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+_protofnptr_twice_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+_protofnptr_twice_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+_protofnptr_twice_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                TAX
                DO      6+_protofnptr_twice_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+_protofnptr_twice_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+_protofnptr_twice_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_tmp_b
                TXA
                CLC
                ADC     _fcc_tmp_b
                TAY
                TSC
                CLC
                ADC     #_protofnptr_twice_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_protofnptr_twice_FRAMESIZE   EQU     0
_protofnptr_twice_STKGUARD    EQU     0
                FGX2_EXPORT _protofnptr_neg
_protofnptr_neg            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #_protofnptr_neg_FRAMESIZE
                DO      _protofnptr_neg_STKGUARD
                BCC     _protofnptr_neg_stkovf
                CMP     _fcc_stkfloor
                BCS     _protofnptr_neg_stkok
_protofnptr_neg_stkovf       JMP     _fcc_stkoflow
                FIN
_protofnptr_neg_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      6+_protofnptr_neg_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+_protofnptr_neg_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+_protofnptr_neg_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                EOR     #$FFFF
                INC
                TAY
                TSC
                CLC
                ADC     #_protofnptr_neg_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_protofnptr_neg_FRAMESIZE   EQU     0
_protofnptr_neg_STKGUARD    EQU     0
                FGX2_EXPORT setsig
setsig            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #setsig_FRAMESIZE
                DO      setsig_STKGUARD
                BCC     setsig_stkovf
                CMP     _fcc_stkfloor
                BCS     setsig_stkok
setsig_stkovf       JMP     _fcc_stkoflow
                FIN
setsig_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      8+setsig_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+setsig_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+setsig_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_fpr0+2
                DO      6+setsig_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+setsig_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+setsig_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_fpr0
                DO      12+setsig_FRAMESIZE/256
                TSC
                CLC
                ADC     #12+setsig_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     12+setsig_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                FIN
                STA     _fcc_fpr1+2
                DO      10+setsig_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+setsig_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+setsig_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                STA     _fcc_fpr1
                LDY     #2
                STA     [_fcc_fpr0],Y
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr1+2
                LDY     #4
                STA     [_fcc_fpr0],Y
                REP     #$20
                MX      %00
                LDA     _fcc_fpr1+2
                DO      12+setsig_FRAMESIZE/256
                TSC
                CLC
                ADC     #12+setsig_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     12+setsig_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                FIN
                STA     _fcc_fpr0+2
                DO      10+setsig_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+setsig_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+setsig_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                DO      12+setsig_FRAMESIZE/256
                TSC
                CLC
                ADC     #12+setsig_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     12+setsig_FRAMESIZE,S   ; fccstk d=4 b=8 fs
                FIN
                STA     _fcc_fpr0+2
                DO      10+setsig_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+setsig_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+setsig_FRAMESIZE,S   ; fccstk d=4 b=6 fs
                FIN
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                PHA
                LDA     3,S
                STA     _fcc_fpr0
                LDA     5,S
                STA     _fcc_fpr0+2
                PHK
                PEA     _protofnptr_L0-1
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                PHA
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                DEC
                PHA
                RTL
_protofnptr_L0
                TAY
                TSC
                CLC
                ADC     #6
                TCS
                TYA
                PHA
                DO      16+setsig_FRAMESIZE/256
                TSC
                CLC
                ADC     #16+setsig_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     16+setsig_FRAMESIZE,S   ; fccstk d=2 b=14 fs
                FIN
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                TAY
                TSC
                CLC
                ADC     #setsig_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
setsig_FRAMESIZE   EQU     0
setsig_STKGUARD    EQU     1
                FGX2_EXPORT first
first            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #first_FRAMESIZE
                DO      first_STKGUARD
                BCC     first_stkovf
                CMP     _fcc_stkfloor
                BCS     first_stkok
first_stkovf       JMP     _fcc_stkoflow
                FIN
first_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      8+first_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+first_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+first_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_fpr0+2
                DO      6+first_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+first_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+first_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                DO      14+first_FRAMESIZE/256
                TSC
                CLC
                ADC     #14+first_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     14+first_FRAMESIZE,S   ; fccstk d=4 b=10 fs
                FIN
                PHA
                LDA     3,S
                STA     _fcc_fpr0
                LDA     5,S
                STA     _fcc_fpr0+2
                PHK
                PEA     _protofnptr_L1-1
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                PHA
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                DEC
                PHA
                RTL
_protofnptr_L1
                TAY
                TSC
                CLC
                ADC     #6
                TCS
                TYA
                TAY
                TSC
                CLC
                ADC     #first_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
first_FRAMESIZE   EQU     0
first_STKGUARD    EQU     1
                FGX2_EXPORT last
last            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #last_FRAMESIZE
                DO      last_STKGUARD
                BCC     last_stkovf
                CMP     _fcc_stkfloor
                BCS     last_stkok
last_stkovf       JMP     _fcc_stkoflow
                FIN
last_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      10+last_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+last_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+last_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                STA     _fcc_fpr0+2
                DO      8+last_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+last_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+last_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                DO      10+last_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+last_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+last_FRAMESIZE,S   ; fccstk d=4 b=6 fs
                FIN
                PHA
                LDA     3,S
                STA     _fcc_fpr0
                LDA     5,S
                STA     _fcc_fpr0+2
                PHK
                PEA     _protofnptr_L2-1
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                PHA
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                DEC
                PHA
                RTL
_protofnptr_L2
                TAY
                TSC
                CLC
                ADC     #6
                TCS
                TYA
                TAX
                INC
                TAY
                TSC
                CLC
                ADC     #last_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
last_FRAMESIZE   EQU     0
last_STKGUARD    EQU     1
                FGX2_EXPORT only
only            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #only_FRAMESIZE
                DO      only_STKGUARD
                BCC     only_stkovf
                CMP     _fcc_stkfloor
                BCS     only_stkok
only_stkovf       JMP     _fcc_stkoflow
                FIN
only_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                DO      8+only_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+only_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+only_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_fpr0+2
                DO      6+only_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+only_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+only_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     #21
                PHA
                LDA     3,S
                STA     _fcc_fpr0
                LDA     5,S
                STA     _fcc_fpr0+2
                PHK
                PEA     _protofnptr_L3-1
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                PHA
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                DEC
                PHA
                RTL
_protofnptr_L3
                TAY
                TSC
                CLC
                ADC     #6
                TCS
                TYA
                TAY
                TSC
                CLC
                ADC     #only_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
only_FRAMESIZE   EQU     0
only_STKGUARD    EQU     1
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
                LDA     #5
                STA     3,S   ; fccstk d=0 b=3
                LDA     #3
                PHA
                SEP     #$20
                MX      %10
                LDA     _protofnptr_FA5+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _protofnptr_FA5
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                INC
                INC
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL setsig
                TAY
                TSC
                CLC
                ADC     #10
                TCS
                TYA
                TAX
                CMP     #13
                BNE     _protofnptr_L4
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #6
                STA     1,S   ; fccstk d=0 b=1
_protofnptr_L4
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_ptr+2
                LDA     5,S   ; fccstk d=0 b=5
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                CMP     _protofnptr_FA7
                BNE     _protofnptr_L6
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _protofnptr_FA7+2
                REP     #$20
                MX      %00
                BNE     _protofnptr_L6
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #6
                STA     1,S   ; fccstk d=0 b=1
_protofnptr_L6
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_ptr+2
                LDA     5,S   ; fccstk d=0 b=5
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     #4
                PHA
                LDA     3,S
                STA     _fcc_fpr0
                LDA     5,S
                STA     _fcc_fpr0+2
                PHK
                PEA     _protofnptr_L9-1
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                PHA
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                DEC
                PHA
                RTL
_protofnptr_L9
                TAY
                TSC
                CLC
                ADC     #6
                TCS
                TYA
                TAX
                CMP     #8
                BNE     _protofnptr_L8
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #6
                STA     1,S   ; fccstk d=0 b=1
_protofnptr_L8
                LDA     #9
                PHA
                SEP     #$20
                MX      %10
                LDA     _protofnptr_FA11+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _protofnptr_FA11
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL first
                PLY
                PLY
                PLY
                CMP     #$FFF7
                BNE     _protofnptr_L10
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #6
                STA     1,S   ; fccstk d=0 b=1
_protofnptr_L10
                SEP     #$20
                MX      %10
                LDA     _protofnptr_FA13+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _protofnptr_FA13
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     #7
                PHA
                FGX2_FARCALL last
                PLY
                PLY
                PLY
                TAX
                CMP     #15
                BNE     _protofnptr_L12
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #6
                STA     1,S   ; fccstk d=0 b=1
_protofnptr_L12
                SEP     #$20
                MX      %10
                LDA     _protofnptr_FA15+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _protofnptr_FA15
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL only
                PLY
                PLY
                TAX
                CMP     #42
                BNE     _protofnptr_L14
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #6
                STA     1,S   ; fccstk d=0 b=1
_protofnptr_L14
                LDA     #0
                PHA
                SEP     #$20
                MX      %10
                LDA     _protofnptr_FA17+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _protofnptr_FA17
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     #0
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fb
                INC
                INC
                STA     _fcc_fpr0
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL setsig
                TAY
                TSC
                CLC
                ADC     #10
                TCS
                TYA
                CMP     #$FFFB
                BNE     _protofnptr_L16
                LDA     7,S   ; fccstk d=0 b=7
                STA     _fcc_ptr+2
                LDA     5,S   ; fccstk d=0 b=5
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                CMP     _protofnptr_FA18
                BNE     _protofnptr_L16
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _protofnptr_FA18+2
                REP     #$20
                MX      %00
                BNE     _protofnptr_L16
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #6
                STA     1,S   ; fccstk d=0 b=1
_protofnptr_L16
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
main_FRAMESIZE   EQU     8
main_STKGUARD    EQU     1
                FGX2_RELOC_COUNT 13
