                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from sigsfwd.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT fwdb
fwdb            ENT
                PEI     _fcc_fb
                TSC
fwdb_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     12+fwdb_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                PHA
                LDA     12+fwdb_FRAMESIZE,S   ; fccstk d=2 b=10 fs
                PHA
                LDA     12+fwdb_FRAMESIZE,S   ; fccstk d=4 b=8 fs
                PHA
                LDA     12+fwdb_FRAMESIZE,S   ; fccstk d=6 b=6 fs
                PHA
                FGX2_FARCALL chk
                PLY
                PLY
                PLY
                PLY
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
fwdb_FRAMESIZE   EQU     0
fwdb_STKGUARD    EQU     0
                FGX2_EXPORT nar
nar            ENT
                PEI     _fcc_fb
                TSC
nar_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     8+nar_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
nar_FRAMESIZE   EQU     0
nar_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PHA
                PHA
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
                PEI     _fcc_fb
                TSC
fwd_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     12+fwd_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                PHA
                LDA     12+fwd_FRAMESIZE,S   ; fccstk d=2 b=10 fs
                PHA
                LDA     12+fwd_FRAMESIZE,S   ; fccstk d=4 b=8 fs
                PHA
                LDA     12+fwd_FRAMESIZE,S   ; fccstk d=6 b=6 fs
                PHA
                FGX2_FARCALL chk
                PLY
                PLY
                PLY
                PLY
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
fwd_FRAMESIZE   EQU     0
fwd_STKGUARD    EQU     0
                FGX2_EXPORT chk
chk            ENT
                PEI     _fcc_fb
                TSC
chk_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     8+chk_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_long_hi
                LDA     6+chk_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                LDX     #22136
                STX     _fcc_long_b_lo
                LDX     #4660
                STX     _fcc_long_b_hi
                CMP     _fcc_long_b_lo
                BNE     _sigsfwd_L2
                LDA     _fcc_long_hi
                CMP     _fcc_long_b_hi
                BNE     _sigsfwd_L2
                LDA     12+chk_FRAMESIZE,S   ; fccstk d=0 b=12 fs
                STA     _fcc_fpr0+2
                LDA     10+chk_FRAMESIZE,S   ; fccstk d=0 b=10 fs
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
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
chk_FRAMESIZE   EQU     0
chk_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 11
