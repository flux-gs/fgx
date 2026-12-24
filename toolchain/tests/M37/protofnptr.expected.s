                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from protofnptr.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT _protofnptr_twice
_protofnptr_twice            ENT
                PEI     _fcc_fb
                TSC
_protofnptr_twice_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     6+_protofnptr_twice_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                CLC
                ADC     6+_protofnptr_twice_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                TAY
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
_protofnptr_neg_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     6+_protofnptr_neg_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                EOR     #$FFFF
                INC
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
_protofnptr_neg_FRAMESIZE   EQU     0
_protofnptr_neg_STKGUARD    EQU     0
                FGX2_EXPORT setsig
setsig            ENT
                TSC
                SEC
                SBC     #setsig_FRAMESIZE
                BCC     setsig_stkovf
                CMP     _fcc_stkfloor
                BCS     setsig_stkok
setsig_stkovf       JMP     _fcc_stkoflow
setsig_stkok        TCS
                LDA     6+setsig_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_fpr0+2
                LDA     4+setsig_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                STA     _fcc_fpr0
                LDA     10+setsig_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                STA     _fcc_fpr1+2
                LDA     8+setsig_FRAMESIZE,S   ; fccstk d=0 b=8 fs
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
                LDA     10+setsig_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                STA     _fcc_fpr0+2
                LDA     8+setsig_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                PEI     _fcc_fpr0+2
                PHA
                LDA     10+setsig_FRAMESIZE,S   ; fccstk d=4 b=6 fs
                STA     _fcc_fpr0+2
                LDA     8+setsig_FRAMESIZE,S   ; fccstk d=4 b=4 fs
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
                LDA     14+setsig_FRAMESIZE,S   ; fccstk d=2 b=12 fs
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                TAY
                TYA
                RTL
setsig_FRAMESIZE   EQU     0
setsig_STKGUARD    EQU     1
                FGX2_EXPORT first
first            ENT
                TSC
                SEC
                SBC     #first_FRAMESIZE
                BCC     first_stkovf
                CMP     _fcc_stkfloor
                BCS     first_stkok
first_stkovf       JMP     _fcc_stkoflow
first_stkok        TCS
                LDA     6+first_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_fpr0+2
                LDA     4+first_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                PEI     _fcc_fpr0+2
                PHA
                LDA     12+first_FRAMESIZE,S   ; fccstk d=4 b=8 fs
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
                TYA
                RTL
first_FRAMESIZE   EQU     0
first_STKGUARD    EQU     1
                FGX2_EXPORT last
last            ENT
                TSC
                SEC
                SBC     #last_FRAMESIZE
                BCC     last_stkovf
                CMP     _fcc_stkfloor
                BCS     last_stkok
last_stkovf       JMP     _fcc_stkoflow
last_stkok        TCS
                LDA     8+last_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_fpr0+2
                LDA     6+last_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                PEI     _fcc_fpr0+2
                PHA
                LDA     8+last_FRAMESIZE,S   ; fccstk d=4 b=4 fs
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
                INC
                TAY
                TYA
                RTL
last_FRAMESIZE   EQU     0
last_STKGUARD    EQU     1
                FGX2_EXPORT only
only            ENT
                TSC
                SEC
                SBC     #only_FRAMESIZE
                BCC     only_stkovf
                CMP     _fcc_stkfloor
                BCS     only_stkok
only_stkovf       JMP     _fcc_stkoflow
only_stkok        TCS
                LDA     6+only_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                STA     _fcc_fpr0+2
                LDA     4+only_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                PEI     _fcc_fpr0+2
                PHA
                PEA     21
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
                BCC     main_stkovf
                CMP     _fcc_stkfloor
                BCS     main_stkok
main_stkovf       JMP     _fcc_stkoflow
main_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #0
                STA     1,S   ; fccstk d=0 b=1
                LDA     #5
                STA     3,S   ; fccstk d=0 b=3
                LDA     #3
                PHA
                LDA     _protofnptr_FA5+2
                STA     _fcc_fpr0+2
                LDA     _protofnptr_FA5
                PEI     _fcc_fpr0+2
                PHA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                INC
                INC
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL setsig
                TAY
                TSC
                CLC
                ADC     #10
                TCS
                TYA
                CMP     #13
                BNE     _protofnptr_L4
                LDA     1,S   ; fccstk d=0 b=1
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
                PEA     4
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
                CMP     #8
                BNE     _protofnptr_L8
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #6
                STA     1,S   ; fccstk d=0 b=1
_protofnptr_L8
                LDA     #9
                PHA
                LDA     _protofnptr_FA11+2
                STA     _fcc_fpr0+2
                LDA     _protofnptr_FA11
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL first
                PLY
                PLY
                PLY
                CMP     #$FFF7
                BNE     _protofnptr_L10
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #6
                STA     1,S   ; fccstk d=0 b=1
_protofnptr_L10
                LDA     _protofnptr_FA13+2
                STA     _fcc_fpr0+2
                LDA     _protofnptr_FA13
                PEI     _fcc_fpr0+2
                PHA
                LDA     #7
                PHA
                FGX2_FARCALL last
                PLY
                PLY
                PLY
                CMP     #15
                BNE     _protofnptr_L12
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #6
                STA     1,S   ; fccstk d=0 b=1
_protofnptr_L12
                LDA     _protofnptr_FA15+2
                STA     _fcc_fpr0+2
                LDA     _protofnptr_FA15
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL only
                PLY
                PLY
                CMP     #42
                BNE     _protofnptr_L14
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #6
                STA     1,S   ; fccstk d=0 b=1
_protofnptr_L14
                LDA     #0
                PHA
                LDA     _protofnptr_FA17+2
                STA     _fcc_fpr0+2
                LDA     _protofnptr_FA17
                PEI     _fcc_fpr0+2
                PHA
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                INC
                INC
                PEI     _fcc_fpr0+2
                PHA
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
