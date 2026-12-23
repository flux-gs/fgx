                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from sigsfwd.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT fwdb
fwdb            ENT
                DO      fwdb_STKGUARD
                BCC     fwdb_stkovf
                CMP     _fcc_stkfloor
                BCS     fwdb_stkok
fwdb_stkovf       JMP     _fcc_stkoflow
                FIN
fwdb_stkok
                DO      10+fwdb_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+fwdb_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+fwdb_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                PHA
                DO      10+fwdb_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+fwdb_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+fwdb_FRAMESIZE,S   ; fccstk d=2 b=8 fs
                FIN
                PHA
                DO      10+fwdb_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+fwdb_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+fwdb_FRAMESIZE,S   ; fccstk d=4 b=6 fs
                FIN
                PHA
                DO      10+fwdb_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+fwdb_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+fwdb_FRAMESIZE,S   ; fccstk d=6 b=4 fs
                FIN
                PHA
                FGX2_FARCALL chk
                PLY
                PLY
                PLY
                PLY
                RTL
fwdb_FRAMESIZE   EQU     0
fwdb_STKGUARD    EQU     0
                FGX2_EXPORT nar
nar            ENT
                DO      nar_STKGUARD
                BCC     nar_stkovf
                CMP     _fcc_stkfloor
                BCS     nar_stkok
nar_stkovf       JMP     _fcc_stkoflow
                FIN
nar_stkok
                DO      6+nar_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+nar_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+nar_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                RTL
nar_FRAMESIZE   EQU     0
nar_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PHA
                PHA
                DO      main_STKGUARD
                BCC     main_stkovf
                CMP     _fcc_stkfloor
                BCS     main_stkok
main_stkovf       JMP     _fcc_stkoflow
                FIN
main_stkok
                LDA     #$1234
                STA     _fcc_long_hi
                LDA     #$5678
                STA     1,S   ; fccstk d=0 b=1
                TAY
                LDA     _fcc_long_hi
                STA     3,S   ; fccstk d=0 b=3
                TYA
                PEA     5
                LDA     5,S   ; fccstk d=2 b=3
                STA     _fcc_long_hi
                LDA     3,S   ; fccstk d=2 b=1
                PHA
                FGX2_FARCALL nar
                PLY
                PLY
                TAX
                CMP     #5
                BEQ     _sigsfwd_L0
                LDA     #6
                PLX
                PLX
                RTL
_sigsfwd_L0
                LDA     #0
                PHA
                LDA     #0
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #str
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     11,S   ; fccstk d=8 b=3
                STA     _fcc_long_hi
                LDA     9,S   ; fccstk d=8 b=1
                PEI     _fcc_long_hi
                PHA
                FGX2_FARCALL fwd
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                TAX
                CMP     #42
                BEQ     _sigsfwd_L1
                LDA     #7
                PLX
                PLX
                RTL
_sigsfwd_L1
                LDA     #0
                PHA
                LDA     #0
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #str
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                LDA     11,S   ; fccstk d=8 b=3
                STA     _fcc_long_hi
                LDA     9,S   ; fccstk d=8 b=1
                PEI     _fcc_long_hi
                PHA
                FGX2_FARCALL fwdb
                TAY
                TSC
                CLC
                ADC     #12
                TCS
                TYA
                PLX
                PLX
                RTL
main_FRAMESIZE   EQU     4
main_STKGUARD    EQU     0
                FGX2_EXPORT fwd
fwd            ENT
                DO      fwd_STKGUARD
                BCC     fwd_stkovf
                CMP     _fcc_stkfloor
                BCS     fwd_stkok
fwd_stkovf       JMP     _fcc_stkoflow
                FIN
fwd_stkok
                DO      10+fwd_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+fwd_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+fwd_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                PHA
                DO      10+fwd_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+fwd_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+fwd_FRAMESIZE,S   ; fccstk d=2 b=8 fs
                FIN
                PHA
                DO      10+fwd_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+fwd_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+fwd_FRAMESIZE,S   ; fccstk d=4 b=6 fs
                FIN
                PHA
                DO      10+fwd_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+fwd_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+fwd_FRAMESIZE,S   ; fccstk d=6 b=4 fs
                FIN
                PHA
                FGX2_FARCALL chk
                PLY
                PLY
                PLY
                PLY
                RTL
fwd_FRAMESIZE   EQU     0
fwd_STKGUARD    EQU     0
                FGX2_EXPORT chk
chk            ENT
                DO      chk_STKGUARD
                BCC     chk_stkovf
                CMP     _fcc_stkfloor
                BCS     chk_stkok
chk_stkovf       JMP     _fcc_stkoflow
                FIN
chk_stkok
                DO      6+chk_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+chk_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+chk_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_long_hi
                DO      4+chk_FRAMESIZE/256
                TSC
                CLC
                ADC     #4+chk_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     4+chk_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                FIN
                LDX     #22136
                STX     _fcc_long_b_lo
                LDX     #4660
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _sigsfwd_L2
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _sigsfwd_L2
                DO      10+chk_FRAMESIZE/256
                TSC
                CLC
                ADC     #10+chk_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     10+chk_FRAMESIZE,S   ; fccstk d=0 b=10 fs
                FIN
                STA     _fcc_fpr0+2
                DO      8+chk_FRAMESIZE/256
                TSC
                CLC
                ADC     #8+chk_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     8+chk_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                FIN
                STA     _fcc_fpr0
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #str
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                CMP     _fcc_fpr1
                BNE     _sigsfwd_L2
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _fcc_fpr1+2
                REP     #$20
                MX      %00
                BNE     _sigsfwd_L2
                LDA     #42
                BRA     _sigsfwd_L3
_sigsfwd_L2
                LDA     #7
_sigsfwd_L3
                RTL
chk_FRAMESIZE   EQU     0
chk_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 11
